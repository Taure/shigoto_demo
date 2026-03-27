#!/usr/bin/env python3
"""
Shigoto traffic simulator.

Sends HTTP requests to the demo API to generate background job traffic.
Watch the shigoto_board dashboard at http://localhost:8080/shigoto

Usage: python3 scripts/simulate.py
"""

import json
import time
import urllib.request
import urllib.error
import random
import sys
from datetime import datetime

BASE = "http://localhost:8080/api"

def post(path, data=None):
    url = f"{BASE}/{path}"
    body = json.dumps(data or {}).encode()
    req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            return json.loads(resp.read())
    except urllib.error.URLError as e:
        return {"error": str(e)}

def get(path):
    url = f"{BASE}/{path}"
    try:
        with urllib.request.urlopen(url, timeout=5) as resp:
            return json.loads(resp.read())
    except urllib.error.URLError as e:
        return {"error": str(e)}

def log(msg):
    ts = datetime.now().strftime("%H:%M:%S")
    print(f"[{ts}] {msg}")

def main():
    log("Shigoto traffic simulator starting...")
    log(f"Dashboard: http://localhost:8080/shigoto")
    log(f"Press Ctrl+C to stop\n")

    # Check if app is running
    stats = get("stats")
    if "error" in stats:
        log(f"ERROR: Cannot connect to {BASE}/stats")
        log("Start the app first: rebar3 shell --sname demo")
        sys.exit(1)

    log(f"Connected! Current stats: {stats}\n")

    cycle = 0
    try:
        while True:
            cycle += 1

            # Steady traffic: emails
            for _ in range(2):
                user = f"user{random.randint(1, 1000)}@example.com"
                result = post("email", {"to": user})
                log(f"Email -> {user} (job #{result.get('job_id', '?')})")
                time.sleep(0.3)

            # Steady traffic: webhook
            result = post("webhook", {"url": f"https://api.example.com/hook/{random.randint(1,100)}"})
            log(f"Webhook enqueued (job #{result.get('job_id', '?')})")

            # Every 10 cycles: report
            if cycle % 10 == 0:
                result = post("report", {"type": random.choice(["monthly", "quarterly", "annual"])})
                log(f"Report enqueued (job #{result.get('job_id', '?')})")

            # Every 30 cycles: batch
            if cycle % 30 == 0:
                result = post("batch")
                log(f"Batch created: {result.get('jobs', 0)} jobs (batch #{result.get('batch_id', '?')})")

            # Every 60 cycles: burst (trip circuit breaker)
            if cycle % 60 == 0:
                log("\n*** WEBHOOK BURST - sending 20 webhooks to trip circuit breaker ***")
                for i in range(20):
                    post("webhook", {"url": f"https://flaky.example.com/burst/{i}"})
                log("*** Burst complete - check dashboard for circuit breaker state ***\n")

            # Print stats every 15 cycles
            if cycle % 15 == 0:
                stats = get("stats")
                if "error" not in stats:
                    log(f"Stats: available={stats.get('available', 0)} "
                        f"executing={stats.get('executing', 0)} "
                        f"completed={stats.get('completed', 0)} "
                        f"discarded={stats.get('discarded', 0)}")

            time.sleep(1)

    except KeyboardInterrupt:
        log("\nSimulation stopped.")
        stats = get("stats")
        if "error" not in stats:
            log(f"Final stats: {stats}")

if __name__ == "__main__":
    main()
