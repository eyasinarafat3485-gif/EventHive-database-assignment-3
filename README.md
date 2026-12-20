# EventHive – Database Design & SQL Queries

## Project Overview

EventHive is a simple event booking database project built with PostgreSQL. The main goal of this project is to understand relational database design and how different tables work together.

In this project, users can organize events and book tickets. I designed the database with three main tables and added constraints, functions, and triggers to handle important booking rules automatically.

## Database Information

- **Database Name:** eventhive_assignment_3
- **Database System:** PostgreSQL
- **Tool Used:** Beekeeper Studio

## Database Tables

This project contains three main tables.

### 1. Users

The `users` table stores user information.

- `id` – Primary Key
- `name` – User's name
- `email` – Unique email address
- `password_hash` – Password hash
- `role` – User role (attendee or organizer)
- `created_at` – Account creation time
- `updated_at` – Last update time

### 2. Events

The `events` table stores information about events created by organizers.

- `id` – Primary Key
- `title` – Event title
- `description` – Event description
- `category` – Event category
- `event_date` – Event date and time
- `location` – Event location
- `total_seats` – Total event capacity
- `available_seats` – Remaining seats
- `price` – Ticket price
- `organizer_id` – Foreign Key referencing users(id)
- `created_at` – Event creation time
- `updated_at` – Last update time

### 3. Bookings

The `bookings` table stores ticket booking information.

- `id` – Primary Key
- `event_id` – Foreign Key referencing events(id)
- `attendee_id` – Foreign Key referencing users(id)
- `tickets_booked` – Number of tickets booked
- `total_price` – Total booking amount
- `status` – Booking status (confirmed or cancelled)
- `created_at` – Booking creation time
- `updated_at` – Last update time

## Table Relationships

The database contains the following relationships:

- One user can organize multiple events.
- One user can make multiple bookings.
- One event can have multiple bookings.
- Users and events have a many-to-many relationship through the bookings table.

## Constraints and Triggers

I used PostgreSQL constraints and triggers to maintain data consistency.

Some important rules implemented in this project:

- Email addresses must be unique.
- User roles are limited to attendee and organizer.
- Event capacity must be greater than zero.
- Available seats cannot be negative or exceed total seats.
- Ticket prices cannot be negative.
- A booking must contain at least one ticket.
- An organizer cannot book their own event.
- Available seats decrease automatically when a booking is confirmed.
- Available seats are restored when a booking is cancelled.
- Booking total price is calculated using the event price at the time of booking.
- The updated_at field changes automatically when a record is updated.


## SQL Queries

The project includes four SQL queries to generate useful reports:

1. **Booking History:** Shows all bookings, including cancelled bookings, with attendee and event information.
2. **Events with No Booking History:** Finds events that have never received any bookings.
3. **Available Tech Events:** Lists upcoming tech events with available seats after the specified cutoff date.
4. **Ticket Sales and Revenue:** Calculates confirmed bookings, total tickets sold, and revenue for popular events.


## Project Links

- **GitHub Repository:** https://github.com/eyasinarafat3485-gif/EventHive-database-assignment-3
- **ERD Diagram:** https://drawsql.app/teams/md-eyasin/diagrams/eventhive-erd
- **Viva Video:** https://drive.google.com/drive/folders/1HcsA1b8x7mcCswWHjUWa0_aDhvmTZIHF?usp=sharing

## Project Structure

```text
eventhive-assignment-3/
│
├── README.md
├── queries.sql
│
└── database/
    ├── schema.sql
    └── seed.sql
