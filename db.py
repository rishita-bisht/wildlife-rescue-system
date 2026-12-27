import os
import mysql.connector

def run(sql, values=()):
    """Run one SQL statement. SELECT gives back a list of rows."""
    conn = mysql.connector.connect(
        host=os.environ['DB_HOST'], user=os.environ['DB_USER'],
        password=os.environ['DB_PASSWORD'], database=os.environ['DB_NAME'])
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, values)
        rows = cur.fetchall() if cur.with_rows else []
        conn.commit()
        return rows
    finally:
        conn.close()
