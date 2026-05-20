import cv2
import pytesseract
import sys
import re

img_path = sys.argv[1]

img = cv2.imread(img_path)

# resize
img = cv2.resize(img, None, fx=2.5, fy=2.5, interpolation=cv2.INTER_CUBIC)

gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

# blur
gray = cv2.GaussianBlur(gray, (5,5), 0)

# threshold
_, thresh = cv2.threshold(gray, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)

# invert
thresh = 255 - thresh

# OCR
config = "--oem 3 --psm 7 -c tessedit_char_whitelist=abcdefghijklmnopqrstuvwxyz0123456789"
text = pytesseract.image_to_string(thresh, config=config)

# clean
text = text.strip().lower().replace(" ", "")
text = re.sub(r'[^a-z0-9]', '', text)

print(text)
