# Ticketing

A concert ticketing app where you'll be able to ask an AI agent things like
"what's playing at Madison Square Garden on the 20th?" and get an answer from
real data in the app's own database.

**Status:** in progress. Venues and events are built. The agent and the web page
are next, so for now you explore the data from the Rails console.

## What works today

- Venues across the US, each with its own time zone
- Events at those venues, with start and end times
- A venue can't be double-booked: overlapping events are rejected

## Setup

You need Ruby 3.4.13 and a running PostgreSQL server (developed against version 17).

```bash
git clone https://github.com/NoorulainKhaliq/ticketing.git
cd ticketing
bundle install
bin/rails db:prepare
```

`db:prepare` creates the databases and, the first time, fills them with sample data.

Then look around:

```bash
bin/rails console
```

```ruby
Venue.find_by(name: "Madison Square Garden").events.order(:starts_at)
```

## Sample data

The venues are real and the shows are invented. Show dates are counted from the
day you load them, so they go out of date after about two months.

| Command | What it does |
|---|---|
| `bin/rails db:seed` | Adds any missing venues and shows. Leaves existing ones alone. |
| `bin/rails db:seed:replant` | **Deletes all data**, then loads the samples again with fresh dates. |

## Tests

```bash
bundle exec rspec
```

`bin/ci` runs the specs along with the style and security checks.
