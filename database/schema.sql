-- user table
CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee'
        CHECK (role IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- events table
CREATE TABLE events (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    event_date TIMESTAMPTZ NOT NULL,
    location VARCHAR(200) NOT NULL,
    total_seats INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats INTEGER NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    organizer_id INTEGER NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (
        available_seats >= 0
        AND available_seats <= total_seats
    )
);

-- bookings table 
CREATE TABLE bookings (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(id),
    attendee_id INTEGER NOT NULL REFERENCES users(id),
    tickets_booked INTEGER NOT NULL CHECK (tickets_booked >= 1),
    total_price NUMERIC(12, 2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- updated_at 
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER events_updated_at
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER bookings_updated_at
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();


-- Event Business Rules
CREATE OR REPLACE FUNCTION check_event_rules()
RETURNS TRIGGER AS $$
DECLARE
    organizer_role VARCHAR(20);
    confirmed_tickets INTEGER;
BEGIN
    -- check organizer role
    SELECT role INTO organizer_role
    FROM users
    WHERE id = NEW.organizer_id;

    IF organizer_role IS DISTINCT FROM 'organizer' THEN
        RAISE EXCEPTION 'Only organizers can create events';
    END IF;

    -- set all seats available for a new event
    IF TG_OP = 'INSERT' THEN
        NEW.available_seats := NEW.total_seats;
    END IF;

    -- prevent reducing total seats below confirmed tickets
    IF TG_OP = 'UPDATE' THEN

        SELECT COALESCE(SUM(tickets_booked), 0)
        INTO confirmed_tickets
        FROM bookings
        WHERE event_id = OLD.id
        AND status = 'confirmed';

        IF NEW.total_seats < confirmed_tickets THEN
           RAISE EXCEPTION 'Total seats cannot be less than confirmed tickets';
        END IF;

        IF NEW.total_seats IS DISTINCT FROM OLD.total_seats THEN
           NEW.available_seats := NEW.total_seats - confirmed_tickets;
        END IF;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_event_before_save
BEFORE INSERT OR UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION check_event_rules();


-- booking business rules
CREATE OR REPLACE FUNCTION check_booking_rules()
RETURNS TRIGGER AS $$
DECLARE
    event_organizer INTEGER;
    ticket_price NUMERIC(10, 2);
    remaining_seats INTEGER;
BEGIN
    -- new booking must be confirmed
    IF NEW.status <> 'confirmed' THEN
        RAISE EXCEPTION 'New booking must be confirmed';
    END IF;

    -- find event info
    SELECT organizer_id, price, available_seats
    INTO event_organizer, ticket_price, remaining_seats
    FROM events
    WHERE id = NEW.event_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Event does not exist';
    END IF;

    -- organizer not book own event
    IF NEW.attendee_id = event_organizer THEN
        RAISE EXCEPTION 'Organizer cannot book their own event';
    END IF;

    -- check available seats
    IF remaining_seats < NEW.tickets_booked THEN
        RAISE EXCEPTION 'Not enough available seats';
    END IF;

    -- calculate booking total
    NEW.total_price := NEW.tickets_booked * ticket_price;

    -- reduce available seats
    UPDATE events
    SET available_seats = available_seats - NEW.tickets_booked
    WHERE id = NEW.event_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_booking_before_insert
BEFORE INSERT ON bookings
FOR EACH ROW
EXECUTE FUNCTION check_booking_rules();



-- booking cancel rules
CREATE OR REPLACE FUNCTION cancel_booking_rules()
RETURNS TRIGGER AS $$
BEGIN
    -- not change booking info
    IF NEW.event_id IS DISTINCT FROM OLD.event_id
      OR NEW.attendee_id IS DISTINCT FROM OLD.attendee_id
      OR NEW.tickets_booked IS DISTINCT FROM OLD.tickets_booked
      OR NEW.total_price IS DISTINCT FROM OLD.total_price THEN

    RAISE EXCEPTION 'Original booking details cannot be changed';
END IF;

    -- not cancelled booking again
    IF OLD.status = 'cancelled' AND NEW.status = 'confirmed' THEN
        RAISE EXCEPTION 'Cancelled booking cannot be confirmed again';
    END IF;

    -- seats booking is cancelled
    IF OLD.status = 'confirmed' AND NEW.status = 'cancelled' THEN

        UPDATE events
        SET available_seats = available_seats + OLD.tickets_booked
        WHERE id = OLD.event_id;

    ELSIF OLD.status IS DISTINCT FROM NEW.status THEN

        RAISE EXCEPTION 'Invalid booking status change';

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_booking_before_update
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION cancel_booking_rules();
