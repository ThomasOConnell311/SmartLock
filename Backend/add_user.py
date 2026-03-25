import shutil
import sqlite3
from pathlib import Path


Database_path = "database.db"
Photos_path = Path("photos")


def connect_this_thang_babbbbyyy():
    return sqlite3.connect(Database_path)

def add_person():
    
    name = input("whoo?")
    source_photo = input("photo path?")
    photo_path = Path(source_photo)

    if not photo_path.exists() or not photo_path.is_file():
        print("That isnt there dog")
        return

    destination = Photos_path / photo_path.name
    shutil.copy2(photo_path, destination)

    conn = connect_this_thang_babbbbyyy()
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO users (name, image_path) VALUES (?, ?)",
        (name, str(destination)),
    )
    conn.commit()
    conn.close()

    print(f"Added {name} with photo saved to {destination}")


def main():
    add_person()


if __name__ == "__main__":
    main()
