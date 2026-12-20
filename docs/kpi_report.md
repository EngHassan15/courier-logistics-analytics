# Executive KPI & Operations Report (Courier & Logistics)

## 1. Core KPIs to Track
- **Delivery Rate (%)**: Delivered shipments ÷ total shipments (target: ≥ 90% in metro zones).
- **Return / RTO Rate (%)**: Returned shipments ÷ total shipments (early warning for address or COD friction).
- **Open / In-Flight Volume**: Shipments in `in_transit` or `out_for_delivery` needing daily SLA monitoring.
- **Turnaround Time (Hours)**: Average hours from `created_at` to `delivered_at` per destination hub.
- **COD Collection & Settlement Gap**: Difference between expected COD, cash collected by couriers, and cash settled to merchants.

## 2. Sample Baseline Snapshot (From Seed Dataset)
- **Total Shipments**: 3 (`TRK-1001` delivered, `TRK-1002` out for delivery, `TRK-1003` in transit).
- **Shipping Revenue**: 195.00 EGP across active orders.
- **Expected COD**: 6,550.00 EGP (1,200.00 EGP collected & settled; 4,500.00 EGP pending delivery/collection).

## 3. Operational Risks & Recommendations
1. **Tighten COD Reconciliation**: Enforce a mandatory `pending` row in `cod_payments` on shipment creation so finance teams can audit uncollected orders automatically.
2. **Flag Aging Shipments**: Alert operations whenever `out_for_delivery` exceeds 24–48 hours without a new `tracking_events` entry.
3. **Coach by Hub & Courier**: Combine `performance_rank` with return reasons before penalizing couriers—inter-hub routing delays often masquerade as courier underperformance.
