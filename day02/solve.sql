create table input as
with chars as (
    select string_split(trim(content, E'\n'), '') as seq
    from read_text('input.txt')
) select
    unnest(range(1, len(seq) + 1)) as row_no,
    unnest(seq) as ch
from chars;

create table waypoints as
with recursive pattern (color, pos) as (
    select
        'r',
        1
    union all
    select
        case
            when color = 'r' then 'o'
            when color = 'o' then 'y'
            when color = 'y' then 'g'
            when color = 'g' then 'b'
            when color = 'b' then 'v'
            when color = 'v' then 'r'
        end,
        pos + 1
    from pattern
    where pos < 6000
) select * from pattern;

with recursive walk (position, idx) as (
    select
        1,
        0
    union all
    (
        select
            wy.pos,
            w.idx + 1
        from walk as w
        inner join waypoints as wy
            on
                w.position < wy.pos and wy.color = (
                    select ch from input
                    where row_no = idx + 1
                )
        order by 1 limit 1
    )
) select max(position) - 1 as p1_ans from walk;

with recursive walk2 (position, vis) as (
    select
        1,
        []::BIGINT[]
    union all
    (
        select
            min(wy.pos),
            list_append(any_value(w.vis), i.row_no)
        from walk2 as w
        inner join input as i on (not list_contains(w.vis, i.row_no))
        inner join waypoints as wy on (w.position < wy.pos and i.ch = wy.color)
        group by i.row_no, i.ch
        order by 1 desc limit 1
    )
) select max(position) - 1 as p2_ans from walk2;
