import requests

def handler(event, context):
    try:
        status = requests.get(event["url"], timeout=10, allow_redirects=False).status_code
        return {"status": status, "available": status == 200}
    except requests.RequestException:
        return {"status": None, "available": False}