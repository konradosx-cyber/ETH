{{ config(group = 'fraud_risk', access='protected') }}

select
*
from {{ ref('stg_transactions_enriched')}}

where from_address in ('0x8b74ba7c19d03c0f5dfb519498c6522378fb1e0b', '0x4c1545b236fa7863d76df207b8bc47ac4588ab7f')