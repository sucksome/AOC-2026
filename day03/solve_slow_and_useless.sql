create table input as
with rows as (
    select
        unnest(string_split(trim(content, E'\n'), E'\n')) as chars,
        unnest(range(0, len(string_split(trim(content, E'\n'), E'\n')))) as r
    from read_text('sample.txt')
)
select
    unnest(string_split(chars, '')) as ch,
    unnest(
        range(0, len(string_split(chars, '')))
    ) as c,
    r
from rows;

set variable n = sqrt((select count(*) from input))::bigint;
set variable nn = (select count(*) from input);
create macro get_cell1(idx) as idx // getvariable('nn');
create macro get_cell2(idx) as idx % getvariable('nn');
create macro get_col(idx) as idx % getvariable('n');
create macro get_row(idx) as idx // getvariable('n');

with recursive combinations (num, res) as (
    select
        0,
        0
    union all
    select
        c.num + 1,
        (
            case
                when
                    get_cell1(c.num + 1) <> get_cell2(c.num + 1)
                    and get_row(get_cell1(c.num + 1))
                    >= get_row(get_cell2(c.num + 1))
                    and get_col(get_cell1(c.num + 1))
                    >= get_col(get_cell2(c.num + 1))
                    and abs(
                        get_col(get_cell1(c.num + 1))
                        - get_col(get_cell2(c.num + 1))
                    )
                    = abs(
                        get_row(get_cell1(c.num + 1))
                        - get_row(get_cell2(c.num + 1))
                    )
                    and max(i.ch) = '#'
                    then 1
                else 0
            end
        )
    from combinations as c
    inner join
        input as i
        on
            i.r = get_row(get_cell1(c.num + 1))
            and i.c = get_col(get_cell1(c.num + 1))
            or
            i.r = get_row(get_cell1(c.num + 1))
            and i.c = get_col(get_cell2(c.num + 1))
            or
            i.r = get_row(get_cell2(c.num + 1))
            and i.c = get_col(get_cell1(c.num + 1))
            or
            i.r = get_row(get_cell2(c.num + 1))
            and i.c = get_col(get_cell2(c.num + 1))
    where c.num + 1 < getvariable('nn') * getvariable('nn')
    group by c.num
) select sum(res) as p1_ans from combinations;
