
{{ config(materialized='incremental', incremental_strategy='append')}}

WITH token_transfers_aggs AS
(select
transaction_hash,
count(*) as token_transfer_count
from {{ ref('stg_token_transfers')}}
group by transaction_hash)

select

t.hash,
t.block_number,
t.date,
t.from_address,
t.to_address,
t.value,
t.receipt_contract_address,
t.input,
token_transfers_aggs.token_transfer_count,

case
    when t.receipt_contract_address != '' then 'contract_creation'
    when token_transfers_aggs.transaction_hash is not null then 'token_transfer'
    when t.input = '0x' and t.value > 0 then 'plain_eth_transfer'
    else 'other'
end as transaction_category

from {{ ref('stg_transactions') }} t

left join token_transfers_aggs

on t.hash = token_transfers_aggs.transaction_hash


{% if is_incremental() %}

where date >= (select max(date) from {{ this }} )

{% endif %}