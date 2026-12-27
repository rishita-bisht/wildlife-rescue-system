import mysql.connector
from flask import Flask, abort, flash, redirect, render_template, request

import db

app = Flask(__name__)
app.secret_key = 'mini-project'   # needed for flash messages

# One entry per page: table name, primary key and form fields.
# A field is (column, label, input type, required).
PAGES = {
    'centers': ('RescueCenter', 'CenterID', [
        ('CenterName', 'Name', 'text', True), ('Address', 'Address', 'text', True),
        ('Capacity', 'Capacity', 'number', True)]),
    'animals': ('Animal', 'AnimalID', [
        ('CenterID', 'Centre', 'select', True), ('RescueDate', 'Rescue date', 'date', True),
        ('Sex', 'Sex', 'select', True), ('EstimatedAge', 'Age', 'number', False),
        ('Condition', 'Condition', 'text', True)]),
    'reports': ('RescueReport', 'ReportID', [
        ('AnimalID', 'Animal', 'select', True), ('ReportDate', 'Date', 'date', True),
        ('Location', 'Location', 'text', True), ('Description', 'Description', 'text', False),
        ('Priority', 'Priority', 'select', True)]),
    'treatments': ('Treatment', 'TreatmentID', [
        ('AnimalID', 'Animal', 'select', True), ('TreatmentDate', 'Date', 'date', True),
        ('Diagnosis', 'Diagnosis', 'text', True), ('Medication', 'Medication', 'text', False),
        ('Outcome', 'Outcome', 'text', False)]),
    'releases': ('ReleaseRecord', 'ReleaseID', [
        ('AnimalID', 'Animal', 'select', True), ('ReleaseDate', 'Date', 'date', True),
        ('ReleaseLocation', 'Location', 'text', True),
        ('ReleaseCondition', 'Condition', 'text', True)]),
}


def get_page(page):
    if page not in PAGES:
        abort(404)
    return PAGES[page]


def read_form(fields):
    """Collect the form values and check them."""
    data = {}
    for column, label, kind, required in fields:
        value = request.form.get(column, '').strip()
        if required and not value:
            raise ValueError(label + ' is required')
        data[column] = value or None
    # A report, treatment or release cannot be older than the rescue.
    for column in ('ReportDate', 'TreatmentDate', 'ReleaseDate'):
        if column in data:
            animal = request.form.get('AnimalID')
            rows = db.run('SELECT RescueDate FROM Animal WHERE AnimalID = %s', (animal,))
            if not rows:
                raise ValueError('Animal not found')
            if data[column] < str(rows[0]['RescueDate']):
                raise ValueError('Date cannot be before the rescue date')
    return data


def error_message(e):
    if e.errno == 1644:          # raised by one of our triggers
        return e.msg
    if e.errno == 1062:
        return 'This animal is already released'
    return 'Invalid value'


def dropdowns(page, row):
    """Choices for every select box, as (value, text) pairs."""
    centres = db.run('SELECT CenterID, CenterName FROM RescueCenter')
    animals = 'SELECT AnimalID FROM Animal'
    if page == 'releases' and not row:
        animals += ' WHERE AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)'
    return {
        'CenterID': [(c['CenterID'], c['CenterName']) for c in centres],
        'AnimalID': [(a['AnimalID'], a['AnimalID']) for a in db.run(animals)],
        'Sex': [('M', 'Male'), ('F', 'Female'), ('U', 'Unknown')],
        'Priority': [(p, p) for p in ('Low', 'Medium', 'High')],
    }


@app.route('/')
def index():
    counts = {page: db.run(f'SELECT COUNT(*) AS n FROM {PAGES[page][0]}')[0]['n']
              for page in PAGES}
    return render_template('index.html', counts=counts)


@app.route('/<page>')                                   # SELECT
def show(page):
    table, key, fields = get_page(page)
    rows = db.run(f'SELECT * FROM {table} ORDER BY {key}')
    edit_id = request.args.get('edit')
    row = next((r for r in rows if str(r[key]) == edit_id), None)
    return render_template('page.html', page=page, key=key, fields=fields,
                           rows=rows, row=row, choices=dropdowns(page, row))


@app.post('/<page>/add')                                # INSERT
def add(page):
    table, key, fields = get_page(page)
    try:
        data = read_form(fields)
        columns = ', '.join(f'`{c}`' for c in data)
        marks = ', '.join(['%s'] * len(data))
        db.run(f'INSERT INTO {table} ({columns}) VALUES ({marks})', tuple(data.values()))
        flash('Added')
    except ValueError as e:
        flash(str(e))
    except mysql.connector.Error as e:
        flash(error_message(e))
    return redirect(f'/{page}')


@app.post('/<page>/<int:row_id>/edit')                  # UPDATE
def edit(page, row_id):
    table, key, fields = get_page(page)
    try:
        data = read_form(fields)
        if page == 'releases':
            del data['AnimalID']          # a release stays with its animal
        changes = ', '.join(f'`{c}` = %s' for c in data)
        db.run(f'UPDATE {table} SET {changes} WHERE {key} = %s', (*data.values(), row_id))
        flash('Updated')
    except ValueError as e:
        flash(str(e))
    except mysql.connector.Error as e:
        flash(error_message(e))
    return redirect(f'/{page}')


@app.post('/<page>/<int:row_id>/delete')                # DELETE
def delete(page, row_id):
    table, key, fields = get_page(page)
    try:
        db.run(f'DELETE FROM {table} WHERE {key} = %s', (row_id,))
        flash('Deleted')
    except mysql.connector.Error as e:
        flash(error_message(e))
    return redirect(f'/{page}')
