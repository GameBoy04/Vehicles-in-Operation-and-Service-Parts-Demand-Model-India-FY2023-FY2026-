# Vehicles in Operation and Service-Parts Demand Model (India, FY2023–FY2026)

Estimates how much scheduled service-parts demand recent Indian passenger cars generate, which parts, models, fuel types and states drive it, and how much the answer depends on the assumptions behind it.

## Dashboard Overview
<img width="1316" height="834" alt="1 Overview" src="https://github.com/user-attachments/assets/535ae851-ee36-41ac-9f3f-0b46ce7c9ada" />


## The question and the short answer

**Question:** For 8 popular models (cars up to 4 years old), what is the scheduled-parts demand, where does it come from, and how far can the numbers be trusted?

**Answer:** about **₹343 crore in FY2026** across about **42.6 lakh cars**. Cabin filters, oil filters and spark plugs make up about 65% of it. The *level* depends mainly on how far cars are driven and how many due services are actually performed. The *fuel mix* of demand is far less sensitive than the total.

Tools: SQL Server (T-SQL) and Power BI.

## Results (FY2026)

| Measure | Result |
|---|---|
| Cars in operation (modelled) | 42,58,578 |
| Scheduled-parts cost | ₹343.0 crore (₹805 per car) |
| Top 3 parts | Cabin filter ₹74.8, oil filter ₹74.3, spark plugs ₹73.4 crore |
| Top states | Maharashtra ₹44.2, Uttar Pradesh ₹37.9, Gujarat ₹30.7 crore |
| Share of ACMA aftermarket (₹1,08,453 crore) | 0.32% (a scale check only) |

| | FY2023 | FY2024 | FY2025 | FY2026 |
|---|---|---|---|---|
| Cars in operation | 932,054 | 1,959,224 | 3,033,509 | 4,258,578 |
| Parts cost (₹ crore) | 1.2 | 44.5 | 166.6 | 343.0 |

FY2023 is ramp-up: the fleet is built from zero in April 2022, so growth reflects the fleet building up, not market growth.

## Key findings

1. **Three routine parts are about 65% of cost.**
2. **CNG and hybrid cars cost more per car than their fleet share suggests.** CNG is 26.5% of cars but 30.7% of cost. Hybrids are 2.6% of cars but 10.6% of cost. Cost per car per year: petrol ₹583, CNG ₹933, diesel ₹1,510, hybrid ₹3,320, EV ₹527.
3. **Older cars cost far more.** Three-year-old cars are 21% of the fleet but 42% of cost, since most parts fall due after a few years (partly an effect of the four-year window).
4. **EVs are slightly cheaper on scheduled parts**, but this excludes brake pads and tyres, so it understates any EV advantage.

## How sensitive is it?

The total moves with usage and service compliance, not with fuel-mix assumptions:

| Scenario | Effect on FY2026 total |
|---|---|
| Cab usage 63,000 km/year | +41% |
| Annual km ±20% | +17% / −16% |
| Only 70% / 85% of due services performed | −30% / −15% |
| CNG share ±10 points | ±2.5% |
| EV share ×0.5 / ×1.5 | +0.4% / −0.4% |

The level of demand is uncertain by roughly −30% to +40%. Full table in [docs/methodology.md](docs/methodology.md).

## Data sources

| Data | Source |
|---|---|
| Registrations by maker, state, fuel and month (Jan 2022–Sep 2026) | VAHAN export |
| Model-wise sales | AutoPunditz, Autocar India |
| Service intervals, capacities, cylinder counts | Owner's manuals for each modelled vehicle |
| Part prices (57 rows: 47 genuine OEM, 10 aftermarket) | Online parts listings |
| Aftermarket benchmark | ACMA FY2025 and FY2026 reports |
| Recalls | SIAM recall data (context only) |

## Main limitations

- Only cars registered from April 2022 (ages 0 to 3), 8 models and 8 scheduled parts. Brake pads, tyres, batteries, wipers and labour are excluded.
- Model counts are **estimated** from VAHAN maker totals and national sales shares, because VAHAN has no model field. Haryana is excluded (its data before June 2024 was inflated about 30 times).
- Of 139 assumptions, **99 are assumed** and 40 observed. Annual km is the biggest driver of the total.
- Costs reflect the replacements the manuals prescribe, not observed workshop behaviour.
- ACMA covers all vehicle types and parts, so 0.32% is a rough scale check, not a reconciliation.

## Key recommendations and takeaways from the modeling are:

1. Think about high-utilisation fleet segments (ex - commercial/cab duty cycles and higher-mileage models) and service components that drive the highest costs when planning inventory and service capacity. Usage intensity is the single biggest lever on replacement part volume.
2. Separate aggregate demand forecasting from powertrain-mix planning while fuel-split shifts (CNG, Hybrid, EV) have modest impact on total FY2026 parts spend, they materially alter component-level demand across powertrains.
  
  
## Author

*Aymaan Khuraishi* 
*aymaan.khuraishi@gmail.com*
