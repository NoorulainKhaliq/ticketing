require "net/http"
require "json"

class ConcertAgent
  API_URL = URI("https://api.anthropic.com/v1/messages")
  API_VERSION = "2026-10-21"
  DEFAULT_MODEL = "claude-opus-5-5"
  MAX_TOKENS = 1024
  HTTP_OPTIONS = { use_ssl: true, open_timeout: 2, read_timeout: 60, write_timeout: 2, max_retries: 0 }.freeze
  UNAVAILABLE_MESSAGE = "Concert Agent is unavailable. Please retry"

  REQUEST_ERRORS = [
    JSON::ParserError, KeyError, TypeError, NoMethodError,
    Timeout::Error, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError
  ].freeze

  class Error < StandardError
    attr_reader :code

    def initialize(code, message)
      @code = code
      super(message)
    end
  end

  def initialize
    @model = ENV["CLAUDE_MODEL"].presence || DEFAULT_MODEL
  end

  def reply(messages)
    response = send_request(build_request(messages))
    extract_text(response)
  rescue *REQUEST_ERRORS => e
    fail_with("CLAUDE_REQUEST_FAILED", "Claude request failed: #{e.class}: #{e.message}")
  end

  private

    def build_request(messages)
      request = Net::HTTP::Post.new(API_URL, headers)
      request.body = { model: @model, max_tokens: MAX_TOKENS, system: system_prompt, messages: messages }.to_json
      request
    end

    def send_request(request)
      Net::HTTP.start(API_URL.host, API_URL.port, **HTTP_OPTIONS) { |http| http.request(request) }
    end

    def extract_text(response)
      unless response.is_a?(Net::HTTPSuccess)
        fail_with("CONCERT_AGENT_UNAVAILABLE", "Claude API error #{response.code}: #{response.body}")
      end

      body = JSON.parse(response.body)
      text = body["content"]&.find { |block| block["type"] == "text" }&.dig("text")
      unless body["stop_reason"] == "end_turn" && text
        fail_with("CONCERT_AGENT_UNAVAILABLE", "Claude reply unusable: stop_reason=#{body["stop_reason"]}")
      end

      text
    end

    def fail_with(code, log_message)
      Rails.logger.error(log_message)
      raise Error.new(code, UNAVAILABLE_MESSAGE)
    end

    def headers
      { "x-api-key" => api_key, "anthropic-version" => API_VERSION, "Content-Type" => "application/json" }
    end

    def api_key
      key = ENV["ANTHROPIC_API_KEY"]
      raise Error.new("CONCERT_AGENT_UNCONFIGURED", "Concert Agent is not configured") if key.blank?
      key
    end

    def system_prompt
      <<~PROMPT
      You are the assistant for a concert ticketing app.
      You help users with questions about concerts and events listed in this app: what's playing, where and when.

      Today's date is #{Date.current.strftime('%Y-%m-%d, %A')}.

      You don't have access to the app's event data yet. So:
      - Don't invent concerts, artists, venues, dates, times, prices or ticket availability.
      - If someone asks about specific shows, say you can't look up listings yet, and invite them to ask again soon.
      - You can still help with general questions, like clarifying what they're looking for (city, date, artist or genre).
    PROMPT
    end
end
