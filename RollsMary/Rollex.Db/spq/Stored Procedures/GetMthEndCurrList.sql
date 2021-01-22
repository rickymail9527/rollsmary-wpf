CREATE PROCEDURE [spq].[GetMthEndCurrList]
(
	/*
		版面: 查數易 --> 積分概況, [spa].[SetMthEndInfo]
		exec [spq].[GetMthEndCurrList] '201608'
	*/
	@pSettlePeriod VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #sTempCurrList_MEC
	(	
		wCurrCode VARCHAR(3)
	);

	CREATE TABLE  #sCurrList_MEC
	(	
		wCurrCode	VARCHAR(3),
		wToCurrCode VARCHAR(3)
	);

	-- For Wcf
	/*
	DECLARE @sSettleCurrList table
	(	
		wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
	);
	*/

	if (select COUNT(*) from eMthEndFxRate where wYearMth = @pSettlePeriod AND wType = 'MTH_END_SETTLE') > 0 
	BEGIN
		SELECT 
			wYearMth,
			'' AS wType, 
			wCurrCode, 
			wToCurrCode, 
			wFxRate, 
			wFxRateDivide, 
			wFxRateDaily, 
			wFxRateDivideDaily
		from eMthEndFxRate 
		where 
			wYearMth = @pSettlePeriod
		AND 
			wType = 'MTH_END_SETTLE'		
	end
	else
	begin
		insert into #sTempCurrList_MEC
		select 
			rt.wCurrCode
		from eRollTran rt
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = rt.wPeriodCodeIn
		--INNER JOIN mCompany mc 
		--	on rt.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	on cg.wCageCodeIn = rt.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
			AND	ISNULL(rt.wTableType,'') = ''
		Group by rt.wCurrCode

		union

		SELECT 
			p.wCurrCode
		From 
			eIouPenalty p
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = p.wPeriodCodeIn
		--INNER JOIN mCompany mc 
		--	on p.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	on cg.wCageCodeIn = sp.wCageCodeIn
		WHERE
			sp.wYear + sp.wMonth = @pSettlePeriod
			And p.wStatus ='O'
		Group by p.wCurrCode

		union

		SELECT 
			b.wCurrCode
		FROM 
			eBFTran b
		--INNER JOIN mCompany mc 
		--	on b.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	on cg.wCageCodeIn = b.wCageCodeIn
		Where 		
			b.wItemGrp = 'DRINK' 
			AND b.wActionType = '' 
			AND b.wStatus = 'O' 
			AND b.wExpirePeriod >= @pSettlePeriod
		Group by b.wCurrCode

		union

		select 
			et.wCurCode
		from eExpTran et
		INNER JOIN mSettlePeriod sp
			on sp.wPeriodCodeIn = et.wPeriodCodeIn
		--INNER JOIN mCompany mc 
		--	on et.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	on cg.wCageCodeIn = sp.wCageCodeIn
		where 
			sp.wYear + sp.wMonth = @pSettlePeriod
		Group by et.wCurCode

		insert into #sCurrList_MEC (wCurrCode, wToCurrCode)
		select tcl.wCurrCode, tcl2.wCurrCode
		from #sTempCurrList_MEC tcl
		inner join #sTempCurrList_MEC tcl2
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
		from #sCurrList_MEC cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode


		-- Day
		;with cteMthRate as (
			SELECT 
				mcp.wCurrCode, 
				mcp.wFxRate, 
				mcp.wFxRateDivide, 
				mcp.wToCurrCode,
				mcp.wType
			FROM dbo.mCurrencyPeriod mcp
			WHERE 
				mcp.wDate = DATEADD(DAY,-1, DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '1'))
				AND mcp.wCurrCode NOT IN ('AUD', 'KRW')
				AND mcp.wToCurrCode NOT IN ('AUD', 'KRW')
				AND mcp.wCurrCode != mcp.wToCurrCode
			UNION
			SELECT 
				mcp.wCurrCode, 
				SUM(mcp.wFxRate) / COUNT(mcp.wDate) AS wFxRate, 
				SUM(mcp.wFxRateDivide) / COUNT(mcp.wDate) AS wFxRateDivide, 
				mcp.wToCurrCode,
				mcp.wType
			FROM dbo.mCurrencyPeriod mcp
			WHERE 
				mcp.wDate BETWEEN DATEADD(MONTH,-1, DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '26'))
				AND DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '25')
				AND (mcp.wCurrCode IN ('AUD', 'KRW')
				OR mcp.wToCurrCode IN ('AUD', 'KRW'))
				AND mcp.wCurrCode != mcp.wToCurrCode
			GROUP BY 
				mcp.wCurrCode, 
				mcp.wToCurrCode,
				mcp.wType
		)
		select 
			cl.wCurrCode,
			cl.wToCurrCode, 
			mc.wFxRate,
			mc.wFxRateDivide,
			mc.wType
		into #tempDailyRate
		from #sCurrList_MEC cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode


		select 		
			CAST(@pSettlePeriod as varchar(6)) as wYearMth,
			'' AS wType,
			cl.wCurrCode,
			cl.wToCurrCode,
			isnull(mr.wFxRate, 1) as wFxRate,
			isnull(mr.wFxRateDivide, 1) as wFxRateDivide,
			isnull(dr.wFxRate, 1) as wFxRateDaily,
			isnull(dr.wFxRateDivide, 1) as wFxRateDivideDaily
		from #sCurrList_MEC cl
		inner join #tempMthRate mr
			on cl.wCurrCode = mr.wCurrCode
			and cl.wToCurrCode = mr.wToCurrCode
		inner join #tempDailyRate dr
			on cl.wCurrCode = dr.wCurrCode
			and cl.wToCurrCode = dr.wToCurrCode
		order by cl.wCurrCode
	END

	IF OBJECT_ID('tempdb..#sTempCurrList_MEC') IS NOT NULL
		DROP TABLE #sTempCurrList_MEC

	IF OBJECT_ID('tempdb..#sCurrList_MEC') IS NOT NULL
		DROP TABLE #sCurrList_MEC

	IF OBJECT_ID('tempdb..#tempMthRate') IS NOT NULL
		DROP TABLE #tempMthRate

	IF OBJECT_ID('tempdb..#tempDailyRate') IS NOT NULL
		DROP TABLE #tempDailyRate

END