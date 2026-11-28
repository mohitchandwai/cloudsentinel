import importlib.util, pathlib

p = pathlib.Path(__file__).parent.parent / "lambdas/score/handler.py"
spec = importlib.util.spec_from_file_location("score", p)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def f(tags):
    return {"finding": {"severity": "HIGH", "exposure": "public", "tags": tags}}


def test_pii_needs_approval():
    r = m.handler(f({"data": "PII"}), None)
    assert r["score"] == 75 and r["requires_approval"]


def test_non_sensitive_auto():
    r = m.handler(f({"data": "none"}), None)
    assert r["score"] == 25 and not r["requires_approval"]


def test_prod_always_approval():
    r = m.handler(f({"data": "none", "env": "prod"}), None)
    assert r["requires_approval"]
