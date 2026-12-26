# M5 – Power BI Dashboard Documentation

## 1. Project Overview

The Zippto Night Owl Power BI Dashboard provides an overview of order performance, GMV, night-time operations, city-wise performance, and delivery efficiency.

The dashboard helps evaluate the business performance of Zippto's late-night grocery operations across four cities.

## 2. Tools Used

- Microsoft Power BI
- Power Query
- DAX
- CSV Dataset

## 3. Dataset

**Source:** `cleaned_orders.csv`

The cleaned dataset contains 335,647 order records across four cities:

- Bengaluru
- Mumbai
- Gurugram
- Hyderabad

## 4. Key Performance Indicators (KPIs)

| KPI               | Dashboard Value |
| ----------------- | --------------: |
| Total Orders      |            336K |
| Total GMV         |        ₹181.10M |
| Delivered Orders  |            317K |
| Night Order Share |          16.89% |

## 5. Dashboard Visualizations

1. **Day vs Night Orders Chart** – Compares order volumes during day and night.
2. **Daily Day vs Night Orders Trend** – Tracks daily order trends across both time periods.
3. **City-wise GMV** – Compares GMV across the four cities.
4. **Night Orders by City** – Shows night-time order distribution by city.
5. **Night Variable Contribution by City** – Compares night-time variable contribution across cities.
6. **Day vs Night On-time Delivery Rate** – Compares delivery performance between day and night.

## 6. Dashboard Design

- Dark Navy KPI cards for highlighting key metrics.
- Blue and Teal colors for distinguishing Day and Night performance.
- Light Grey page background with White chart backgrounds.
- Consistent visual layout for easier interpretation.

## 7. Important Calculation Notes

- Night operations are defined as orders placed between 12:00 AM and 4:00 AM.
- Night Order Share is calculated for the post-launch period beginning September 28, 2026.
- Night Variable Contribution excludes fixed store operating costs.
- The daily trend visual excludes November 23, 2026, because the final date contains incomplete data.

## 8. Conclusion

The Power BI dashboard provides a consolidated view of Zippto's business performance and late-night operations. It helps compare day and night order trends, identify city-level performance differences, and monitor delivery efficiency and contribution.
