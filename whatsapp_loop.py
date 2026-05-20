import pywhatkit as kit
import time

phone_number = "+917982507165"   # yaha number dal
message = "bhej"           # yaha message dal

# start time (2 min baad)
hour = time.localtime().tm_hour
minute = time.localtime().tm_min + 2

for i in range(30):
    kit.sendwhatmsg(phone_number, f"{message} ({i+1})", hour, minute)
    
    # next message 1 min baad
    minute += 1
    if minute >= 60:
        minute = 0
        hour += 1

    time.sleep(5)
