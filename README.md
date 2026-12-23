# EventHive — Database Design & SQL Queries

Name: Bishal Deb Roy
Email: bishaldebroy2000@gmail.com

**Course:** Batch 8 · Assignment 3  
**Database:** PostgreSQL

## Overview

EventHive is an event management platform database. It stores users (attendees and organizers), events created by organizers, and ticket bookings made by users for events.

## Tables

### `users`

Stores all platform users. A user can be an attendee or an organizer (`role`), and the same account can also book events.

- `id` (PK, identity)
- `name`, `email` (UNIQUE), `password` (hash)
- `role` (`attendee` | `organizer`, default `attendee`)
- `created_at`, `updated_at`

### `events`

Stores events created by organizers.

- `id` (PK, identity)
- `title`, `description`, `category`, `date`, `location`
- `total_seats`, `available_seats` (kept between 0 and `total_seats`)
- `price`
- `organizer_id` (FK → `users.id`)
- `created_at`, `updated_at`

### `bookings`

Stores ticket bookings and acts as the junction table between users and events.

- `id` (PK, identity)
- `event_id` (FK → `events.id`)
- `attendee_id` (FK → `users.id`)
- `tickets_booked`, `total_price` (booking-time snapshot)
- `status` (`confirmed` | `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

## Relationships & Cardinality

| Relationship            | Cardinality        | Implementation                                          |
| ----------------------- | ------------------ | ------------------------------------------------------- |
| User organizes events   | One-to-many (1:N)  | `events.organizer_id` → `users.id`                      |
| User makes bookings     | One-to-many (1:N)  | `bookings.attendee_id` → `users.id`                     |
| Event receives bookings | One-to-many (1:N)  | `bookings.event_id` → `events.id`                       |
| User attends events     | Many-to-many (M:N) | Resolved through `bookings` (`attendee_id`, `event_id`) |

Notes:

- An organizer is a `users` row with `role = 'organizer'`; organizing is modeled separately from attending.
- Booking totals are stored as historical snapshots and are not recalculated from the event's current price.
- Seat availability and the "organizer cannot book own event" rule are enforced with transactional/trigger logic (see `schema.sql`).

## ERD

- Public ERD link: [Google Drive Link](https://drive.google.com/drive/folders/1QJSl07d1sD67hdrhDrYqGjXTA_SNBkOL?usp=drive_link)

## Video

- Video [Link](https://drive.google.com/drive/folders/1ZZN29OwlSUhe1kF5LzYxx6F-sss0c7hE?usp=drive_link)

## SQL Reports (`queries.sql`)

1. **Booking history** — all bookings (including cancelled) with attendee and event details.
2. **Events with no booking history** — events that have never been booked (uses `NOT EXISTS`).
3. **Available tech events** — tech events with seats available on/after `2027-02-01 09:00:00+06`.
4. **Ticket sales and revenue** — confirmed-only sales/revenue per event, filtered to events with more than 2 confirmed bookings.
