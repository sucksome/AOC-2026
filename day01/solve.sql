create table input as
select unnest(string_split(trim(content, E'\n'), E'\n')) as n
from read_text('input.txt');

with top3 as (
    select
        n::INT as n,
        count(*) as cnt
    from input
    group by 1
    order by 2 desc limit 3
),
bottom3 as (
    select
        n::INT as n,
        count(*) as cnt
    from input
    group by 1
    order by 2 limit 3
)
select
    (select product(n) from top3) as p1_ans,
    (select product(n) from bottom3) as p2_ans;
