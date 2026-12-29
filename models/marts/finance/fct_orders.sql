with orders as (

    select
        order_id,
        customer_id

    from {{ ref('stg_jaffle_shop__orders') }}

),

payments as (

    select
        order_id,
        amount,
        status

    from {{ ref('stg_stripe__payments') }}

),

order_payments as (

    select
        order_id,
        sum(amount) as amount

    from payments

    where status = 'success'

    group by 1

),

final as (

    select
        orders.order_id,
        orders.customer_id,
        coalesce(order_payments.amount, 0) as amount

    from orders

    left join order_payments using (order_id)

)

select * from final