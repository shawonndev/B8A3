-- Query 1 
SELECT
  b.id AS booking_id,
  u.name AS attendee_name,
  b.event_id AS event_id,
  e.title AS event_title,
  b.tickets_booked AS tickets_booked,
  b.total_price AS total_price,
  b.status AS status
FROM
  bookings AS b
  INNER JOIN events AS e ON b.event_id = e.id
  INNER JOIN users AS u ON b.attendee_id = u.id
ORDER BY
  b.id ASC;



  
  -- Query 2
select e.id as event_id,e.title as title,e.category as category  from events as e
where NOT EXISTS(
  select * from bookings as b
  where b.event_id=e.id
)
order by e.id asc;




  -- Query 3
select e.id as event_id, title, available_seats, price from events as e
where e.category ='tech' and e.available_seats >0  and e.date >='2027-02-01 09:00:00+06'
order by e.date asc,e.id asc;




  -- Query 4
select e.id as event_id,e.title, count(*) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold , sum(b.total_price) as revenue
   from bookings as b
inner join  events as e on e.id=b.event_id
where b.status='confirmed'
group by e.id
having count(*)>2
order by revenue desc,e.id asc;


 
