const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// ─── DATABASE CONNECTION ───────────────────────────────────────────────────────
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'pass1234',
  database: 'shubh_yatra_db'
});

db.connect((err) => {
  if (err) {
    console.error('❌ Database connection failed:', err.message);
    return;
  }
  console.log('✅ Connected to MySQL Database');
  createTables();
});

// ─── AUTO CREATE TABLES ────────────────────────────────────────────────────────
function createTables() {
  const usersTable = `
    CREATE TABLE IF NOT EXISTS users (
      id           INT AUTO_INCREMENT PRIMARY KEY,
      firebase_uid VARCHAR(128) UNIQUE NOT NULL,
      full_name    VARCHAR(255) NOT NULL DEFAULT '',
      email        VARCHAR(255) UNIQUE NOT NULL,
      phone        VARCHAR(20)  DEFAULT '',
      gender       VARCHAR(20)  DEFAULT 'Male',
      role         VARCHAR(50)  DEFAULT 'traveler',
      created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
    )
  `;
  const busesTable = `
    CREATE TABLE IF NOT EXISTS buses (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      bus_name    VARCHAR(255) NOT NULL,
      bus_number  VARCHAR(100) UNIQUE NOT NULL,
      bus_type    VARCHAR(100) DEFAULT 'AC Seater',
      total_seats INT          DEFAULT 40,
      status      VARCHAR(50)  DEFAULT 'Active',
      route       VARCHAR(255) DEFAULT 'Not Assigned',
      created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
    )
  `;
  const schedulesTable = `
    CREATE TABLE IF NOT EXISTS schedules (
      id             INT AUTO_INCREMENT PRIMARY KEY,
      bus_id         INT NOT NULL,
      source         VARCHAR(255) NOT NULL,
      destination    VARCHAR(255) NOT NULL,
      travel_date    DATE NOT NULL,
      departure_time VARCHAR(20) NOT NULL,
      arrival_time   VARCHAR(20) NOT NULL,
      base_price     DECIMAL(10,2) DEFAULT 0.00,
      status         VARCHAR(50)   DEFAULT 'On Time',
      created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE
    )
  `;
  const bookingsTable = `
    CREATE TABLE IF NOT EXISTS bookings (
      id              INT AUTO_INCREMENT PRIMARY KEY,
      user_id         INT NOT NULL,
      schedule_id     INT NOT NULL,
      seat_number     VARCHAR(255)  NOT NULL,
      ticket_id       VARCHAR(50)  DEFAULT NULL,
      pnr             VARCHAR(50)  DEFAULT NULL,
      full_name       VARCHAR(255) DEFAULT NULL,
      user_email      VARCHAR(255) DEFAULT NULL,
      boarding_point  VARCHAR(255) DEFAULT NULL,
      dropping_point  VARCHAR(255) DEFAULT NULL,
      bus_type        VARCHAR(100) DEFAULT NULL,
      operator        VARCHAR(255) DEFAULT NULL,
      payment_method  VARCHAR(100) DEFAULT NULL,
      base_price      DECIMAL(10,2) DEFAULT NULL,
      status          VARCHAR(50)  DEFAULT 'Confirmed',
      booked_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id)     REFERENCES users(id) ON DELETE CASCADE,
      FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE
    )
  `;
  const driversTable = `
    CREATE TABLE IF NOT EXISTS drivers (
      id             INT AUTO_INCREMENT PRIMARY KEY,
      schedule_id    INT NOT NULL,
      driver_name    VARCHAR(255) NOT NULL,
      contact_number VARCHAR(20)  NOT NULL,
      created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE
    )
  `;

  db.query(usersTable,     (err) => { if (err) console.error('❌ users table:',     err.message); else console.log('✅ users table ready');     });
  db.query(busesTable,     (err) => { if (err) console.error('❌ buses table:',     err.message); else console.log('✅ buses table ready');     });
  db.query(schedulesTable, (err) => { if (err) console.error('❌ schedules table:', err.message); else console.log('✅ schedules table ready'); });
  db.query(bookingsTable,  (err) => { if (err) console.error('❌ bookings table:',  err.message); else console.log('✅ bookings table ready');  });
  db.query(driversTable,   (err) => { if (err) console.error('❌ drivers table:',   err.message); else console.log('✅ drivers table ready');   });
}

