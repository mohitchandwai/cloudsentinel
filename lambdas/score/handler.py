SEV = {"LOW": 1, "MEDIUM": 2, "HIGH": 3, "CRITICAL": 4}
EXP = {"internal": 1, "vpc": 2, "public": 3}
SENS = {"none": 1, "internal": 2, "pii": 3}
THRESHOLD = 30


def handler(event, context):
    f = event["finding"]
    sens = f["tags"].get("data", "none").lower()
    raw = SEV[f["severity"]] * EXP[f["exposure"]] * SENS.get(sens, 1)
    score = round(raw / 36 * 100)  # max = 4*3*3
    prod = f["tags"].get("env", "").lower() == "prod"
    return {"score": score, "requires_approval": score >= THRESHOLD or prod}
