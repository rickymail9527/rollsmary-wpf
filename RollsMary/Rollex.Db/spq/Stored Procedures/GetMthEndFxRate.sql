CREATE PROCEDURE [spq].[GetMthEndFxRate]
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

	DECLARE @sMthEnd_YearMth varchar(6) 
	SET @sMthEnd_YearMth = @pSettlePeriod

	if (select COUNT(*) from eMthEndFxRate where wYearMth = @pSettlePeriod and wLocationGrp = @pLocationGrp AND wType = @pType AND (wToCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')) > 0 and @pGenRec = 'N' begin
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
		from eMthEndFxRate 
		where 
			wYearMth = @pSettlePeriod
		AND 
			wType = @pType
		AND 
			(wToCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
		
	end
	ELSE IF @pType = 'ACCT_WL' BEGIN
		SELECT TOP 1 @sMthEnd_YearMth = mfr.wYearMth FROM eMthEndFxRate mfr WHERE mfr.wType = 'MTH_END_SETTLE' ORDER BY mfr.wYearMth DESC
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
		from eMthEndFxRate 
		where 
			wYearMth = @sMthEnd_YearMth
		AND 
			wType = 'MTH_END_SETTLE'
		AND 
			(wToCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
	END
	ELSE
	begin
		insert into @sTempCurrList
		select 
			rt.wCurrCode
		from eRollTran rt
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = rt.wPeriodCodeIn
		INNER JOIN mCompany mc 
			on rt.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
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
			eIouPenalty p
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = p.wPeriodCodeIn
		INNER JOIN mCompany mc 
			on p.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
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
			eBFTran b
		INNER JOIN mCompany mc 
			on b.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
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
		from eExpTran et
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = et.wPeriodCodeIn
		INNER JOIN mCompany mc 
			on et.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			on cg.wCageCodeIn = sp.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
			AND (@pAgentCodeIn = '' or et.wAgentCodeIn = @pAgentCodeIn) 
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		Group by et.wCurCode

		insert into @sCurrList (wCurrCode, wToCurrCode)
		select tcl.wCurrCode, tcl2.wCurrCode
		from @sTempCurrList tcl
		inner join @sTempCurrList tcl2
			on tcl.wCurrCode <> tcl2.wCurrCode
		order by tcl.wCurrCode


		-- Month
		;with cteMthRate as (
			select * from mCurrencyPeriod mc
			where
				wType = 'MONTH'
				and wYearMth = @pSettlePeriod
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
			select * from mCurrencyPeriod mc
			where
				wType = 'DATE'
				and wDate = convert(varchar(10), getdate(),120)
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


		--select * from #tempMthRate order by wCurrCode
		--select * from #tempDailyRate order by wCurrCode

		select 
			CAST(0 as bigint) as RowID,
			'' AS wType,			
			CAST(@pSettlePeriod as varchar(6)) as wYearMth,
			@pLocationGrp as wLocationGrp,
			cl.wCurrCode,
			cl.wToCurrCode,
			isnull(mr.wFxRate, 1) as wFxRate,
			isnull(mr.wFxRateDivide, 1) as wFxRateDivide,
			isnull(dr.wFxRate, 1) as wFxRateDaily,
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