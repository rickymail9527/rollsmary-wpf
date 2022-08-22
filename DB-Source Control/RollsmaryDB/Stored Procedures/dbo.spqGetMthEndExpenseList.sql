SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetMthEndExpenseList]
(
	/*
		exec dbo.spqGetMthEndExpenseList 0, '201404', '1000010180','',''
	*/
  @pCompNo	INT,
  @pYearMth varchar(6),
  @pAgentCodeIn varchar(14),
  @pExpTran_CRM XML,  
  @pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  
	declare @sDocHandle	INT

	--for edmx
	/*
	Select 
		cast('' as NVARCHAR(5))		as wGrp,
		cast('' as NVARCHAR(15))	as wLocationGrp,
		cast(0  as INT)				as wSortSeq,
		cast(0  as INT)				as wCompNo, 
		cast('' as NVARCHAR(30))	as wCompCName, 
		cast('' as NVARCHAR(18))	as wAgentCode, 
	    cast('' as NVARCHAR(30))	as wAgentCName,
		cast('' as NVARCHAR(40))	as wAgentEName,	
		cast('' as NVARCHAR(30))	as wAgentCode_Display,		
		cast('' as varchar(18))	as wAgentCodeIn, 
		cast('' as NVARCHAR(10))	as wCurrCode,	
		cast(0  as INT)				as wExp_Hotel_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Hotel_Amount,		
		cast(0  as INT)				as wExp_Ship_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Ship_Amount,		
		cast(0  as INT)				as wExp_HP_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_HP_Amount,	
		cast(0  as INT)				as wExp_AirTicket_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_AirTicket_Amount,	
		cast(0  as INT)				as wExp_Drink_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Drink_Amount,
		cast(0  as INT)				as wExp_Ticket_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Ticket_Amount,	
		cast(0  as INT)				as wExp_Car_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Car_Amount,
		cast(0  as INT)				as wExp_Other_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Other_Amount,	
		cast(0  as INT)				as wExp_Internal_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_Internal_Amount,
		cast(0  as INT)				as wExp_External_Qty,
		cast(0  as NUMERIC(18,4))	as wExp_External_Amount,		
		cast(0  as NUMERIC(18,4))	as wTotal_Amount	
	return 
	*/

	Create TABLE #sTranList
		(
			wGrp						VARCHAR(5),
			wLocationGrp 				varchar(15),
			wSortSeq					INT,
			wCompNo						INT, 
			wCompCName					NVARCHAR(30), 
			wAgentCode					NVARCHAR(18), 
	    	wAgentCName					NVARCHAR(30),
			wAgentEName					NVARCHAR(40),
			wAgentCode_Display			NVARCHAR(30),
			wAgentCodeIn 				varchar(14), 
			wCurrCode					VARCHAR(3),			
			wExp_Hotel_Qty			INT,
			wExp_Hotel_Amount		NUMERIC(18,4),		
			wExp_Ship_Qty			INT,
			wExp_Ship_Amount		NUMERIC(18,4),		
			wExp_HP_Qty				INT,
			wExp_HP_Amount			NUMERIC(18,4),			
			wExp_AirTicket_Qty		INT,
			wExp_AirTicket_Amount	NUMERIC(18,4),			
			wExp_Drink_Qty			INT,
			wExp_Drink_Amount		NUMERIC(18,4),			
			wExp_Ticket_Qty			INT,
			wExp_Ticket_Amount		NUMERIC(18,4),		
			wExp_Car_Qty			INT,
			wExp_Car_Amount			NUMERIC(18,4),			
			wExp_Other_Qty			INT,
			wExp_Other_Amount		NUMERIC(18,4),		
			wExp_Internal_Qty		INT,
			wExp_Internal_Amount	NUMERIC(18,4),		
			wExp_External_Qty		INT,
			wExp_External_Amount	NUMERIC(18,4),		
			wTotal_Amount				NUMERIC(18,4)	
		)

    CREATE TABLE #sLocCompList 
		(
			wCompNo INT,			
			wCName NVARCHAR(30),
			wCurr VARCHAR(3),			
			wSortSeq INT,
			wStatus VARCHAR(2),
			wMain smallint,
			wLocationGrp varchar(15)			
		);

	  CREATE TABLE #sExpTran_Rollex
		(
			wCompLocationGrp varchar(15),			
			wAgentCodeIn 	 varchar(14),
			wCompNo			 INT,	
			wCount_I		 INT,
			wAmount_I		 NUMERIC(18,4),
			wCount_E		 INT,
			wAmount_E		 NUMERIC(18,4)			
		);



	-- Get Comp List
	Insert into #sLocCompList (wCompNo, wCName, wCurr, wSortSeq, wStatus, wMain, wLocationGrp)
		Select m.wCompNo, m.wCName, m.wCurrCode, m.wSortSeq, m.wStatus, m.wMain, wLocationGrp 
			From mCompany m			
		Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp) and (m.wCompNo=@pCompNo or @pCompNo=0)

	insert into #sTranList (wGrp, wLocationGrp, wSortSeq, wCompNo, wCompCName, wAgentCode, wAgentCName, wAgentEName, wAgentCode_Display, wAgentCodeIn, wCurrCode, 		
						wExp_Hotel_Qty,		wExp_Hotel_Amount, 
						wExp_Ship_Qty,		wExp_Ship_Amount,		
						wExp_HP_Qty,		wExp_HP_Amount,		
						wExp_AirTicket_Qty, wExp_AirTicket_Amount,		
						wExp_Drink_Qty,		wExp_Drink_Amount,		
						wExp_Ticket_Qty,	wExp_Ticket_Amount,
						wExp_Car_Qty,		wExp_Car_Amount,
						wExp_Other_Qty,		wExp_Other_Amount,	
						wExp_Internal_Qty,	wExp_Internal_Amount,
						wExp_External_Qty,	wExp_External_Amount,		
						wTotal_Amount)	
	Select	(case when wLocationGrp='mac01' then '0' else '1' end) as wGrp, 
						wLocationGrp, wSortSeq, c.wCompNo, c.wCName, a.wAgentCode, a.wCName, a.wEName, a.wAgentCode_Display, a.wAgentCodeIn, c.wCurr,		
						0 as wExp_Hotel_Qty,	0 as wExp_Hotel_Amount, 
						0 as wExp_Ship_Qty,		0 as wExp_Ship_Amount,		
						0 as wExp_HP_Qty,		0 as wExp_HP_Amount,		
						0 as wExp_AirTicket_Qty,0 as wExp_AirTicket_Amount,		
						0 as wExp_Drink_Qty,	0 as wExp_Drink_Amount,		
						0 as wExp_Ticket_Qty,	0 as wExp_Ticket_Amount,
						0 as wExp_Car_Qty,		0 as wExp_Car_Amount,
						0 as wExp_Other_Qty,	0 as wExp_Other_Amount,	
						0 as wExp_Internal_Qty, 0 as wExp_Internal_Amount,
						0 as wExp_External_Qty, 0 as wExp_External_Amount,		
						0 as wTotal_Amount	
	from #sLocCompList c
	cross join (Select * from mAgent where wAgentCodeIn=@pAgentCodeIn and wType ='AGENT') as a
	/*
	
	set @pExpTran_CRM=convert(xml,'<result>
			  <ResponseCode>0</ResponseCode>
			  <Msg>Success</Msg>
			  <Datetime>2014-06-30 19:33:13</Datetime>
			  <Count>2</Count>
				<data>
					<expenseSummary>
						<compNo>60</compNo>
						<expenseType>飛機票</expenseType>
						<expenseCount>1</expenseCount>
						<expenseAmount>2000</expenseAmount>
					</expenseSummary>
					<expenseSummary>
						<compNo>10</compNo>
						<expenseType>船票</expenseType>
						<expenseCount>2</expenseCount>
						<expenseAmount>0</expenseAmount>
					</expenseSummary>
					<expenseSummary>
						<compNo>31</compNo>
						<expenseType>車費</expenseType>
						<expenseCount>2</expenseCount>
						<expenseAmount>1500</expenseAmount>
					</expenseSummary>
			  </data>
			</result>')
	*/
	INSERT INTO #sExpTran_Rollex (
			wCompLocationGrp, wAgentCodeIn, wCompNo, 	
			wCount_I, wAmount_I, wCount_E, wAmount_E)		
		SELECT wCompLocationGrp, wAgentCodeIn, wCompNo,				
				SUM((case when wExpType='I' then 1 else 0 end)) as wExp_I,
				SUM((case when wExpType='I' then wAmount else 0 end)) as wAmount_I,
				SUM((case when wExpType='E' then 1 else 0 end)) as wExp_E,
				SUM((case when wExpType='E' then wAmount else 0 end)) as wAmount_E
		FROM vwExpTran 
		where wExpGroup ='UO' and wDeductType !='X'
				and wYearMth=@pYearMth
				and (wCompLocationGrp=@pLocationGrp or @pLocationGrp='')
				and (wCompNo=@pCompNo or @pCompNo=0)
				and (wAgentCodeIn=@pAgentCodeIn)
		group by wCompLocationGrp, wAgentCodeIn, wCompNo

	if isnull((Select count(*) from #sExpTran_Rollex),0)>0
	begin
		update t set t.wExp_Internal_Qty =isnull(r.wCount_I,0),
					 t.wExp_Internal_Amount  =isnull(r.wAmount_I,0),
					 t.wExp_External_Qty  =isnull(r.wCount_E,0), 
					 t.wExp_External_Amount  =isnull(r.wAmount_E,0)
		from #sTranList t
		left join #sExpTran_Rollex r on r.wCompNo =t.wCompNo 
	end
	
	-- Convert CRM Expense
	if convert(NVARCHAR(2000), @pExpTran_CRM)<>'' 
	begin	
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pExpTran_CRM	
		begin try 
			SELECT
    			*
			INTO
    			#sExpTran_CRM
			FROM OPENXML (@sDocHandle, 'result/data/expenseSummary', 3)
			WITH (	
				compNo INT,
				expenseType NVARCHAR(50),
				expenseCount INT,
				expenseAmount numeric(18,4)
			)
		end try
		begin catch 		
			declare 
				@vLogInfo		NVARCHAR(MAX),    	
				@vRtnCode		INT,
				@vLogRtnErrMsg	NVARCHAR(MAX)        
			set @vLogInfo = cast(ERROR_NUMBER() as nvarchar) +':'+ ERROR_MESSAGE() + convert(NVARCHAR(2000), @pExpTran_CRM)			
			exec spa.WriteErrorLog 10, @pCompNo, N'spqGetMthEndExpenseList', @vLogInfo , @vRtnCode output, @vLogRtnErrMsg output
			goto ErrorHandle
		end catch
		--	Move Non-category Type to Other (Oversea)
		update #sExpTran_CRM set expenseType='OTHER'	 where expenseType not in (N'酒店房', N'飛機票',N'飲食')
																and compno in (Select wCompNo from #sLocCompList where wLocationGrp<>'mac01')
		
		update #sExpTran_CRM set expenseType='HOTEL'	 where expenseType=N'酒店房'
		update #sExpTran_CRM set expenseType='SHIP'		 where expenseType=N'船票'
		update #sExpTran_CRM set expenseType='HP'		 where expenseType=N'直昇機票'
		update #sExpTran_CRM set expenseType='AIRTICKET' where expenseType=N'飛機票'
		update #sExpTran_CRM set expenseType='DRINK'	 where expenseType=N'飲食'
		update #sExpTran_CRM set expenseType='TICKET'	 where expenseType like N'%演唱會%'
		update #sExpTran_CRM set expenseType='CAR'		 where expenseType = N'車務'
		update #sExpTran_CRM set expenseType='OTHER'	 where expenseType = N'其他消費'
		
		-- Move Non- Category Type to 'OTHER'
		update #sExpTran_CRM set expenseType='OTHER'	 where expenseType 
																not in 
																	('HOTEL','SHIP','HP', 'AIRTICKET','DRINK','TICKET','CAR','OTHER')
		
		update t set t.wExp_Hotel_Qty  = isnull(r.wExp_Hotel_Qty,0),
					 t.wExp_Hotel_Amount  =isnull(r.wExp_Hotel_Amount, 0),
					 t.wExp_Ship_Qty = isnull(r.wExp_Ship_Qty, 0),
					 t.wExp_Ship_Amount = isnull(r.wExp_Ship_Amount, 0),
					 t.wExp_HP_Qty = isnull(r.wExp_HP_Qty, 0),
					 t.wExp_HP_Amount = isnull(r.wExp_HP_Amount, 0),
					 t.wExp_AirTicket_Qty  = isnull(r.wExp_AirTicket_Qty, 0),
					 t.wExp_AirTicket_Amount = isnull(r.wExp_AirTicket_Amount, 0),
					 t.wExp_Drink_Qty = isnull(r.wExp_Drink_Qty, 0),
					 t.wExp_Drink_Amount = isnull(r.wExp_Drink_Amount, 0),
					 t.wExp_Ticket_Qty = isnull(r.wExp_Ticket_Qty, 0),
					 t.wExp_Ticket_Amount = isnull(r.wExp_Ticket_Amount, 0),
					 t.wExp_Car_Qty = isnull(r.wExp_Car_Qty, 0),
					 t.wExp_Car_Amount = isnull(r.wExp_Car_Amount, 0),
					 t.wExp_Other_Qty = isnull(r.wExp_Other_Qty, 0),
					 t.wExp_Other_Amount = isnull(r.wExp_Other_Amount, 0)
		from #sTranList t
		left join 
			(Select CompNo as wCompNo,				
				sum((case when expenseType='HOTEL' then expenseCount else 0 end)) as wExp_Hotel_Qty,
				sum((case when expenseType='HOTEL' then expenseAmount else 0 end)) as wExp_Hotel_Amount,
				sum((case when expenseType='SHIP' then expenseCount else 0 end)) as wExp_Ship_Qty,
				sum((case when expenseType='SHIP' then expenseAmount else 0 end)) as wExp_Ship_Amount,
				sum((case when expenseType='HP' then expenseCount else 0 end)) as wExp_HP_Qty,
				sum((case when expenseType='HP' then expenseAmount else 0 end)) as wExp_HP_Amount,
				sum((case when expenseType='AIRTICKET' then expenseCount else 0 end)) as wExp_AirTicket_Qty,
				sum((case when expenseType='AIRTICKET' then expenseAmount else 0 end)) as wExp_AirTicket_Amount,
				sum((case when expenseType='DRINK' then expenseCount else 0 end)) as wExp_Drink_Qty,
				sum((case when expenseType='DRINK' then expenseAmount else 0 end)) as wExp_Drink_Amount,
				sum((case when expenseType='TICKET' then expenseCount else 0 end)) as wExp_Ticket_Qty,
				sum((case when expenseType='TICKET' then expenseAmount else 0 end)) as wExp_Ticket_Amount,
				sum((case when expenseType='CAR' then expenseCount else 0 end)) as wExp_Car_Qty,
				sum((case when expenseType='CAR' then expenseAmount else 0 end)) as wExp_Car_Amount,
				sum((case when expenseType='OTHER' then expenseCount else 0 end)) as wExp_Other_Qty,
				sum((case when expenseType='OTHER' then expenseAmount else 0 end)) as wExp_Other_Amount
				from #sExpTran_CRM group by compNo) as r on r.wCompNo =t.wCompNo 
	end

ErrorHandle:

	-- Sum Total
	update #sTranList set wTotal_Amount =	wExp_Hotel_Amount + wExp_Ship_Amount +
											wExp_HP_Amount + wExp_AirTicket_Amount +
											wExp_Drink_Amount +	wExp_Ticket_Amount + 
											wExp_Car_Amount + wExp_Other_Amount +
											wExp_Internal_Amount + wExp_External_Amount 


	--Select * from #sExpTran_CRM 
	--Select * from #sExpTran_Rollex

	delete from #sTranList where wExp_Hotel_Qty=0 
								and wExp_Ship_Qty=0  
								and wExp_HP_Qty=0
								and wExp_AirTicket_Qty=0
								and wExp_Drink_Qty=0
								and wExp_Ticket_Qty=0  
								and wExp_Car_Qty=0
								and wExp_Other_Qty=0
								and wExp_Internal_Qty=0
								and wExp_External_Qty=0

	Select * from #sTranList order by wGrp, wSortSeq 
	
	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
		DROP TABLE #sTranList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sExpTran_Rollex') IS NOT NULL
		DROP TABLE #sExpTran_Rollex
END





GO
