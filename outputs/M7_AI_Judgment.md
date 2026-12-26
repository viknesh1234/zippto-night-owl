# M7 – AI Judgment Analysis

## 1. Overview

AI tools were used during the Zippto Night Owl project to support SQL query development, Python debugging, data analysis, and interpretation of business results.

However, AI-generated outputs were not accepted without verification. Important calculations and findings were validated using SQL queries, Python analysis, and the source dataset.

## 2. AI Mistakes Identified and Corrected

### Mistake 1: Refund GMV Calculation

- **AI mistake:** Refund GMV was initially double-subtracted.
- **Correction:** Refund GMV was already stored as a negative value. The calculation was corrected to sum the original GMV values without subtracting refunds again.
- **Validation:** Verified using SQL aggregation.

### Mistake 2: Refund Rate Calculation

- **AI mistake:** Refund rate was initially calculated using the refund transaction timestamp.
- **Correction:** Refunds were matched to their original delivered orders using the order ID suffix (`-R`).
- **Validation:** Recalculated refund rates using the original order timestamp.
- **Result:** Day refund rate: 1.81%; Night refund rate: 2.72%.

### Mistake 3: Timestamp Parsing

- **AI mistake:** The initial Python timestamp parser expected a `T` separator.
- **Correction:** The actual timestamps used a space separator. The parser was adjusted to extract the first 19 characters.
- **Validation:** Checked the parsed timestamps against the source data.

### Mistake 4: Business Interpretation

- **AI risk:** An increase in night orders could be interpreted as profitable growth.
- **Correction:** Evaluated contribution per assigned user alongside order frequency.
- **Finding:** Free delivery increased night order frequency by 14.86%, but reduced contribution per assigned user by ₹12.48.
- **Decision:** Permanent free delivery was not recommended.

## 3. How AI Was Used

- Structuring SQL queries for business questions.
- Debugging Python code.
- Explaining statistical test results.
- Supporting analysis and documentation.

## 4. Human Verification

AI-generated suggestions and outputs were checked through:

- SQL query validation.
- Python calculations.
- Dataset-level checks.
- Cross-checking business metrics and experiment results.

## 5. Key Learning

AI is a useful assistant for analysis and problem-solving, but its outputs must be validated before making business decisions.

The final decisions in this project were based on verified data and business impact, not AI suggestions alone.
