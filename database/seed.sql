-- 1. Insert Users
INSERT INTO users (name, email, password_hash, role)
VALUES
    ('Test Organizer', 'organizer@test.com', 'dummy_hash_123', 'organizer'),
    ('Test Attendee', 'attendee@test.com', 'dummy_hash_456', 'attendee');


-- 2. Insert Events
INSERT INTO events (
    title, description, category, event_date,
    location, total_seats, price, organizer_id
)
VALUES
(
    'PostgreSQL Workshop',
    'A beginner-friendly PostgreSQL workshop.',
    'tech',
    '2027-03-15 10:00:00+06',
    'Dhaka, Bangladesh',
    50,
    500.00,
    (SELECT id FROM users WHERE email = 'organizer@test.com')
),
(
    'Advanced JavaScript Workshop',
    'A practical workshop on advanced JavaScript concepts.',
    'tech',
    '2027-04-20 10:00:00+06',
    'Dhaka, Bangladesh',
    40,
    300.00,
    (SELECT id FROM users WHERE email = 'organizer@test.com')
);


-- 3. Insert Booking Sample Data
DO $$
DECLARE
    workshop_id INTEGER;
    attendee_user_id INTEGER;
    new_booking_id INTEGER;
BEGIN
    SELECT id INTO workshop_id
    FROM events
    WHERE title = 'PostgreSQL Workshop';

    SELECT id INTO attendee_user_id
    FROM users
    WHERE email = 'attendee@test.com';

    -- Confirmed booking 
    INSERT INTO bookings (event_id, attendee_id, tickets_booked)
    VALUES (workshop_id, attendee_user_id, 3);

    -- Confirmed booking
    INSERT INTO bookings (event_id, attendee_id, tickets_booked)
    VALUES (workshop_id, attendee_user_id, 2);

    -- Confirmed booking
    INSERT INTO bookings (event_id, attendee_id, tickets_booked)
    VALUES (workshop_id, attendee_user_id, 3);

    -- Cancelled booking
    INSERT INTO bookings (event_id, attendee_id, tickets_booked)
    VALUES (workshop_id, attendee_user_id, 3)
    RETURNING id INTO new_booking_id;

    UPDATE bookings
    SET status = 'cancelled'
    WHERE id = new_booking_id;

    -- Cancelled booking 
    INSERT INTO bookings (event_id, attendee_id, tickets_booked)
    VALUES (workshop_id, attendee_user_id, 1)
    RETURNING id INTO new_booking_id;

    UPDATE bookings
    SET status = 'cancelled'
    WHERE id = new_booking_id;
END;
$$;