// ─── HEALTH CHECK ──────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({ success: true, message: '🚀 Shubh Yatra API is running!' });
});

// ─────────────────────────────────────────────────────────────────────────────
// USER ROUTES
// ─────────────────────────────────────────────────────────────────────────────

app.get('/users', (req, res) => {
  db.query(
    'SELECT id, firebase_uid, full_name, email, phone, gender, role, created_at FROM users ORDER BY created_at DESC',
    (err, results) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      res.json({ success: true, count: results.length, users: results });
    }
  );
});

app.post('/save-user', (req, res) => {
  const { firebase_uid, full_name, email, phone, gender, role } = req.body;
  console.log('📥 Received /save-user:', { firebase_uid, full_name, email, phone, gender, role });

  if (!firebase_uid || !email) {
    return res.status(400).json({ success: false, message: 'firebase_uid and email are required' });
  }

  const sql = `
    INSERT INTO users (firebase_uid, full_name, email, phone, gender, role)
    VALUES (?, ?, ?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      full_name = VALUES(full_name),
      phone     = VALUES(phone),
      gender    = VALUES(gender),
      role      = VALUES(role)
  `;
  db.query(
    sql,
    [firebase_uid, full_name || '', email, phone || '', gender || 'Male', role || 'traveler'],
    (err) => {
      if (err) {
        console.error('❌ MySQL Error on /save-user:', err.message);
        return res.status(500).json({ success: false, message: err.message });
      }
      console.log(`✅ User saved: ${full_name} | ${email}`);
      res.json({ success: true, message: 'User saved successfully' });
    }
  );
});

app.get('/user/:firebase_uid', (req, res) => {
  db.query(
    'SELECT * FROM users WHERE firebase_uid = ?',
    [req.params.firebase_uid],
    (err, results) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      if (results.length === 0) return res.status(404).json({ success: false, message: 'User not found' });
      res.json({ success: true, user: results[0] });
    }
  );
});

// ✅ FIXED: Added missing /update-profile route
app.put('/update-profile/:firebase_uid', (req, res) => {
  const { firebase_uid } = req.params;
  const { first_name, middle_name, last_name, phone_number, email, gender } = req.body;

  const full_name = [first_name, middle_name, last_name].filter(Boolean).join(' ').trim();

  db.query(
    `UPDATE users SET full_name = ?, phone = ?, email = ?, gender = ? WHERE firebase_uid = ?`,
    [full_name, phone_number || '', email, gender || 'Male', firebase_uid],
    (err, result) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'User not found' });
      console.log(`✅ Profile updated for: ${firebase_uid}`);
      res.json({ success: true, message: 'Profile updated successfully' });
    }
  );
});

// ─────────────────────────────────────────────────────────────────────────────
// BUS ROUTES
// ─────────────────────────────────────────────────────────────────────────────

app.get('/buses', (req, res) => {
  db.query(
    'SELECT * FROM buses ORDER BY created_at DESC',
    (err, results) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      res.json({ success: true, buses: results });
    }
  );
});

app.post('/add-bus', (req, res) => {
  const { bus_name, bus_number, bus_type, total_seats } = req.body;

  if (!bus_name || !bus_number) {
    return res.status(400).json({ success: false, message: 'bus_name and bus_number are required' });
  }

  db.query(
    'INSERT INTO buses (bus_name, bus_number, bus_type, total_seats) VALUES (?, ?, ?, ?)',
    [bus_name, bus_number, bus_type || 'AC Seater', total_seats || 40],
    (err, result) => {
      if (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
      }
      console.log(`✅ Bus added: ${bus_name}`);
      res.json({ success: true, message: 'Bus added successfully', bus_id: result.insertId });
    }
  );
});

