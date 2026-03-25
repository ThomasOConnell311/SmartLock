import sqlite3

conn = sqlite3.connect('database.db')
cursor = conn.cursor()

cursor.execute("""
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    image_path TEXT
)
""")

cursor.execute(
    "INSERT INTO users (name, image_path) VALUES (?, ?)",
    ("James", "photos/James.jpeg")
)



conn.commit()
conn.close()

print("database initialized")