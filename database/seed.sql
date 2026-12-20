-- 1. Insert Users
INSERT INTO users (name, email, password_hash, role)
VALUES
    ('Test Organizer', 'organizer@test.com', 'dummy_hash_123', 'organizer'),
    ('Test Attendee', 'attendee@test.com', 'dummy_hash_456', 'attendee');

-- 2. Insert Event
INSERT INTO events ( title, description, category, event_date, location, total_seats, price, organizer_id )
VALUES (
    'PostgreSQL Workshop',
    'A beginner-friendly PostgreSQL workshop.',
    'tech',
    '2027-03-15 10:00:00+06',
    'Dhaka, Bangladesh',
    50,
    500.00,
    (SELECT id FROM users WHERE email = 'organizer@test.com')
);


-- 3. Insert Bookings
INSERT INTO bookings ( event_id, attendee_id, tickets_booked)
VALUES
    (
        (SELECT id FROM events WHERE title = 'PostgreSQL Workshop'),
        (SELECT id FROM users WHERE email = 'attendee@test.com'),
        3
    ),
    (
        (SELECT id FROM events WHERE title = 'PostgreSQL Workshop'),
        (SELECT id FROM users WHERE email = 'attendee@test.com'),
        3
    );
