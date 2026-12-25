# EventHive: Database Design and SQL Queries

## About EventHive

EventHive is an event booking system. Organizers run events, and users book tickets for them. The database stores users, events and bookings, so an organizer can see which events have never received a booking and how much popular events have earned.

One booking can include several tickets. Cancelling a booking returns the seats to the event, keeps the record in the booking history, and removes it from ticket sales and revenue.

## Tables

| Table      | What it stores                                    | Primary key | Foreign keys              |
| ---------- | ------------------------------------------------- | ----------- | ------------------------- |
| `users`    | Accounts of attendees and organizers              | `id`        | None                      |
| `events`   | Event details, date, location, seats and price    | `id`        | `organizer_id` → `users`  |
| `bookings` | Tickets booked, total price and booking status    | `id`        | `event_id` → `events`, `attendee_id` → `users` |

## Table Relationships

### 1. User organizes events (one to many)

One organizer can run zero or more events. Each event has exactly one organizer. The link is `events.organizer_id` → `users.id`.

### 2. User makes bookings (one to many)

One user can make zero or more bookings. Each booking belongs to exactly one user. The link is `bookings.attendee_id` → `users.id`.

### 3. Event receives bookings (one to many)

One event can have zero or more bookings. Each booking is for exactly one event. The link is `bookings.event_id` → `events.id`.

### Attendance (many to many)

A user can attend many events, and an event can have many attendees. The `bookings` table connects `users` and `events` to form this relationship. A user can also book the same event more than once.

This is separate from the organizer relationship. Both attendees and organizers can book tickets, but an organizer cannot book their own event.
