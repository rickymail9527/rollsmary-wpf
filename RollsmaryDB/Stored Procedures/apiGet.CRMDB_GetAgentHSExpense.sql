SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentHSExpense]
(	
	-- CRM Dashboard
	-- 6. GetAgentHSExpense
	-- exec apiGet.CRMDB_GetAgentHSExpense '1000010180', '201504', 2
	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pYearMth		VARCHAR(6)='',
	@pMthInterval	INT=1
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(		
		wAverageMthExpHKD			NUMERIC(18,4)	NOT NULL default(0),	-- 平均月消費(HKD)
		wNonSettleExpenseHKD		NUMERIC(18,4)	NOT NULL default(0),	-- 累積欠消費(HKD)
		wType						VARCHAR(10)		NOT NULL,				-- CRM新五大類別 1=食, 2=住, 3=行,4=購, 5=樂
		wAccumulateEatTimes			NUMERIC(18,4)	NOT NULL default(0),	-- 累積消費次數
		wAccumulateEatExpenseHKD	NUMERIC(18,4)	NOT NULL default(0)		-- 累積消費(HKD)	
	);	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	Declare @sTotalAmountHKD numeric(22,4)
	Declare @sAvgAmountHKD numeric(18,4)
	declare @sNonSettleExpenseHKD numeric(18,4)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sFrYearMth VARCHAR(6)	

	SET @sFrYearMth = convert(varchar(6), DATEADD(MONTH,  (@pMthInterval-1) * -1, convert(datetime, @pYearMth+'01')), 112)
	
	CREATE TABLE #sExpTran (		
		wType					 varchar(10),		
		wAccumulateEatTimes		 numeric(18, 4),
		wAccumulateEatExpenseHKD numeric(18, 4)		
	)

	;with cteTran as (
		SELECT 
			wType =
			(case when ex.wExpTypeCode in ('DRINK') then	
						'1'
			  	  when ex.wExpTypeCode in ('HOTEL') then	
							'2'
				  when ex.wExpTypeCode in ('CAR', 'HP', 'HP_CAR','SHIP') then	
							'3'
			      when ex.wExpTypeCode in ('OTHER') then	
							'4'
				  when ex.wExpTypeCode in ('TICKET 1','TICKET 2') then	
							'5'
				  else
							''
				  end
			)
			,(p.wYear+p.wMonth) as wYearMth
			,ex.wCurCode as wCurrCode
			,ex.wAmount as wAmount			
		FROM 
			dbo.eExpTran ex
		inner join
			dbo.mSettlePeriod p on p.wPeriodCodeIn=ex.wPeriodCodeIn AND p.wCageCodeIn = ex.wCageCodeIn
		WHERE 
			ex.wAgentCodeIn = @sAgentCodeIn
			and wYear+wMonth between @sFrYearMth and @pYearMth
			and ex.wExpGroup='CRM'
			and ex.wExpTypeCode in ('CAR','DRINK','HOTEL','HP','HP_CAR','OTHER','SHIP','TICKET 1','TICKET 2')
	)

	insert into #sExpTran(wType, wAccumulateEatTimes, wAccumulateEatExpenseHKD)
		Select 		
			e.wType,
			count(*),
			sum(wAmount * m.wFxRate) as wAmountHKD
		from 
			cteTran e
		inner join 
			mCurrencyPeriod m on m.wYearMth=e.wYearMth and m.wCurrCode=e.wCurrCode and m.wToCurrCode='HKD'
		where 
			m.wToCurrCode='HKD'
		group by
			e.wType
			--, m.wYearMth

	Select @sTotalAmountHKD=sum(wAccumulateEatExpenseHKD) from #sExpTran
	
	set @sAvgAmountHKD =isnull(@sTotalAmountHKD,0)/@pMthInterval

	
	-- BF Expense

		;with cteSettle as (
			Select 
				e.RowID,
				sum(r.wAmount) as wSettleAmt
			from 
				dbo.eBFTranSettle r with (nolock)
			inner join 
				dbo.eBFTran e with (nolock) on e.RowID =r.wBFRID
			inner join 
				dbo.eBFTran s with (nolock) on s.RowID =r.wSettleRID
			inner join
				dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn =s.wPeriodCodeIn AND m.wCageCodeIn = s.wCageCodeIn
			where
				m.wYear+m.wMonth <=@pYearMth
				and e.wAgentCodeIn=@pAgentCodeIn 
				and e.wItemGrp ='BFEXP'
			group by
				e.RowID
		),
		cteBFExpTran as (		
			SELECT 
				  (p.wYear+ p.wMonth) as wYearMth
				  ,e.wCurrCode       				  
				  ,sum(e.wInAmt- isnull(s.wSettleAmt, 0)) as wBalance			
			FROM 
				eBFTran e with (nolock)
			inner join 
				mSettlePeriod p with (nolock) on p.wPeriodCodeIn =e.wPeriodCodeIn AND p.wCageCodeIn = e.wCageCodeIn
			inner join 
				mCompany c on c.wCompNo=e.wCompNo
			left join 
				cteSettle s on s.RowID=e.RowID
			where 
				wAgentCodeIn =@pAgentCodeIn
				and wItemGrp= 'BFEXP'
				and p.wYear+p.wMonth <=@pYearMth
				and e.wInAmt <>0 
				and e.wOutAmt = 0								
			group by 
				p.wYear, p.wMonth,e.wCurrCode
			having 
				sum(e.wInAmt- isnull(s.wSettleAmt, 0))<>0
		)
		Select 
			@sNonSettleExpenseHKD=isnull(sum(wBalance  * m.wFxRate),0)
		from 
			cteBFExpTran  e
		inner join 
			mCurrencyPeriod m on m.wYearMth=e.wYearMth and m.wCurrCode=e.wCurrCode and m.wToCurrCode='HKD'
		where 
			m.wToCurrCode='HKD'
		
	--Return
	Select 
		wAverageMthExpHKD=isnull(@sAvgAmountHKD,0)
		,wNonSettleExpenseHKD=isnull(@sNonSettleExpenseHKD,0)
		,wType
		,wAccumulateEatTimes, 
		wAccumulateEatExpenseHKD
	from 
		#sExpTran
	
	IF OBJECT_ID('tempdb..#sExpTran') IS NOT NULL 
		DROP TABLE #sExpTran
END
GO
