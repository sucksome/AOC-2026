create table input as
with rows as (
    select
        unnest(string_split(trim(content, E'\n'), E'\n')) as chars,
        unnest(range(0, len(string_split(trim(content, E'\n'), E'\n')))) as r
    from read_text('input.txt')
)
select
    unnest(string_split(chars, '')) as ch,
    unnest(
        range(0, len(string_split(chars, '')))
    ) as c,
    r
from rows;

create table combinations as
select
    i1.ch,
    i1.r as r1,
    i2.r as r2,
    i1.c as c1,
    i2.c as c2
from input as i1
inner join
    input as i2
    on
        i1.ch = i2.ch
        and i1.ch = '#'
        and i1.r >= i2.r
        and i1.c >= i2.c
        and i1.r - i2.r > 0
        and i1.r - i2.r = i1.c - i2.c;

with squares as (
    select case when max(i.ch) = '#' then 1 else 0 end as res
    from combinations as c
    inner join
        input as i
        on
            c.r1 = i.r and c.c1 = i.c
            or c.r1 = i.r and c.c2 = i.c
            or c.r2 = i.r and c.c1 = i.c
            or c.r2 = i.r and c.c2 = i.c
    group by c.r1, c.r2, c.c1, c.c2
) select sum(res) as p1_ans from squares;
