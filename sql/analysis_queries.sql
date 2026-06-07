create database if not exists ecommerce_db
use ecommerce_db;

drop table if exists user_orders;

##建表
create table if not exists user_orders(
	order_id varchar(50) comment '订单ID',
	product_id varchar(50) comment '商品ID',
	category_id varchar(50) comment '类别ID',
	category_code varchar(100) comment '类别层级',
	brand varchar(100) comment '品牌',
	price decimal(10,2) comment '单价',
	user_id varchar(50) comment '用户ID',
	age int comment '年龄',
	sex varchar(10) comment '性别',
	local varchar(50) comment '地区',
	order_date date comment '日期',
	order_month int comment '月份',
	order_hour int comment '小时',
	weekday int comment '星期',
	buy_cnt int comment '购买数量',
	amount decimal(10,2) comment '总金额'
) engine = InnoDB default charset = utf8mb4 comment = '电商用户订单交易表';

select * from user_orders limit 10;
select count(*) from user_orders;

##计算总销售额（GMV）
select
	sum(amount) as total_sales,
	count(distinct order_id) as total_order,
	sum(buy_cnt) as total_products_sold,
##计算平均客单价（AOV = 总金额/订单数）
	round(sum(amount)/count(distinct order_id),2) as avg_order_value,
##计算件单价
	sum(amount)/sum(buy_cnt) as avg_product_price
from user_orders;

##月度销售数据
select
	order_month as '月份',
	sum(amount) as'月销售总额',
	count(distinct order_id) as '月总订单量',
	round(sum(amount) / count(distinct order_id),2) as '月客单价'
from user_orders
group by order_month 
order by order_month asc;

##用户下单习惯（时间维度，微观周期）
####星期维度分析
select
	weekday as '星期',
	count(distinct order_id) as '订单量',
	sum(amount) as '销售额'
from user_orders
group by weekday 
order by weekday asc;

####24小时维度分析
select 
	order_hour as '小时点',
	count(distinct order_id) as '订单量',
	sum(amount) as '销售额'
from user_orders
group by order_hour
order by count(distinct order_id) desc;

##核心用户画像分析
####性别偏好与消费力分析
select
	sex as '性别',
	count(distinct user_id) as '购买人数',
	count(distinct order_Id) as '总订单量',
	sum(amount) as '贡献销售额',
	round(sum(amount)/count(distinct order_id), 2) as '客单价'
from user_orders
group by sex;

####年龄段消费特征分析（通过case when进行年龄分段）
select
	case
		when age < 20 then '19岁及以下'
		when age between 20 and 29 then '20-29岁'
		when age between 30 and 39 then '30-39岁'
		else '40岁及以上'
	end as '年龄段',
	count(distinct user_id) as '人数',
	sum(amount) as '总消费额',
	round(sum(amount)/count(distinct order_id), 2) as '客单价'
from user_orders
group by
	case
		when age < 20 then '19岁及以下'
		when age between 20 and 29 then '20-29岁'
		when age between 30 and 39 then '30-39岁'
		else '40岁及以上'
	end
order by 总消费额 desc;
	
####地域消费力排行（空间维度）
select
	local as '省份/地区',
	sum(amount) as '销售额',
	count(distinct order_id) as '订单量',
	count(distinct user_id) as '消费买家数'
from user_orders
group by local
order by 销售额 desc
limit 10;

##商品品类与品牌表现（产品维度）
#### top10 热销商品品类
select
	category_code as '商品品类',
	sum(buy_cnt) as '销量(件)',
	sum(amount) as '销售额'
from user_orders
group by category_code
order by 销售额 desc
limit 10;

#### top10 核心商品排行
select
	brand as '品牌',
	count(distinct order_id) as '订单量',
	sum(amount) as '品牌销售额'
from user_orders
where brand is not null and brand <> ''
group by brand
order by 品牌销售额 desc
limit 10;