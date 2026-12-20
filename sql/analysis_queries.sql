-- 1. مؤشرات الأداء التشغيلية العامة (Executive KPIs)
WITH shipment_metrics AS (
    SELECT
        COUNT(*) AS total_shipments,
        SUM(CASE WHEN current_status = 'delivered' THEN 1 ELSE 0 END) AS delivered_count,
        SUM(CASE WHEN current_status = 'returned' THEN 1 ELSE 0 END) AS returned_count,
        SUM(CASE WHEN current_status NOT IN ('delivered', 'returned') THEN 1 ELSE 0 END) AS open_shipments,
        SUM(shipping_fee) AS total_shipping_revenue,
        SUM(cod_amount) AS total_expected_cod
    FROM shipments
)
SELECT
    total_shipments,
    delivered_count,
    returned_count,
    open_shipments,
    ROUND(delivered_count * 100.0 / NULLIF(total_shipments, 0), 2) AS delivery_rate_pct,
    ROUND(returned_count * 100.0 / NULLIF(total_shipments, 0), 2) AS return_rate_pct,
    total_shipping_revenue,
    total_expected_cod
FROM shipment_metrics;

-- 2. أداء المناديب وترتيبهم (Courier Performance & Ranking)
WITH courier_stats AS (
    SELECT
        cr.courier_id,
        cr.full_name AS courier_name,
        h.hub_name,
        COUNT(s.shipment_id) AS assigned_shipments,
        SUM(CASE WHEN s.current_status = 'delivered' THEN 1 ELSE 0 END) AS delivered_shipments,
        COALESCE(SUM(p.amount_collected), 0) AS cash_collected
    FROM couriers cr
    JOIN hubs h ON cr.hub_id = h.hub_id
    LEFT JOIN shipments s ON cr.courier_id = s.courier_id
    LEFT JOIN cod_payments p ON s.shipment_id = p.shipment_id
    GROUP BY cr.courier_id, cr.full_name, h.hub_name
)
SELECT
    courier_name,
    hub_name,
    assigned_shipments,
    delivered_shipments,
    ROUND(delivered_shipments * 100.0 / NULLIF(assigned_shipments, 0), 2) AS completion_rate_pct,
    cash_collected,
    RANK() OVER (ORDER BY delivered_shipments DESC, cash_collected DESC) AS performance_rank
FROM courier_stats;

-- 3. فجوة تحصيل وتسوية الكاش (COD Reconciliation Gap)
SELECT
    c.company_or_name AS merchant,
    COALESCE(SUM(s.cod_amount), 0) AS expected_cod,
    COALESCE(SUM(p.amount_collected), 0) AS collected_cod,
    COALESCE(SUM(CASE WHEN p.settlement_status = 'settled_to_merchant' THEN p.amount_collected ELSE 0 END), 0) AS settled_cod,
    COALESCE(SUM(s.cod_amount), 0) - COALESCE(SUM(p.amount_collected), 0) AS uncollected_gap,
    COALESCE(SUM(p.amount_collected), 0) - COALESCE(
        SUM(CASE WHEN p.settlement_status = 'settled_to_merchant' THEN p.amount_collected ELSE 0 END), 0
    ) AS pending_settlement_gap
FROM customers c
LEFT JOIN shipments s ON c.customer_id = s.customer_id
LEFT JOIN cod_payments p ON s.shipment_id = p.shipment_id
GROUP BY c.customer_id, c.company_or_name
ORDER BY pending_settlement_gap DESC;

-- 4. متوسط زمن التسليم بالساعات لكل مخزن وجهة (Delivery Turnaround Time)
SELECT
    h.hub_name AS destination_hub,
    COUNT(*) AS delivered_shipments,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, s.created_at, s.delivered_at)), 2) AS avg_delivery_hours
FROM shipments s
JOIN hubs h ON s.destination_hub_id = h.hub_id
WHERE s.current_status = 'delivered'
  AND s.delivered_at IS NOT NULL
GROUP BY h.hub_id, h.hub_name
ORDER BY avg_delivery_hours ASC;
