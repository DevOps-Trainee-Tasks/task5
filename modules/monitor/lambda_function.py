import json
import os
import requests

def handler(event, context):
    results = []

    for url in json.loads(os.environ["SITES"]):
        try:
            status = requests.get(url, timeout=10, allow_redirects=False).status_code
            results.append({"url": url, "status": status, "available": status == 200})
        except requests.RequestException:
            results.append({"url": url, "status": None, "available": False})

    return results