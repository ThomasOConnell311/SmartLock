import sqlite3
import cv2
import face_recognition
from pathlib import Path


def main():
    db = Path(__file__).resolve().parent.parent / "Backend" / "database.db"
    conn = sqlite3.connect(db)
    cursor = conn.cursor()
    cursor.execute("SELECT name, image_path FROM users")
    users = cursor.fetchall()
    conn.close()

    known_names = []
    known_encodings = []

    for name, image_path in users:
        image = face_recognition.load_image_file(Path(__file__).resolve().parent.parent / "Backend" / image_path)
        encodings = face_recognition.face_encodings(image)
        if encodings:
            known_names.append(name)
            known_encodings.append(encodings[0])

    video_capture = cv2.VideoCapture(0)

    while True:
        ret, frame = video_capture.read()
        if not ret:
            break

        rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        face_locations = face_recognition.face_locations(rgb_frame)
        face_encodings = face_recognition.face_encodings(rgb_frame, face_locations)

        for (top, right, bottom, left), face_encoding in zip(face_locations, face_encodings):
            matches = face_recognition.compare_faces(known_encodings, face_encoding)
            name = "Unknown"

            if True in matches:
                name = known_names[matches.index(True)]

            cv2.rectangle(frame, (left, top), (right, bottom), (0, 0, 255), 2)
            cv2.putText(frame, name, (left + 6, bottom - 6), cv2.FONT_HERSHEY_DUPLEX, 0.5, (255, 255, 255), 1)

        cv2.imshow("Video", frame)
        if cv2.waitKey(1) == ord("q"):
            break

    video_capture.release()
    cv2.destroyAllWindows()

if __name__ == "__main__":
    main()
