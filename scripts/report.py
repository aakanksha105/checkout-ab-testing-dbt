"""Export the decision metrics from the local dbt build."""
import math
from pathlib import Path

import duckdb

root = Path(__file__).resolve().parents[1]
with duckdb.connect(str(root / "checkout.duckdb"), read_only=True) as db:
    cursor = db.execute("select * from main.experiment_inference")
    result = dict(zip((col[0] for col in cursor.description), cursor.fetchone(), strict=True))
r = result
p = math.erfc(abs(r["conversion_z"]) / math.sqrt(2))
srm_p = math.erfc(math.sqrt(r["srm_chi_square"] / 2))
decision = (
    "The simulated treatment clears the conversion threshold. Run a real experiment before making a product decision."
    if p < .05 and srm_p >= .05 and r["ci_low"] > 0
    else "The simulated test does not support rollout under the decision criteria."
)
(root / "analysis/decision.md").write_text(f"""# Checkout experiment decision

| Variant | Assigned visitors | Purchasers | Conversion | Revenue per visitor |
|---|---:|---:|---:|---:|
| Control | {r['n_control']:,} | {r['control_conversions']:,} | {r['control_rate']:.2%} | ${r['control_rpv']:.2f} |
| Treatment | {r['n_treatment']:,} | {r['treatment_conversions']:,} | {r['treatment_rate']:.2%} | ${r['treatment_rpv']:.2f} |

**Conversion lift** {r['lift'] * 100:+.2f} percentage points ({r['relative_lift']:+.1%} relative).
The 95% confidence interval spans {r['ci_low'] * 100:+.2f} to {r['ci_high'] * 100:+.2f} percentage points.
The two-sided conversion p-value is {p:.4f}. The 50/50 allocation check yields p = {srm_p:.4f}.

**Decision.** {decision}

Revenue per visitor is descriptive. This dataset contains simulated purchases and
does not measure actual checkout performance, refunds, or customer experience.
""")
