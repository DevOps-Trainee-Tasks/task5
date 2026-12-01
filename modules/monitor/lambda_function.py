import json
import os

import boto3
import requests

cloudwatch = boto3.client("cloudwatch")

def handler(event, context):
    results = []

    for url in json.loads(os.environ["SITES"]):
        try:
            status = requests.get(url, timeout=10).status_code
            available = status == 200
        except requests.RequestException as error:
            status = str(error)
            available = False

        cloudwatch.put_metric_data(
            Namespace=os.environ["PROJECT"],
            MetricData=[{
                "MetricName": "SiteFailure",
                "Dimensions": [{"Name": "Site", "Value": url}],
                "Value": int(not available)
            }]
        )

        results.append({"url": url, "status": status, "available": available})
    return results