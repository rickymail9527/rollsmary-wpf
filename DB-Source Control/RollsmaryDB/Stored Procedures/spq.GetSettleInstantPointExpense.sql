SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantPointExpense]
(
	--- For 即出 Preview (Expense, BF Drink)
	/*		
	select * from mAgent where wagentcode_old='aa9999'	 and wType='AGENT'
		exec spq.GetSettleInstantPointExpense '201608','1000010180', '',''
		exec spq.GetSettleInstantPointExpense '201410','1000011099', 'kor01'		
		exec spq.GetSettleInstantPointExpense '201609','1000031235', '',''		
	*/
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLocationGrp varchar(15) ='',
	@pLineGrp nvarchar(10) =''
)
AS
BEGIN
	SET NOCOUNT ON;	

	declare @sMthEnd_ReadyPeriod varchar(6)
	set @pLineGrp=isnull(@pLineGrp,'')
	SET @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)	
	
	/*
	 DECLARE @sRtnLst TABLE
    (    	
		wAgentCodeIn		varchar(14),
		wLocation			varchar(50),
		wCurrCode			varchar(3),
		wRolling			numeric(18, 4),
		wBFDrink			numeric(18, 4),
		wBFDrink_Share		numeric(18, 4),
		wBFDrink_NonShare	numeric(18, 4),
		wBFExp				numeric(18, 4),
		wBFExp_Share		numeric(18, 4),
		wBFExp_NonShare		numeric(18, 4),
		wBFExpCard_Share	numeric(18, 4),
		wBFExpCard_NonShare	numeric(18, 4),
		wCurExp				numeric(18, 4),	
		wCurExp_Share		numeric(18, 4),	
		wCurExp_NonShare	numeric(18, 4),
		wCurExpCard_Share	numeric(18, 4),
		wCurExpCard_NonShare numeric(18, 4),
		wLocationName		nvarchar(50)
	);
	SELECT * FROM @sRtnLst
	RETURN
	*/
	
	CREATE TABLE #sRtnList 
    (	
		wAgentCodeIn		varchar(14),
		wLocation			varchar(50),
		wCurrCode			varchar(3),
		wRolling			numeric(18, 4),
		wBFDrink			numeric(18, 4),
		wBFDrink_Share		numeric(18, 4),
		wBFDrink_NonShare	numeric(18, 4),
		wBFExp				numeric(18, 4),
		wBFExp_Share		numeric(18, 4),
		wBFExp_NonShare		numeric(18, 4),
		wBFExpCard_Share	numeric(18, 4),
		wBFExpCard_NonShare	numeric(18, 4),
		wCurExp				numeric(18, 4),
		wCurExp_Share		numeric(18, 4),
		wCurExp_NonShare	numeric(18, 4),
		wCurExpCard_Share	numeric(18, 4),
		wCurExpCard_NonShare numeric(18, 4)
    );
	
	
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;with cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wCurrCode, wFxRateChip, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wCurrCode, wFxRateChip, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	, cteCompany as (
		Select 
			c.wCompNo,
			(case when c.wLocation='manila' then 'philippines' else c.wLocation end) as wLocation,
			c.wDrinkGrp
		from 
			dbo.mCompany c
		where
			(c.wLocationGrp=@pLocationGrp or isnull(@pLocationGrp,'')='')

	),
	cteAllBFTran AS
     (
	   SELECT wAgentCodeIn, wCompNo, wCurrCode, wInAmt, wTotSetAmt, wExpirePeriod, wPeriodCodeIn, wOutAmt, wStatus, wItemGrp, wSettleTranNo, wExpGroup FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wAgentCodeIn, wCompNo, wCurrCode, wInAmt, wTotSetAmt, wExpirePeriod, wPeriodCodeIn, wOutAmt, wStatus, wItemGrp, wSettleTranNo, wExpGroup FROM arch.vwBFTran AS vbt
     )
	, cteTran as (
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCurrCode       
			,sum(e.wInAmt-e.wTotSetAmt) as wBal
			,e.wExpirePeriod
			,'DRINK' as wItemGrp
			,0 as wExp
			,0 as wExp_Card			
		FROM 
			cteAllBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
		where 
			e.wAgentCodeIn =@pAgentCodeIn				
			and e.wOutAmt=0 and e.wStatus='O'
			and isnull(e.wExpirePeriod,'') <>''				
			and  e.wExpirePeriod>= @pYearMth 				
			and wItemGrp='DRINK'
			AND (
				m.wYear < @sYear
				OR (
					m.wYear = @sYear
					AND m.wMonth <= @sMonth
					)
				)
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod)) 				
		group by 
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode, e.wExpirePeriod
		UNION All
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCurrCode       
			,sum(e.wInAmt-e.wTotSetAmt) as wBal
			,e.wExpirePeriod
			,'BFEXP' as wItemGrp
			,sum((case when isnull(e.wExpGroup,'') !='UO' then e.wInAmt-e.wTotSetAmt else 0 end)) as wExp
			,sum((case when isnull(e.wExpGroup,'') ='UO' then e.wInAmt-e.wTotSetAmt else 0 end)) as wExp_Card			
		FROM 
			cteAllBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
		where 
			e.wAgentCodeIn =@pAgentCodeIn							
			and e.wStatus='O'	
			and (e.wInAmt-e.wTotSetAmt)<>0
			and wItemGrp ='BFEXP'			
			AND (
				m.wYear < @sYear
				OR (
					m.wYear = @sYear
					AND m.wMonth <= @sMonth
					)
				)
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))  				
		group by 
			e.wAgentCodeIn, 
			e.wCompNo, e.wCurrCode, e.wExpirePeriod
		UNION all
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCurCode as wCurrCode
			,e.wAmount as wBal
			,'' as wExpirePeriod
			,'EXPENSE' as wItemGrp
			,(case when e.wExpGroup !='UO' then e.wAmount else 0 end) as wExp
			,(case when e.wExpGroup='UO' and e.wExpType ='E' then e.wAmount else 0 end) as wExp_Card			
		FROM 
			dbo.eExpTran e with (nolock)
		INNER JOIN 
			dbo.mSettlePeriod m on m.wPeriodCodeIn =e.wPeriodCodeIn
		WHERE 
			m.wYear = @sYear
			AND m.wMonth = @sMonth
			and e.wAgentCodeIn =@pAgentCodeIn 
		UNION ALL
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCurrCode
			,sum(r.wRollRatio * e.wFxRateChip) as wBal
			,'' as wExpirePeriod
			,'ROLLING' as wItemGrp
			, 0 as wExp
			, 0 as wExp_Card
		FROM 
			cteAllRollTranDtl e with (nolock)
		inner join 
			dbo.eRollTranDtlRatio r with (nolock) on r.wReferRID=e.RowID
		WHERE
			e.wYear = @sYear
			AND e.wMonth = @sMonth
			and e.wAgentCodeIn =@pAgentCodeIn
			and r.wRollTypeCode in ('C', 'MI')
		group by
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode

	)
	insert into #sRtnList (wAgentCodeIn, wLocation,	wCurrCode, wRolling, 
							wBFDrink, wBFDrink_Share, wBFDrink_NonShare,
							wBFExp, wBFExp_Share, wBFExp_NonShare,	wBFExpCard_Share, wBFExpCard_NonShare,
							wCurExp, wCurExp_Share,	wCurExp_NonShare, wCurExpCard_Share, wCurExpCard_NonShare)

	SELECT 
		e.wAgentCodeIn, 
		c.wLocation, 
		e.wCurrCode, 
		sum(case when e.wItemGrp='ROLLING' then e.wBal else 0 end) as wRolling,
		sum(case when e.wItemGrp='DRINK' then e.wBal else 0 end) as wBFDrink,
		sum(case when e.wItemGrp='DRINK' and c.wDrinkGrp =0 then e.wBal else 0 end) as wBFDrink_Share,
		sum(case when e.wItemGrp='DRINK' and c.wDrinkGrp =1 then e.wBal else 0 end) as wBFDrink_NonShare,

		sum(case when e.wItemGrp='BFEXP' then e.wBal else 0 end) as wBFExp,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=0 then e.wExp else 0 end) as wBFExp_Share,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=1 then e.wExp else 0 end) as wBFExp_NonShare,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=0 then e.wExp_Card else 0 end) as wBFExpCard_Share,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=1 then e.wExp_Card else 0 end) as wBFExpCard_NonShare,

		sum(case when e.wItemGrp='EXPENSE' then e.wBal else 0 end) as wBFExp,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then e.wExp else 0 end) as wCurExp_Share,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then e.wExp else 0 end) as wCurExp_NonShare,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then e.wExp_Card else 0 end) as wCurExpCard_Share,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then e.wExp_Card else 0 end) as wCurExpCard_NonShare
	FROM
		cteTran e
	INNER JOIN
		cteCompany c on c.wCompNo=e.wCompNo
	GROUP BY
		e.wAgentCodeIn, c.wLocation, e.wCurrCode
	
	Select e.*, l.wTitle as wLocationName
	from 
		#sRtnList e
	left join dbo.mLookUp l 
		ON l.wCode=e.wLocation
		AND l.wType = 'COUNTRY'
	order by 
		e.wAgentCodeIn, e.wLocation, e.wCurrCode

	
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END


GO
