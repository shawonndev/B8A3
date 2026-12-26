# EventHive: Database Design and SQL Queries

## Project Overview

EventHive is a PostgreSQL database project for an event booking system. Organizers run events, and users book tickets for them. It stores users, events and bookings, and answers questions such as who booked what, which events have never been booked, and how much popular events have earned.

One booking can cover several tickets, and a cancellation releases the seats. The reports take both rules into account.

---

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- A user is an `attendee` (default) or an `organizer`. Both can book tickets, but organizers cannot book their own events.
- A booking is for at least one ticket. It starts as `confirmed` and can change to `cancelled`.
- A confirmed booking reduces the available seats. A booking is rejected if there are not enough seats.
- Cancelling a booking restores the seats and keeps the record in the booking history. Cancelled bookings are not counted in ticket sales or revenue.
- `total_price` is the number of tickets multiplied by the price at the time of booking. Later price changes do not change old bookings.
- Available seats always stay between zero and the total seats. A new event starts with all seats available.
- Money is stored with two decimal places, and passwords are stored as hashes.
- Every table has `created_at` and `updated_at` timestamps. They are filled in automatically, and `updated_at` changes whenever a row changes.
- All listed fields are required.

---

## Database Tables

### users

| Field | Rules |
| --- | --- |
| `id` | Primary key |
| `name` | Required |
| `email` | Required, unique |
| `password` | Required, hashed |
| `role` | `attendee` (default) or `organizer` |
| `created_at`, `updated_at` | Automatic |

### events

| Field | Rules |
| --- | --- |
| `id` | Primary key |
| `title` | Required, not unique |
| `description` | Required |
| `category` | Required |
| `date` | Required, date and time |
| `location` | Required |
| `total_seats` | Required, greater than 0 |
| `available_seats` | Required, from 0 to `total_seats` |
| `price` | Required, 0 or more, price per ticket |
| `organizer_id` | Required, foreign key to `users.id` |
| `created_at`, `updated_at` | Automatic |

### bookings

| Field | Rules |
| --- | --- |
| `id` | Primary key |
| `event_id` | Required, foreign key to `events.id` |
| `attendee_id` | Required, foreign key to `users.id` |
| `tickets_booked` | Required, at least 1 |
| `total_price` | Required, fixed at booking time |
| `status` | `confirmed` (default) or `cancelled` |
| `created_at`, `updated_at` | Automatic |

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
| --- | :---: | :---: | --- |
| User organizes events (`events.organizer_id`) | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User makes bookings (`bookings.attendee_id`) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings (`bookings.event_id`) | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users and events, attendance | M:N | M:N | A user can attend many events, and an event can have many attendees. |

The many-to-many attendance relationship works through the `bookings` table, which also holds the ticket count, total price and status. A user can book the same event more than once. This relationship is separate from the organizer relationship.

---

## ERD

[https://drive.google.com/file/d/15WrPj0cKl0b3hDrsOqyq04AcutbJm-ox/view?usp=sharing](https://drive.google.com/file/d/15WrPj0cKl0b3hDrsOqyq04AcutbJm-ox/view?usp=sharing)

---

## queries.sql Explanation

The four queries are in `queries.sql`, in order, and each one is labelled with a comment.

### Query 1: Booking history (INNER JOIN)

**Requirement:** Show every booking with the attendee name and event title, ordered by booking ID.

**Explanation:** `bookings` is joined to `events` through `event_id` and to `users` through `attendee_id`. Cancelled bookings are included. The total comes from the booking itself, so a later price change does not affect it.

### Query 2: Events with no booking history (NOT EXISTS)

**Requirement:** Find events that have never been booked.

**Explanation:** For each event, the subquery looks for a matching booking. `NOT EXISTS` keeps the event only when there is none. An event with only cancelled bookings still has history, so it is not listed.

### Query 3: Available tech events (WHERE, AND, ORDER BY)

**Requirement:** Find `tech` events with at least one available seat that start on or after 1 February 2027 at 09:00 in Dhaka.

**Explanation:** `WHERE` and `AND` check the category, the available seats and the fixed cutoff `2027-02-01 09:00:00+06`. An event starting exactly at that time is included. Results are sorted by start time, then event ID.

### Query 4: Ticket sales and revenue (GROUP BY, HAVING, COUNT, SUM)

**Requirement:** Report events with more than two confirmed bookings, with tickets sold and revenue.

**Explanation:** `WHERE` removes cancelled bookings before grouping. Grouping by event ID keeps events with the same title separate. `COUNT` counts the bookings, `SUM` adds the tickets and revenue, and `HAVING` keeps groups with more than two bookings. Results are sorted by revenue (highest first), then event ID.

---

## Viva Video

[https://drive.google.com/drive/folders/1XzMSfzdJcgDmwkXxdd67-ZYk1RS6YIku?usp=drive_link](https://drive.google.com/drive/folders/1XzMSfzdJcgDmwkXxdd67-ZYk1RS6YIku?usp=drive_link)
