CREATE DATABASE IF NOT EXISTS Customers_transactions;
set SQL_SAFE_UPDATES=0;
update customers set Gender=null where Gender='';
update customers set Age=null where Age='';
alter Table Customers Modify AGE INT NULL;
select * from customers;
Create Table Transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL(10,3),
Sum_payments DECIMAL (10,2));

LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\Transactions_final.csv'
INTO TABLE Transactions
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

select ID_client, Round(Sum(Sum_payments)/count(ID_check),2) as avg_check, Round(Sum(Sum_payments)/12,2) as avg_monthly_amount,
count(ID_check) as total_transactions from transactions
where date_new between '2015-06-01' and '2016-06-01'
group by ID_client
Having count(distinct date_format(date_new, '%Y-%m'))=12;

set @total_year_trn=(select count(*) from transactions where date_new between '2015-06-01' and '2016-06-01');
set @total_year_sum=(select sum(sum_payments) from transactions where date_new between '2015-06-01' and '2016-06-01');
select date_format(date_new,'%Y-%m') as month, round(avg(sum_payments),2) as avg_check_monthly, count(ID_check)/count(distinct ID_client) as avg_trn_per_client,
count(distinct ID_client)as active_clients, round(count(Id_check)/@total_year_trn*100,2) as trn_share_pct, round(sum(sum_payments)/@total_year_sum*100,2) as amount_share_pct
from transactions
where date_new between '2015-06-01' and '2016-06-01'
group by month
order by month;

select date_format(t.date_new,'%Y-%m') as month, coalesce(c.Gender,'NA') as gender, count(t.Id_check) as trn_count, round(sum(t.Sum_payments),2)as total_spend,
round(count(t.ID_client)*100/sum(count(t.ID_client)) over(partition by date_format(t.date_new, '%Y-%m')),2) as gender_share_pct,
round(sum(t.Sum_payments)*100/Sum(sum(t.Sum_payments)) over (partition by date_format(t.date_new, '%Y-%m')),2) as spend_share_pct
from transactions t 
left join customers c on t.ID_client=c.Id_client
where t.date_new between '2015-06-01' and '2016-06-01'
group by month, gender
order by month, gender;

select case when c.Age is null then 'Unknown' else concat (floor(c.Age/10)*10, '-', floor(c.Age/10)*10+9) end as age_group, 
sum(t.Sum_payments) as total_sum, count(t.Id_check) as total_transactions, round(sum(t.Sum_payments)/4,2) as avg_quarter_sum 
from transactions t     
left join customers c on t.ID_client=c.Id_client
where t.date_new between '2015-06-01' and '2016-06-01'
group by age_group;
