require "rails_helper"

RSpec.describe ConcertAgent do
  let(:messages) { [ { role: "user", content: "What's playing tonight?" } ] }

  let(:success_body) do
    {
      stop_reason: "end_turn",
      content: [
        { type: "thinking", thinking: "" },
        { type: "text", text: "I can't look up listings yet." }
      ]
    }
  end

  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("ANTHROPIC_API_KEY").and_return("test-key")
    allow(ENV).to receive(:[]).with("CLAUDE_MODEL").and_return(nil)
  end

  def stub_claude(status: 200, body: success_body)
    stub_request(:post, ConcertAgent::API_URL.to_s)
      .to_return(status: status, body: body.is_a?(String) ? body : body.to_json)
  end

  def expect_error(code)
    expect { described_class.new.reply(messages) }
      .to raise_error(ConcertAgent::Error) { |error| expect(error.code).to eq(code) }
  end

  describe "#reply" do
    context "when Claude answers normally" do
      it "returns the text block, skipping the thinking block" do
        stub_claude

        expect(described_class.new.reply(messages)).to eq("I can't look up listings yet.")
      end

      it "sends the key, API version, model, system prompt and messages" do
        stub_claude

        described_class.new.reply(messages)

        expect(
          a_request(:post, ConcertAgent::API_URL.to_s).with(
            headers: { "x-api-key" => "test-key", "anthropic-version" => ConcertAgent::API_VERSION },
            body: hash_including(
              "model" => ConcertAgent::DEFAULT_MODEL,
              "max_tokens" => ConcertAgent::MAX_TOKENS,
              "system" => /concert ticketing app/,
              "messages" => [ { "role" => "user", "content" => "What's playing tonight?" } ]
            )
          )
        ).to have_been_made.once
      end

      it "uses CLAUDE_MODEL when it is set" do
        allow(ENV).to receive(:[]).with("CLAUDE_MODEL").and_return("claude-haiku-5-5")
        stub_claude

        described_class.new.reply(messages)

        expect(a_request(:post, ConcertAgent::API_URL.to_s).with(body: hash_including("model" => "claude-haiku-5-5")))
          .to have_been_made
      end
    end

    context "when the API key is missing" do
      it "raises CONCERT_AGENT_UNCONFIGURED without sending a request" do
        allow(ENV).to receive(:[]).with("ANTHROPIC_API_KEY").and_return(nil)

        expect_error("CONCERT_AGENT_UNCONFIGURED")
        expect(a_request(:post, ConcertAgent::API_URL.to_s)).not_to have_been_made
      end
    end

    context "when the reply is unusable" do
      it "raises CONCERT_AGENT_UNAVAILABLE when the answer was cut off" do
        stub_claude(body: { stop_reason: "max_tokens", content: [ { type: "thinking", thinking: "" } ] })

        expect_error("CONCERT_AGENT_UNAVAILABLE")
      end

      it "raises CONCERT_AGENT_UNAVAILABLE when Claude refused" do
        stub_claude(body: { stop_reason: "refusal", content: [] })

        expect_error("CONCERT_AGENT_UNAVAILABLE")
      end

      it "raises CONCERT_AGENT_UNAVAILABLE when there is no text block" do
        stub_claude(body: { stop_reason: "end_turn", content: [ { type: "thinking", thinking: "" } ] })

        expect_error("CONCERT_AGENT_UNAVAILABLE")
      end
    end

    context "when the API rejects the request" do
      it "raises CONCERT_AGENT_UNAVAILABLE for a bad key (401)" do
        stub_claude(status: 401, body: { type: "error", error: { type: "authentication_error" } })

        expect_error("CONCERT_AGENT_UNAVAILABLE")
      end

      it "raises CONCERT_AGENT_UNAVAILABLE when overloaded (529)" do
        stub_claude(status: 529, body: { type: "error", error: { type: "overloaded_error" } })

        expect_error("CONCERT_AGENT_UNAVAILABLE")
      end
    end

    context "when the request itself fails" do
      it "raises CLAUDE_REQUEST_FAILED on a timeout" do
        stub_request(:post, ConcertAgent::API_URL.to_s).to_timeout

        expect_error("CLAUDE_REQUEST_FAILED")
      end

      it "raises CLAUDE_REQUEST_FAILED when the body isn't JSON" do
        stub_claude(body: "<html>Bad gateway</html>")

        expect_error("CLAUDE_REQUEST_FAILED")
      end
    end
  end

  describe "#system_prompt" do
    it "tells Claude today's date in Eastern time" do
      travel_to(Time.zone.local(2026, 12, 11, 20, 0)) do
        stub_claude

        described_class.new.reply(messages)

        expect(
          a_request(:post, ConcertAgent::API_URL.to_s)
            .with(body: hash_including("system" => /2026-12-11, Friday/))
        ).to have_been_made.once
      end
    end
  end
end
