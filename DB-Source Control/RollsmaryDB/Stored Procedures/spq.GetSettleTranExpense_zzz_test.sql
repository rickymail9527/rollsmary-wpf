SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranExpense_zzz_test]
(
	--- For 綜合出糧 Preview (Curr Expense, BF Drink, BF Expense)
	/*		
		exec spq.GetSettleTranExpense '201510','1000010180', ''	
	*/
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),	
	@pLineGrp nvarchar(10) =''
)
AS
BEGIN
	SET NOCOUNT ON;	

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBFTran VARCHAR(1),
				@sUseArchExpTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eBFTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchBFTran OUTPUT;	--varchar(1)

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)


		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	declare @sMthEnd_ReadyPeriod varchar(6)
	set @pLineGrp=isnull(@pLineGrp,'')
	SET @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)	
	
	/*
	 DECLARE @sRtnLst TABLE
    (    	
		wAgentCodeIn		varchar(14),
		wCompNo				int,
		wCompCName			nvarchar(60),
		wCageCodeIn			varchar(14),
		wCageCName			nvarchar(60),
		wSortSeq			int,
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
		wLocationName		nvarchar(50),
		wIsAllowSettleExp	varchar(5)
	);
	SELECT * FROM @sRtnLst
	RETURN
	*/
	
	CREATE TABLE #sRtnList 
    (	
		wAgentCodeIn		varchar(14),
		wCompNo				int,
		wCompCName			nvarchar(60),
		wCageCodeIn			varchar(14),
		wCageCName			nvarchar(60),
		wSortSeq			int,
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
	
	
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	;with cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wFxRateChip, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wFxRateChip, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteAllBFTran AS (
	   SELECT ebt.wAgentCodeIn, ebt.wCompNo, ebt.wCageCodeIn, ebt.wCurrCode, ebt.wInAmt, ebt.wTotSetAmt, ebt.wExpirePeriod, ebt.wPeriodCodeIn, ebt.wOutAmt, ebt.wStatus, ebt.wItemGrp, ebt.wSettleTranNo, ebt.wExpGroup 
	   FROM dbo.eBFTran AS ebt with (nolock)
	   UNION ALL 
	   SELECT vbt.wAgentCodeIn, vbt.wCompNo, vbt.wCageCodeIn, vbt.wCurrCode, vbt.wInAmt, vbt.wTotSetAmt, vbt.wExpirePeriod, vbt.wPeriodCodeIn, vbt.wOutAmt, vbt.wStatus, vbt.wItemGrp, vbt.wSettleTranNo, vbt.wExpGroup 
	   FROM arch.vwBFTran AS vbt with (nolock) WHERE @sUseArchBFTran = 'Y'
	), cteAllExpTran AS (
		  SELECT eet.wAgentCodeIn, eet.wCompNo, eet.wCageCodeIn, eet.wCurCode, eet.wAmount, eet.wExpGroup, eet.wExpType, eet.wPeriodCodeIn FROM dbo.eExpTran AS eet with (nolock)
		  UNION ALL
		  SELECT vet.wAgentCodeIn, vet.wCompNo, vet.wCageCodeIn, vet.wCurCode, vet.wAmount, vet.wExpGroup, vet.wExpType, vet.wPeriodCodeIn FROM arch.vwExpTran AS vet with (nolock) WHERE @sUseArchExpTran = 'Y'
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	), cteTran as (
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode       
			,sum(e.wInAmt-e.wTotSetAmt) as wBal
			,e.wExpirePeriod
			,'DRINK' as wItemGrp
			,0 as wExp
			,0 as wExp_Card			
		FROM 
			cteAllBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn=e.wPeriodCodeIn		
		where 
			e.wAgentCodeIn =@pAgentCodeIn				
			and e.wOutAmt=0 and e.wStatus='O'
			and isnull(e.wExpirePeriod,'') <>''				
			and  e.wExpirePeriod>= @pYearMth 				
			and wItemGrp='DRINK'
			AND m.wYear + m.wMonth = @pYearMth
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod)) 				
		group by 
			e.wAgentCodeIn, e.wCompNo, e.wCageCodeIn, e.wCurrCode, e.wExpirePeriod 
		UNION All
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCageCodeIn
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
			and (e.wInAmt-e.wTotSetAmt)>0
			and wItemGrp ='BFEXP'			
			AND m.wYear + m.wMonth = @pYearMth
			AND (
				isnull(e.wSettleTranNo, '') = ''
				OR (
					isnull(e.wSettleTranNo, '') != ''
					AND (
							m.wYear < LEFT(@sMthEnd_ReadyPeriod, 6) --yyyy
							OR (
								m.wYear = LEFT(@sMthEnd_ReadyPeriod, 6) --yyyy
								AND m.wMonth <= RIGHT(@sMthEnd_ReadyPeriod, 2) --MM
								)
							)
					)
				)
		group by 
			e.wAgentCodeIn, 
			e.wCompNo, e.wCurrCode, e.wExpirePeriod , e.wCageCodeIn
		UNION all
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCageCodeIn
			,e.wCurCode as wCurrCode
			,e.wAmount as wBal
			,'' as wExpirePeriod
			,'EXPENSE' as wItemGrp
			,(case when e.wExpGroup !='UO' then e.wAmount else 0 end) as wExp
			,(case when e.wExpGroup='UO' and e.wExpType ='E' then e.wAmount else 0 end) as wExp_Card			
		FROM 
			cteAllExpTran e
		INNER JOIN 
			dbo.mSettlePeriod m  with (nolock) on m.wPeriodCodeIn =e.wPeriodCodeIn
		WHERE 
			m.wYear = @sYear
			AND m.wMonth = @sMonth
			and e.wAgentCodeIn =@pAgentCodeIn
		UNION ALL
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode
			,sum(r.wRollRatio * e.wFxRateChip) as wBal
			,'' as wExpirePeriod
			,'ROLLING' as wItemGrp
			, 0 as wExp
			, 0 as wExp_Card
		FROM 
			cteAllRollTranDtl e with (nolock)
		inner join 
			cteAllRollTranDtlRatio r with (nolock) on r.wReferRID=e.RowID
		WHERE
			e.wYear = @sYear
			AND e.wMonth = @sMonth
			and e.wAgentCodeIn =@pAgentCodeIn			
		group by
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode , e.wCageCodeIn
		

	)
	insert into #sRtnList (wAgentCodeIn, wCompNo, wCompCName, wCageCodeIn, wCageCName, wSortSeq,	wCurrCode, wRolling,
							wBFDrink, wBFDrink_Share, wBFDrink_NonShare,
							wBFExp, wBFExp_Share, wBFExp_NonShare,	wBFExpCard_Share, wBFExpCard_NonShare,
							wCurExp, wCurExp_Share,	wCurExp_NonShare, wCurExpCard_Share, wCurExpCard_NonShare, wLocationName)

	SELECT 		
		e.wAgentCodeIn, 
		c.wCompNo, 
		max(c.wCName) as wCompCName, 
		cg.wCageCodeIn,
		cg.wCName as wCageCName,
		max(c.wSortSeq) as wSortSeq, 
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
		ceiling(sum(case when e.wItemGrp='EXPENSE' then e.wBal else 0 end)) as wCurExp,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then e.wExp else 0 end)) as wCurExp_Share,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then e.wExp else 0 end)) as wCurExp_NonShare,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then e.wExp_Card else 0 end)) as wCurExpCard_Share,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then e.wExp_Card else 0 end)) as wCurExpCard_NonShare,
		isnull(max(l.wTitle),'') as wLocationName
	FROM
		cteTran e
	INNER JOIN
		dbo.mCompany c on c.wCompNo=e.wCompNo
	INNER JOIN
		dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
	LEFT JOIN
		dbo.mLookUp l on l.wCode=c.wLocation and l.wType='COUNTRY'
	GROUP BY
		e.wAgentCodeIn, c.wCompNo, cg.wCageCodeIn, cg.wCName, e.wCurrCode
	
	declare @sIsAllowSettleExp varchar(1)
	
	-- 條件 : 出糧時戶口當時狀態, 必須沒有轉碼或沒有積分
	set @sIsAllowSettleExp ='Y'
	
	if exists(Select 
					wCurrCode
					--, sum(wRolling), sum(wBFDrink)
			   from 
					#sRtnList
			   group by
					wCurrCode
			   having	
					(sum(wRolling)>0 or sum(wBFDrink)>0) )
	begin
		set @sIsAllowSettleExp ='N'
	end
	
	--select * from dbo.mLookUp where wCode='macau'
	--Return
	Select *,  
		cast(@sIsAllowSettleExp as varchar(5)) as wIsAllowSettleExp
	from 
		#sRtnList e
	order by 
		e.wAgentCodeIn, e.wSortSeq, e.wCurrCode

	
	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
END


GO
