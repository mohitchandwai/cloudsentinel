import boto3, json, os, time

table = boto3.resource("dynamodb").Table(os.environ["TABLE"])


def handler(event, context):
    f = event["finding"]
    table.put_item(Item={
        "finding_id": f["finding_id"],
        "ts": int(time.time()),
        "resource_id": f["resource_id"],
        "score": int(event["score"]["score"]),
        "decision": "approval" if event["score"]["requires_approval"] else "auto",
        "payload": json.dumps(event, default=str),
    })
    return {"audited": True}
