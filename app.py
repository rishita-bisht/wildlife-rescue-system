import os
from datetime import date

import mysql.connector
from flask import Flask, flash, redirect, render_template, request, url_for

import db

app = Flask(__name__)
app.secret_key = os.urandom(16)

ERRORS = {
    1644: 'Rescue centre is full',
    1062: 'This animal is already released',
    3819: 'Invalid value',
    1452: 'Record not found',
}


def text(name, required=True):
    value = request.form.get(name, '').strip()
    if not value and required:
        raise ValueError(f'{name} is required')
    return value or None


def convert(name, kind, required=True):
    value = text(name, required)
    if value is None:
        return None
    try:
        return kind(value)
    except ValueError:
        raise ValueError(f'{name} is not valid')


def check_date(animalid, value):
    rows = db.query('SELECT CenterID, RescueDate FROM Animal WHERE AnimalID = %(animalid)s',
                    {'animalid': animalid})
    if not rows:
        raise ValueError('Record not found')
    if value < rows[0]['rescuedate']:
        raise ValueError('Date cannot be before the rescue date')
    return rows[0]


def save(sql, build):
    """Read the form with build(), run the SQL and flash the result."""
    try:
        db.execute(sql, build())
        flash('Saved')
    except ValueError as e:
        flash(str(e))
    except mysql.connector.Error as e:
        app.logger.error(e)
        flash(ERRORS.get(e.errno, 'Database error'))


@app.route('/')
def index():
    tables = {'centers': 'RescueCenter', 'animals': 'Animal', 'reports': 'RescueReport',
              'treatments': 'Treatment', 'releases': 'ReleaseRecord'}
    counts = {name: db.query(f'SELECT COUNT(*) AS n FROM {table}')[0]['n']
              for name, table in tables.items()}
    return render_template('index.html', counts=counts)


@app.route('/centers', methods=['GET', 'POST'])
def centers():
    if request.method == 'POST':
        save('''INSERT INTO RescueCenter (CenterName, Address, Capacity)
                VALUES (%(centername)s, %(address)s, %(capacity)s)''',
             lambda: {'centername': text('centername'), 'address': text('address'),
                      'capacity': convert('capacity', int)})
        return redirect(url_for('centers'))
    return render_template('centers.html',
                           centers=db.query('SELECT * FROM RescueCenter ORDER BY CenterID'))


@app.route('/animals', methods=['GET', 'POST'])
def animals():
    if request.method == 'POST':
        save('''INSERT INTO Animal (CenterID, RescueDate, Sex, EstimatedAge, `Condition`)
                VALUES (%(centerid)s, %(rescuedate)s, %(sex)s, %(estimatedage)s, %(condition)s)''',
             lambda: {'centerid': convert('centerid', int),
                      'rescuedate': convert('rescuedate', date.fromisoformat),
                      'sex': text('sex'),
                      'estimatedage': convert('estimatedage', float, required=False),
                      'condition': text('condition')})
        return redirect(url_for('animals'))
    return render_template(
        'animals.html',
        animals=db.query('''SELECT a.*, c.CenterName FROM Animal a
                            JOIN RescueCenter c ON c.CenterID = a.CenterID
                            ORDER BY a.AnimalID'''),
        centers=db.query('SELECT * FROM RescueCenter ORDER BY CenterName'))


@app.post('/animals/<int:animalid>/condition')
def update_condition(animalid):
    def build():
        if not db.query('SELECT AnimalID FROM Animal WHERE AnimalID = %(animalid)s',
                        {'animalid': animalid}):
            raise ValueError('Record not found')
        return {'animalid': animalid, 'condition': text('condition')}

    save('UPDATE Animal SET `Condition` = %(condition)s WHERE AnimalID = %(animalid)s', build)
    return redirect(url_for('animals'))


@app.route('/reports', methods=['GET', 'POST'])
def reports():
    if request.method == 'POST':
        def build():
            data = {'animalid': convert('animalid', int),
                    'reportdate': convert('reportdate', date.fromisoformat),
                    'location': text('location'),
                    'description': text('description', required=False),
                    'priority': text('priority')}
            check_date(data['animalid'], data['reportdate'])
            return data

        save('''INSERT INTO RescueReport (AnimalID, ReportDate, Location, Description, Priority)
                VALUES (%(animalid)s, %(reportdate)s, %(location)s, %(description)s, %(priority)s)''',
             build)
        return redirect(url_for('reports'))
    return render_template(
        'reports.html',
        reports=db.query('SELECT * FROM RescueReport ORDER BY ReportID'),
        animals=db.query('SELECT * FROM Animal ORDER BY AnimalID'))


@app.post('/reports/<int:reportid>/delete')
def delete_report(reportid):
    try:
        db.execute('DELETE FROM RescueReport WHERE ReportID = %(reportid)s',
                   {'reportid': reportid})
        flash('Deleted')
    except mysql.connector.Error as e:
        app.logger.error(e)
        flash('Database error')
    return redirect(url_for('reports'))


@app.route('/treatments', methods=['GET', 'POST'])
def treatments():
    if request.method == 'POST':
        def build():
            data = {'animalid': convert('animalid', int),
                    'treatmentdate': convert('treatmentdate', date.fromisoformat),
                    'diagnosis': text('diagnosis'),
                    'medication': text('medication', required=False),
                    'outcome': text('outcome', required=False)}
            check_date(data['animalid'], data['treatmentdate'])
            return data

        save('''INSERT INTO Treatment (AnimalID, TreatmentDate, Diagnosis, Medication, Outcome)
                VALUES (%(animalid)s, %(treatmentdate)s, %(diagnosis)s, %(medication)s, %(outcome)s)''',
             build)
        return redirect(url_for('treatments'))
    return render_template(
        'treatments.html',
        treatments=db.query('SELECT * FROM Treatment ORDER BY TreatmentID'),
        animals=db.query('SELECT * FROM Animal ORDER BY AnimalID'))


@app.route('/releases', methods=['GET', 'POST'])
def releases():
    if request.method == 'POST':
        def build():
            data = {'animalid': convert('animalid', int),
                    'releasedate': convert('releasedate', date.fromisoformat),
                    'releaselocation': text('releaselocation'),
                    'releasecondition': text('releasecondition')}
            data['centerid'] = check_date(data['animalid'], data['releasedate'])['centerid']
            return data

        save('''INSERT INTO ReleaseRecord
                (AnimalID, CenterID, ReleaseDate, ReleaseLocation, ReleaseCondition)
                VALUES (%(animalid)s, %(centerid)s, %(releasedate)s,
                        %(releaselocation)s, %(releasecondition)s)''', build)
        return redirect(url_for('releases'))
    return render_template(
        'releases.html',
        releases=db.query('SELECT * FROM ReleaseRecord ORDER BY ReleaseID'),
        animals=db.query('''SELECT * FROM Animal WHERE AnimalID NOT IN
                            (SELECT AnimalID FROM ReleaseRecord) ORDER BY AnimalID'''))