app.put('/update-bus/:id', (req, res) => {
  const { id } = req.params;
  const { bus_name, bus_number, bus_type, total_seats, status, route } = req.body;

  db.query(
    'UPDATE buses SET bus_name = ?, bus_number = ?, bus_type = ?, total_seats = ?, status = ?, route = ? WHERE id = ?',
    [bus_name, bus_number, bus_type || 'AC Seater', total_seats || 40, status || 'Active', route || 'Not Assigned', id],
    (err, result) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Bus not found' });
      res.json({ success: true, message: 'Bus updated successfully' });
    }
  );
});

app.delete('/delete-bus/:id', (req, res) => {
  db.query('DELETE FROM buses WHERE id = ?', [req.params.id], (err, result) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Bus not found' });
    res.json({ success: true, message: 'Bus deleted successfully' });
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// SCHEDULE ROUTES
// ─────────────────────────────────────────────────────────────────────────────

app.get('/schedules', (req, res) => {
  const sql = `
    SELECT
      s.*,
      b.bus_name, b.bus_number, b.bus_type, b.total_seats,
      d.driver_name, d.contact_number AS driver_contact,
      (SELECT COUNT(*) FROM bookings WHERE schedule_id = s.id AND status = 'Confirmed') AS booked_seats
    FROM schedules s
    JOIN buses b ON s.bus_id = b.id
    LEFT JOIN drivers d ON d.schedule_id = s.id
    ORDER BY s.travel_date ASC, s.departure_time ASC
  `;
  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    const schedules = results.map(row => ({
      ...row,
      available_seats: row.total_seats - row.booked_seats
    }));
    res.json({ success: true, schedules });
  });
});

app.post('/add-schedule', (req, res) => {
  const {
    bus_id, source, destination, travel_date, base_price, status,
    departure, arrival, departure_time, arrival_time,
    driver_name, driver_contact
  } = req.body;

  const dep = departure_time || departure;
  const arr = arrival_time   || arrival;

  if (!bus_id || !source || !destination || !travel_date || !dep || !arr) {
    return res.status(400).json({ success: false, message: 'All fields are required' });
  }

  db.query(
    'INSERT INTO schedules (bus_id, source, destination, travel_date, departure_time, arrival_time, base_price, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [bus_id, source, destination, travel_date, dep, arr, base_price || 0, status || 'On Time'],
    (err, result) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      const scheduleId = result.insertId;
      if (driver_name && driver_contact) {
        db.query(
          'INSERT INTO drivers (schedule_id, driver_name, contact_number) VALUES (?, ?, ?)',
          [scheduleId, driver_name, driver_contact],
          (dErr) => { if (dErr) console.error('❌ Driver insert error:', dErr.message); }
        );
      }
      res.json({ success: true, message: 'Schedule added successfully', schedule_id: scheduleId });
    }
  );
});

app.put('/update-schedule/:id', (req, res) => {
  const { id } = req.params;
  const {
    bus_id, source, destination, travel_date, base_price, status,
    departure, arrival, departure_time, arrival_time,
    driver_name, driver_contact
  } = req.body;

  const dep = departure_time || departure;
  const arr = arrival_time   || arrival;

  if (!bus_id && !source && status) {
    db.query(
      'UPDATE schedules SET status = ? WHERE id = ?',
      [status, id],
      (err, result) => {
        if (err) return res.status(500).json({ success: false, message: err.message });
        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Schedule not found' });
        res.json({ success: true, message: 'Schedule status updated' });
      }
    );
    return;
  }

  db.query(
    'UPDATE schedules SET bus_id=?, source=?, destination=?, travel_date=?, departure_time=?, arrival_time=?, base_price=?, status=? WHERE id=?',
    [bus_id, source, destination, travel_date, dep, arr, base_price || 0, status || 'On Time', id],
    (err, result) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Schedule not found' });
      if (driver_name && driver_contact) {
        db.query('DELETE FROM drivers WHERE schedule_id = ?', [id], () => {
          db.query(
            'INSERT INTO drivers (schedule_id, driver_name, contact_number) VALUES (?, ?, ?)',
            [id, driver_name, driver_contact],
            (iErr) => { if (iErr) console.error('❌ Driver update error:', iErr.message); }
          );
        });
      }
      res.json({ success: true, message: 'Schedule updated successfully' });
    }
  );
});

