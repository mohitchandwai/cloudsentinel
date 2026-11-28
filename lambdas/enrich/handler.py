import boto3

s3 = boto3.client("s3")
SEVERITY = {"s3-bucket-public-read-prohibited": "HIGH"}


def handler(event, context):
    d = event["detail"]
    rid = d["resourceId"]
    tags = {}
    try:
        tags = {t["Key"]: t["Value"][:50] for t in s3.get_bucket_tagging(Bucket=rid)["TagSet"]}
    except Exception:
        pass
    return {
        "finding_id": event["id"],
        "resource_id": rid,
        "resource_type": d["resourceType"],
        "rule": d["configRuleName"],
        "severity": SEVERITY.get(d["configRuleName"], "MEDIUM"),
        "exposure": "public",
        "tags": tags,
    }
