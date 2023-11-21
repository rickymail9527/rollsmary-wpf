SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetMthEndFxRate]
(
	@pLocationGrp varchar(15),
	@pSettlePeriod VARCHAR(6),
	@pAgentCodeIn varchar(14) = '',
	@pGenRec char(1) = 'Y',
	@pType varchar(20),
	@pCurrCode varchar(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sTempCurrList table
	(	
		wCurrCode VARCHAR(3)
	);

	DECLARE @sCurrList table
	(	
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3)
	);

	DECLARE @sSettleCurrList table
	(	
		RowID bigint, 
		wYearMth VARCHAR(6), 
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3), 
		wToCurrCode VARCHAR(3), 
		wFxRate NUMERIC(12,6) default 0, 
		wFxRateDivide NUMERIC(12,6) default 0, 
		wFxRateDaily NUMERIC(12,6) default 0, 
		wFxRateDivideDaily NUMERIC(12,6) default 0, 
		wUpdBy bigint, 
		wUpdDt datetime2
	);
	--select * from eMthEndFxRate return

	DECLARE @sMthEnd_YearMth varchar(6), @sMthEndFxRateCnt INT;
	SET @sMthEnd_YearMth = @pSettlePeriod;

     WITH cteAllMthEndFxRate AS (
        SELECT wYearMth, wLocationGrp, wType, wToCurrCode FROM dbo.eMthEndFxRate AS emefr
        UNION ALL
        SELECT wYearMth, wLocationGrp, wType, wToCurrCode FROM arch.vwMthEndFxRate AS vmefr
     )
     SELECT @sMthEndFxRateCnt = COUNT(*)
     FROM cteAllMthEndFxRate
     WHERE wYearMth = @pSettlePeriod
     	AND wLocationGrp = @pLocationGrp
     	AND (wType = @pType AND @pType != 'INSTANT_SETTLE')
     	AND (   wToCurrCode = @pCurrCode
     		   OR ISNULL(@pCurrCode, '') = ''
     	    );

	SELECT @sMthEndFxRateCnt

	if (@sMthEndFxRateCnt) > 0 and @pGenRec = 'N' BEGIN
		WITH cteAllMthEndFxRate AS (
			 SELECT RowID,
				   wType, 
				   wYearMth,
				   wLocationGrp, 
				   wCurrCode, 
				   wToCurrCode, 
				   wFxRate, 
				   wFxRateDivide, 
				   wFxRateDaily, 
				   wFxRateDivideDaily, 
				   wUpdBy, 
				   wUpdDt 
				   FROM dbo.eMthEndFxRate AS emefr
			 UNION ALL
			 SELECT RowID,
				   wType, 
				   wYearMth,
				   wLocationGrp, 
				   wCurrCode, 
				   wToCurrCode, 
				   wFxRate, 
				   wFxRateDivide, 
				   wFxRateDaily, 
				   wFxRateDivideDaily, 
				   wUpdBy, 
				   wUpdDt 
				   FROM arch.vwMthEndFxRate AS vmefr
		)
		select 
			RowID,
			wType, 
			wYearMth,
			wLocationGrp, 
			wCurrCode, 
			wToCurrCode, 
			wFxRate, 
			wFxRateDivide, 
			wFxRateDaily, 
			wFxRateDivideDaily, 
			wUpdBy, 
			wUpdDt
		from cteAllMthEndFxRate AS mefr
		where 
			wYearMth = @pSettlePeriod
		AND 
			wType = @pType
		AND 
			(wToCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
		
	end
	ELSE IF @pType = 'ACCT_WL' BEGIN
		WITH cteAllMthEndFxRate AS (
			 SELECT wYearMth, wType FROM dbo.eMthEndFxRate AS emefr
			 UNION ALL
			 SELECT wYearMth, wType FROM arch.vwMthEndFxRate AS vmefr
		)
		SELECT TOP 1 @sMthEnd_YearMth = mfr.wYearMth FROM cteAllMthEndFxRate mfr WHERE mfr.wType = 'MTH_END_SETTLE' ORDER BY mfr.wYearMth DESC;

		WITH cteAllMthEndFxRate AS (
			 SELECT 
				wLocationGrp, 
				wCurrCode, 
				wToCurrCode, 
				wFxRate, 
				wFxRateDivide, 
				wFxRateDaily, 
				wFxRateDivideDaily, 
				wUpdBy, 
				wUpdDt,
				wYearMth,
				wType
			 FROM dbo.eMthEndFxRate AS emefr
			 UNION ALL
			 SELECT  
				wLocationGrp, 
				wCurrCode, 
				wToCurrCode, 
				wFxRate, 
				wFxRateDivide, 
				wFxRateDaily, 
				wFxRateDivideDaily, 
				wUpdBy, 
				wUpdDt,
				wYearMth,
				wType
			 FROM arch.vwMthEndFxRate AS vmefr
		)
		select 
			CAST(0 AS bigint) AS RowID,
			CAST('ACCT_WL' AS varchar(20)) AS wType, 
			@pSettlePeriod as wYearMth,
			wLocationGrp, 
			wCurrCode, 
			wToCurrCode, 
			wFxRate, 
			wFxRateDivide, 
			wFxRateDaily, 
			wFxRateDivideDaily, 
			wUpdBy, 
			wUpdDt
		from cteAllMthEndFxRate AS mefr
		where 
			wYearMth = @sMthEnd_YearMth
		AND 
			wType = 'MTH_END_SETTLE'
		AND 
			(wToCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
	END
	ELSE
	BEGIN
		SELECT '#2'
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheRollTran VARCHAR(1);

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wCurrCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wTableType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCurrCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wTableType from dbo.eRollTran WITH (nolock)
		),
		cteAllIOUPenalty AS 
		(
			 SELECT eip.wCurrCode, eip.wPeriodCodeIn, eip.wCompNo, eip.wAgentCodeIn, eip.wStatus FROM dbo.eIOUPenalty AS eip
			 UNION ALL
			 SELECT vip.wCurrCode, vip.wPeriodCodeIn, vip.wCompNo, vip.wAgentCodeIn, vip.wStatus FROM arch.vwIOUPenalty AS vip
		),
		cteAllExpTran AS 
		(
			 SELECT eet.wCurCode, eet.wPeriodCodeIn, eet.wCompNo, eet.wAgentCodeIn FROM dbo.eExpTran AS eet
			 UNION ALL
			 SELECT vet.wCurCode, vet.wPeriodCodeIn, vet.wCompNo, vet.wAgentCodeIn FROM arch.vwExpTran AS vet
		)
		select 
			rt.wCurrCode
		from cteAllRollTran rt
		INNER JOIN dbo.mSettlePeriod sp
			on sp.wPeriodCodeIn = rt.wPeriodCodeIn
		INNER JOIN dbo.mCompany mc 
			on rt.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on cg.wCageCodeIn = rt.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
			AND (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn) 
			AND	ISNULL(rt.wTableType,'') = ''
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by rt.wCurrCode

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pSettlePeriod, '01'))

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pSettlePeriod, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wCurrCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wTableType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCurrCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wTableType from dbo.eRollTran WITH (nolock)
		),
		cteAllIOUPenalty AS 
		(
			 SELECT eip.wCurrCode, eip.wPeriodCodeIn, eip.wCompNo, eip.wAgentCodeIn, eip.wStatus FROM dbo.eIOUPenalty AS eip
			 UNION ALL
			 SELECT vip.wCurrCode, vip.wPeriodCodeIn, vip.wCompNo, vip.wAgentCodeIn, vip.wStatus FROM arch.vwIOUPenalty AS vip
		),
		cteAllExpTran AS 
		(
			 SELECT eet.wCurCode, eet.wPeriodCodeIn, eet.wCompNo, eet.wAgentCodeIn FROM dbo.eExpTran AS eet
			 UNION ALL
			 SELECT vet.wCurCode, vet.wPeriodCodeIn, vet.wCompNo, vet.wAgentCodeIn FROM arch.vwExpTran AS vet
		)
		insert into @sTempCurrList
		select 
			rt.wCurrCode
		from cteAllRollTran rt
		INNER JOIN dbo.mSettlePeriod sp
			on sp.wPeriodCodeIn = rt.wPeriodCodeIn
		INNER JOIN dbo.mCompany mc 
			on rt.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on cg.wCageCodeIn = rt.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
			AND (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn) 
			AND	ISNULL(rt.wTableType,'') = ''
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by rt.wCurrCode

		union

		SELECT 
			p.wCurrCode
		From 
			cteAllIOUPenalty p
		INNER JOIN dbo.mSettlePeriod sp
			on sp.wPeriodCodeIn = p.wPeriodCodeIn
		INNER JOIN dbo.mCompany mc 
			on p.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on cg.wCageCodeIn = sp.wCageCodeIn
		WHERE
			sp.wYear + sp.wMonth = @pSettlePeriod
			And	(@pAgentCodeIn = '' or p.wAgentCodeIn = @pAgentCodeIn)
			And p.wStatus ='O'	
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by p.wCurrCode

		union

		SELECT 
			b.wCurrCode
		FROM 
			dbo.eBFTran b
		INNER JOIN dbo.mCompany mc 
			on b.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on b.wCageCodeIn = cg.wCageCodeIn
		Where 		
			(@pAgentCodeIn = '' or b.wAgentCodeIn = @pAgentCodeIn)
			AND b.wItemGrp = 'DRINK' 
			AND b.wActionType = '' 
			AND b.wStatus = 'O' 
			AND b.wExpirePeriod >= @pSettlePeriod
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by b.wCurrCode

		union

		select 
			et.wCurCode
		from cteAllExpTran et
		INNER JOIN dbo.mSettlePeriod sp
			on sp.wPeriodCodeIn = et.wPeriodCodeIn
		INNER JOIN dbo.mCompany mc 
			on et.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on cg.wCageCodeIn = sp.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
			AND (@pAgentCodeIn = '' or et.wAgentCodeIn = @pAgentCodeIn) 
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by et.wCurCode

		UNION

		select 
			et.wCurrCode
		from dbo.eBFTran et
		INNER JOIN dbo.mSettlePeriod sp
			on sp.wPeriodCodeIn = et.wPeriodCodeIn_Process
		INNER JOIN dbo.mCompany mc 
			on et.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			on cg.wCageCodeIn = sp.wCageCodeIn
		where 
			sp.wYear + sp.wMonth <= @pSettlePeriod
			AND (@pAgentCodeIn = '' or et.wAgentCodeIn = @pAgentCodeIn) 
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			AND et.wStatus = 'O'
		Group by et.wCurrCode
		
		SELECT '#3'

		SELECT * FROM @sTempCurrList stcl

		select tcl.wCurrCode, tcl2.wCurrCode
		from @sTempCurrList tcl
		inner join @sTempCurrList tcl2
			on tcl.wCurrCode <> tcl2.wCurrCode
		order by tcl.wCurrCode

		insert into @sCurrList (wCurrCode, wToCurrCode)
		select tcl.wCurrCode, tcl2.wCurrCode
		from @sTempCurrList tcl
		inner join @sTempCurrList tcl2
			on tcl.wCurrCode <> tcl2.wCurrCode
		order by tcl.wCurrCode


		-- Month
		;with cteMthRate as (
			select * from dbo.mCurrencyPeriod mc
			where
				mc.wType = 'MONTH'
				and mc.wYearMth = @pSettlePeriod
		)
		select 
			cl.wCurrCode,
			cl.wToCurrCode, 
			mc.wFxRate,
			mc.wFxRateDivide,
			mc.wType
		into #tempMthRate
		from @sCurrList cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode




		-- Day
		;with cteMthRate as (
			select * from dbo.mCurrencyPeriod mc
			where
				mc.wType = 'DATE'
				and mc.wDate = convert(varchar(10), getdate(),120)
		)
		select 
			cl.wCurrCode,
			cl.wToCurrCode, 
			mc.wFxRate,
			mc.wFxRateDivide,
			mc.wType
		into #tempDailyRate
		from @sCurrList cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode

		SELECT * FROM @sCurrList
		select * from #tempMthRate order by wCurrCode
		select * from #tempDailyRate order by wCurrCode

		select 
			CAST(0 as bigint) as RowID,
			'' AS wType,			
			CAST(@pSettlePeriod as varchar(6)) as wYearMth,
			@pLocationGrp as wLocationGrp,
			cl.wCurrCode,
			cl.wToCurrCode,
			CASE WHEN @pType = 'INSTANT_SETTLE' THEN 1 ELSE ISNULL(mr.wFxRate, 1) END as wFxRate,
			isnull(mr.wFxRateDivide, 1) as wFxRateDivide,
			CASE WHEN @pType = 'INSTANT_SETTLE' THEN 1 ELSE ISNULL(dr.wFxRate, 1) END as wFxRateDaily,
			isnull(dr.wFxRateDivide, 1) as wFxRateDivideDaily,
			CAST(0 as bigint) as wUpdBy,
			GETDATE() as wUpdDt
		from @sCurrList cl
		inner join #tempMthRate mr
			on cl.wCurrCode = mr.wCurrCode
			and cl.wToCurrCode = mr.wToCurrCode
		inner join #tempDailyRate dr
			on cl.wCurrCode = dr.wCurrCode
			and cl.wToCurrCode = dr.wToCurrCode
		WHERE 
			(cl.wToCurrCode = @pCurrCode OR @pCurrCode = '')
		order by cl.wCurrCode
	end


	IF OBJECT_ID('tempdb..#tempMthRate') IS NOT NULL
		DROP TABLE #tempMthRate

	IF OBJECT_ID('tempdb..#tempDailyRate') IS NOT NULL
		DROP TABLE #tempDailyRate

END

GO
