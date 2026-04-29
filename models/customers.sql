{{ config(materialized='table') }}

with customers as (
    select
        id as customer_id,
        first_name,
        last_name
    from {{ source('raw_public', 'raw_customers') }}
),

orders as (
    select
        user_id,
        min(order_date)  as first_order,
        max(order_date)  as most_recent_order,
        count(id)        as number_of_orders
    from {{ source('raw_public', 'raw_orders') }}
    group by user_id
),

payments as (
    select
        o.user_id,
        sum(p.amount) as customer_lifetime_value
    from {{ source('raw_public', 'raw_payments') }} p
    join {{ source('raw_public', 'raw_orders') }} o on p.order_id = o.id
    group by o.user_id
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    o.first_order,
    o.most_recent_order,
    o.number_of_orders,
    p.customer_lifetime_value
from customers c
left join orders o   on c.customer_id = o.user_id
left join payments p on c.customer_id = p.user_id
