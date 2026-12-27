# Wildlife Rescue Management System (Flask, MySQL, HTML/CSS)

## Run
1. As root: database/schema.sql (erases old data), then database/sample_data.sql.
2. New laptop only: CREATE USER 'wildlife'@'localhost' IDENTIFIED BY 'password';
   GRANT SELECT, INSERT, UPDATE, DELETE ON wildlife.* TO 'wildlife'@'localhost';
3. pip install -r requirements.txt; copy .env.example to .env and set DB_PASSWORD.
4. flask run

## Workflow
Form -> route in app.py -> db.run() sends SQL -> MySQL checks constraints and
triggers -> message shown -> table reloaded.

## Viva notes
### The five tables
- **RescueCenter:** each centre's name, address and capacity.
- **Animal:** each rescued animal's centre, rescue date, sex, estimated age and condition.
- **RescueReport:** the date, location, description and priority of a report about an animal.
- **Treatment:** the date, diagnosis, medication and outcome of an animal's treatment.
- **ReleaseRecord:** when and where an animal was released, its condition and the releasing centre.

### How they are related
- One centre has many animals (one-to-many).
- One animal has many reports and many treatments (one-to-many).
- One animal has at most one release record (one-to-one).
- One centre has many release records (one-to-many).


- CRUD: list = SELECT, Add = INSERT, Edit = UPDATE, Delete = DELETE.
- PAGES in app.py describes the five tables, so four routes serve all of them.
- SQL injection: values go in as %s parameters; table and column names come only from PAGES.
- ON DELETE CASCADE: deleting an animal removes its reports, treatments and release.
- ON DELETE SET NULL: deleting a centre keeps the animals and releases.
- UNIQUE(AnimalID) in ReleaseRecord: one release per animal.
- Six triggers: five enforce capacity rules, one fills the release centre automatically.
- MySQL cascades do not fire triggers.
- ReleaseRecord.CenterID repeats Animal.CenterID (redundancy kept as release history).
- Limit: editing a rescue date does not recheck older records.
