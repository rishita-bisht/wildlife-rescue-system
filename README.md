# Wildlife Rescue Management System

A web app to manage rescued animals, built with Flask, MySQL, HTML and CSS.

## How to run
1. In MySQL, as root, run `database/schema.sql` (this erases old data), then `database/sample_data.sql`.
2. On a new laptop only, create the app user:
   ```sql
   CREATE USER 'wildlife'@'localhost' IDENTIFIED BY 'password';
   GRANT SELECT, INSERT, UPDATE, DELETE ON wildlife.* TO 'wildlife'@'localhost';
   ```
3. Run `pip install -r requirements.txt`.
4. Copy `.env.example` to `.env` and set `DB_PASSWORD`.
5. Run `flask run` and open http://127.0.0.1:5000.

## How it works
You submit a form → `app.py` sends SQL to MySQL → MySQL checks the rules → the page shows a message and the updated table.

## Tables
| Table | Stores |
|---|---|
| RescueCenter | Centre name, address and capacity |
| Animal | Centre, rescue date, sex, age and condition |
| RescueReport | Date, location, description and priority |
| Treatment | Date, diagnosis, medication and outcome |
| ReleaseRecord | Release date, place, condition and centre |

**Relationships**
- A centre has many animals and many release records.
- An animal has many reports and treatments.
- An animal has at most one release record.

## Viva notes
- **CRUD:** view = `SELECT`, add = `INSERT`, edit = `UPDATE`, delete = `DELETE`.
- **Routes:** `PAGES` in `app.py` describes the five tables, so the same four routes serve all of them.
- **SQL injection:** user values are passed separately using `%s`.
- **Cascade:** deleting an animal also deletes its reports, treatments and release record.
- **Set NULL:** deleting a centre keeps its released animals and release records, without a centre.
- **Unique:** an animal can be released only once.
- **Triggers:** there are six. Five enforce centre rules, and one fills in the release centre.
- **Cascades and triggers:** cascaded deletes don't fire triggers in MySQL.
- **Redundancy:** the release record also stores the centre, to keep release history.
- **Search:** it filters rows in the browser and doesn't query the database.
- **Limitation:** editing a rescue date doesn't recheck older records.