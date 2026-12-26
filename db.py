import os
import mysql.connector

def connect():
    return mysql.connector.connect(
        host=os.environ['DB_HOST'], user=os.environ['DB_USER'],
        password=os.environ['DB_PASSWORD'], database=os.environ['DB_NAME'])

def query(sql, params=None):
    conn = connect()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params or {})
        return [{k.lower(): v for k, v in row.items()} for row in cur.fetchall()]
    finally:
        conn.close()

def execute(sql, params=None):
    conn = connect()
    try:
        cur = conn.cursor()
        cur.execute(sql, params or {})
        conn.commit()
    finally:
        conn.close()