app.delete('/delete-schedule/:id', (req, res) => {
  db.query('DELETE FROM schedules WHERE id = ?', [req.params.id], (err, result) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Schedule not found' });
    res.json({ success: true, message: 'Schedule deleted successfully' });
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// BOOKING ROUTES
// ─────────────────────────────────────────────────────────────────────────────

app.post('/search-schedules', (req, res) => {
  const { source, destination, travel_date } = req.body;

  if (!source || !destination || !travel_date) {
    return res.status(400).json({ success: false, message: 'source, destination and travel_date are required' });
  }

  const sql = `
    SELECT
      s.*,
      b.bus_name, b.bus_number, b.bus_type, b.total_seats,
      d.driver_name, d.contact_number AS driver_contact,
      (SELECT COUNT(*) FROM bookings WHERE schedule_id = s.id AND status = 'Confirmed') AS booked_seats
    FROM schedules s
    JOIN buses b ON s.bus_id = b.id
    LEFT JOIN drivers d ON d.schedule_id = s.id
    WHERE s.source = ? AND s.destination = ? AND s.travel_date = ?
    ORDER BY s.departure_time ASC
  `;

  db.query(sql, [source, destination, travel_date], (err, results) => {
    if (err) return res.status(500).json({ success: false, message: err.message });

    const schedules = results.map(row => {
      const occupancy  = row.total_seats > 0 ? (row.booked_seats / row.total_seats) * 100 : 0;
      const available  = row.total_seats - row.booked_seats;
      let multiplier   = 1.0;
      if      (occupancy >= 95) multiplier = 1.5;
      else if (occupancy >= 85) multiplier = 1.3;
      else if (occupancy >= 70) multiplier = 1.2;
      else if (occupancy >= 50) multiplier = 1.1;

      return {
        ...row,
        available_seats: available,
        current_price:   Math.round(row.base_price * multiplier * 100) / 100,
        occupancy:       Math.round(occupancy * 10) / 10
      };
    });

    res.json({ success: true, count: schedules.length, schedules });
  });
});

app.post('/book-seat', (req, res) => {
  const {
    firebase_uid, schedule_id, seat_number,
    ticket_id, pnr, full_name, user_email,
    boarding_point, dropping_point,
    bus_type, operator, payment_method, base_price, status
  } = req.body;

  if (!firebase_uid || !schedule_id || !seat_number) {
    return res.status(400).json({ success: false, message: 'firebase_uid, schedule_id and seat_number are required' });
  }

  const upsertUser = `
    INSERT INTO users (firebase_uid, full_name, email)
    VALUES (?, ?, ?)
    ON DUPLICATE KEY UPDATE
      full_name = IF(full_name = '' OR full_name IS NULL, VALUES(full_name), full_name)
  `;

  db.query(upsertUser, [firebase_uid, full_name || '', user_email || ''], (err) => {
    if (err) return res.status(500).json({ success: false, message: err.message });

    db.query('SELECT id FROM users WHERE firebase_uid = ?', [firebase_uid], (err, users) => {
      if (err || users.length === 0) return res.status(500).json({ success: false, message: 'Could not resolve user' });

      const user_id = users[0].id;
      const sql = `
        INSERT INTO bookings (
          user_id, schedule_id, seat_number, ticket_id, pnr,
          full_name, user_email, boarding_point, dropping_point,
          bus_type, operator, payment_method, base_price, status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `;

      db.query(sql, [
        user_id, schedule_id, seat_number, ticket_id || null, pnr || null,
        full_name || null, user_email || null, boarding_point || null, dropping_point || null,
        bus_type || null, operator || null, payment_method || null, base_price || null,
        status || 'Confirmed'
      ], (err, result) => {
        if (err) {
          console.error('❌ INSERT bookings error:', err.message);
          return res.status(500).json({ success: false, message: err.message });
        }
        console.log(`✅ Seat ${seat_number} booked — Ticket: ${ticket_id}`);
        res.json({ success: true, message: 'Seat booked successfully', booking_id: result.insertId });
      });
    });
  });
});

app.get('/booked-seats/:scheduleId', (req, res) => {
  const { scheduleId } = req.params;
  const sql = `SELECT seat_number FROM bookings WHERE schedule_id = ? AND status != 'Cancelled'`;
  db.query(sql, [scheduleId], (err, results) => {
    if (err) return res.json({ success: false, seats: [] });
    const seats = [];
    results.forEach(row => {
      row.seat_number.toString().split(',').forEach(s => {
        const num = parseInt(s.trim());
        if (!isNaN(num)) seats.push(num.toString());
      });
    });
    res.json({ success: true, seats });
  });
});

app.get('/my-bookings/:firebase_uid', (req, res) => {
  const sql = `
    SELECT
      bk.id, bk.seat_number, bk.status, bk.booked_at,
      bk.ticket_id, bk.pnr, bk.full_name, bk.user_email,
      bk.boarding_point, bk.dropping_point, bk.bus_type, bk.operator,
      bk.payment_method, bk.base_price,
      s.source, s.destination, s.travel_date,
      s.departure_time, s.arrival_time, s.base_price AS schedule_price,
      b.bus_name, b.bus_number, b.bus_type AS bus_type_db,
      d.driver_name, d.contact_number AS driver_contact
    FROM bookings bk
    JOIN users     u  ON bk.user_id     = u.id
    JOIN schedules s  ON bk.schedule_id = s.id
    JOIN buses     b  ON s.bus_id       = b.id
    LEFT JOIN drivers d ON d.schedule_id = s.id
    WHERE u.firebase_uid = ?
    ORDER BY bk.booked_at DESC
  `;
  db.query(sql, [req.params.firebase_uid], (err, results) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    res.json({ success: true, count: results.length, bookings: results });
  });
});

// ✅ FIXED: Only ONE cancel-booking route, with capital 'Cancelled'
app.put('/cancel-booking/:booking_id', (req, res) => {
  db.query(
    `UPDATE bookings SET status = 'Cancelled' WHERE id = ?`,
    [req.params.booking_id],
    (err, result) => {
      if (err) return res.status(500).json({ success: false, message: err.message });
      if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Booking not found' });
      console.log(`✅ Booking ${req.params.booking_id} cancelled`);
      res.json({ success: true, message: 'Booking cancelled successfully' });
    }
  );
});

app.delete('/delete-booking/:id', (req, res) => {
  const { id } = req.params;
  console.log(`🗑️ DELETE /delete-booking/${id}`);
  db.query('DELETE FROM bookings WHERE id = ?', [id], (err, result) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'Booking not found' });
    console.log(`✅ Booking ${id} deleted from DB`);
    res.json({ success: true, message: 'Booking deleted successfully' });
  });
});

