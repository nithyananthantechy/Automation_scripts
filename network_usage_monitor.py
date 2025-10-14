import matplotlib
matplotlib.use('Agg')  # Use non-interactive backend for PyInstaller compatibility

import psutil

import sqlite3
import time
import threading
import tkinter as tk
from tkinter import ttk
import matplotlib.pyplot as plt
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
import datetime

DB_NAME = "network_usage.db"

def init_db():
    conn = sqlite3.connect(DB_NAME)
    cursor = conn.cursor()
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS usage (
            timestamp INTEGER PRIMARY KEY,
            bytes_sent INTEGER,
            bytes_recv INTEGER
        )
    ''')
    conn.commit()
    conn.close()

def record_usage():
    prev_sent = psutil.net_io_counters().bytes_sent
    prev_recv = psutil.net_io_counters().bytes_recv

    while True:
        time.sleep(60)
        current_sent = psutil.net_io_counters().bytes_sent
        current_recv = psutil.net_io_counters().bytes_recv

        delta_sent = current_sent - prev_sent
        delta_recv = current_recv - prev_recv
        timestamp = int(time.time())

        conn = sqlite3.connect(DB_NAME)
        cursor = conn.cursor()
        cursor.execute("INSERT INTO usage VALUES (?, ?, ?)", (timestamp, delta_sent, delta_recv))
        conn.commit()
        conn.close()

        prev_sent = current_sent
        prev_recv = current_recv

def get_usage_since(seconds_ago):
    start_time = int(time.time()) - seconds_ago

    conn = sqlite3.connect(DB_NAME)
    cursor = conn.cursor()
    cursor.execute("SELECT timestamp, bytes_sent + bytes_recv FROM usage WHERE timestamp >= ?", (start_time,))
    rows = cursor.fetchall()
    conn.close()

    timestamps = [datetime.datetime.fromtimestamp(row[0]) for row in rows]
    values = [row[1] for row in rows]
    return timestamps, values

def format_bytes(bytes_val):
    for unit in ['B', 'KB', 'MB', 'GB']:
        if bytes_val < 1024.0:
            return f"{bytes_val:.2f} {unit}"
        bytes_val /= 1024.0
    return f"{bytes_val:.2f} TB"

def update_display():
    label = time_dropdown.get()
    seconds = TIME_OPTIONS[label]
    timestamps, values = get_usage_since(seconds)
    total = sum(values)
    usage_label.config(text=f"Total Usage: {format_bytes(total)}")

    ax.clear()
    ax.plot(timestamps, [v / 1024**2 for v in values], label="Usage (MB)")
    ax.set_title(f"Network Usage - {label}")
    ax.set_ylabel("MB")
    ax.set_xlabel("Time")
    ax.legend()
    fig.autofmt_xdate()
    canvas.draw()

    root.after(10000, update_display)  # every 10 seconds

# --- UI ---
root = tk.Tk()
root.title("📡 Network Usage Monitor")
root.geometry("600x500")

main_frame = ttk.Frame(root, padding=10)
main_frame.pack(fill="both", expand=True)

ttk.Label(main_frame, text="📶 Network Usage", font=("Arial", 16, "bold")).pack()

TIME_OPTIONS = {
    "Last 1 Hour": 3600,
    "Last 2 Hours": 2 * 3600,
    "Last 12 Hours": 12 * 3600,
    "Last 24 Hours": 24 * 3600,
    "Last 7 Days": 7 * 86400,
}
time_dropdown = ttk.Combobox(main_frame, values=list(TIME_OPTIONS.keys()))
time_dropdown.current(0)
time_dropdown.pack(pady=5)

usage_label = ttk.Label(main_frame, text="Loading...", font=("Arial", 12))
usage_label.pack(pady=5)

# Plot area
fig, ax = plt.subplots(figsize=(6, 3), dpi=100)
canvas = FigureCanvasTkAgg(fig, master=main_frame)
canvas.get_tk_widget().pack(fill="both", expand=True)

# Init DB and threads
init_db()
threading.Thread(target=record_usage, daemon=True).start()
update_display()
root.mainloop()
