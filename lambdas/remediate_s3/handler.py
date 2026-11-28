import boto3, botocore

s3 = boto3.client("s3")
BLOCK = dict(BlockPublicAcls=True, IgnorePublicAcls=True,
             BlockPublicPolicy=True, RestrictPublicBuckets=True)


def handler(event, context):
    b = event["finding"]["resource_id"]
    try:
        before = s3.get_public_access_block(Bucket=b)["PublicAccessBlockConfiguration"]
    except botocore.exceptions.ClientError:
        before = None  # nothing configured earlier
    s3.put_public_access_block(Bucket=b, PublicAccessBlockConfiguration=BLOCK)
    after = s3.get_public_access_block(Bucket=b)["PublicAccessBlockConfiguration"]
    return {"action": "enable_block_public_access", "before": before,
            "after": after, "verified": all(after.values())}