app.get('/all-bookings', (req, res) => {
  const sql = `
    SELECT
      bk.id, bk.ticket_id, bk.pnr,
      bk.seat_number, bk.status, bk.booked_at,
      bk.full_name, bk.user_email,
      bk.boarding_point, bk.dropping_point,
      bk.bus_type, bk.operator, bk.payment_method, bk.base_price,
      s.source, s.destination, s.travel_date,
      s.departure_time, s.arrival_time,
      b.bus_name, b.bus_number,
      d.driver_name, d.contact_number AS driver_contact,
      u.full_name AS db_full_name, u.email AS db_email
    FROM bookings bk
    JOIN users     u  ON bk.user_id     = u.id
    JOIN schedules s  ON bk.schedule_id = s.id
    JOIN buses     b  ON s.bus_id       = b.id
    LEFT JOIN drivers d ON d.schedule_id = s.id
    ORDER BY bk.booked_at DESC
  `;
  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    const bookings = results.map(row => ({
      ...row,
      full_name:  row.full_name  || row.db_full_name,
      user_email: row.user_email || row.db_email,
    }));
    res.json({ success: true, count: bookings.length, bookings });
  });
});

// ─── START SERVER — ALWAYS LAST ───────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🚀 Shubh Yatra Server running on http://localhost:${PORT}`);
  console.log(`👉 Test it: http://localhost:${PORT}/\n`);
});