SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetMthEndCurrList]
(
	/*
		版面: 查數易 --> 積分概況, [spa].[SetMthEndInfo]
		exec [spq].[GetMthEndCurrList] '201804'
		exec [test].[GetMthEndCurrList] '202306'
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
	SELECT * FROM @sSettleCurrList; RETURN;
	*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pSettlePeriod, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheMthEndFxRate VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheBFTran VARCHAR(1),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eMthEndFxRate';
	SET @sDateTime = CONCAT(@pSettlePeriod, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheMthEndFxRate OUTPUT;	

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	SET @sTable = 'eBFTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBFTran OUTPUT;
						
	SET @sTable = 'eExpTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;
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

	DECLARE @sRefCurrList table
	(	
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3)
	);

	INSERT INTO @sRefCurrList ( wCurrCode, wToCurrCode )
	VALUES	
	( 'CNY','HKD' ),
	( 'CNY','PHP' ),
	( 'HKD','PHP' ),
	( 'PHP','TWD' ),
	( 'PHP','USD' ),
	( 'USD','HKD' ),
	( 'USD','CNY' ),
	( 'TWD','HKD' ),
	( 'TWD','CNY' ),

	( 'CNY','AUD' ),
	( 'HKD','AUD' ),
	( 'PHP','AUD' ),
	( 'USD','AUD' ),
	( 'TWD','AUD' ),

	( 'CNY','KRW' ),
	( 'HKD','KRW' ),
	( 'PHP','KRW' ),
	( 'USD','KRW' ),
	( 'TWD','KRW' )

    ;WITH cteAllMthEndFxRate AS (
	   SELECT emefr.wYearMth,
			emefr.wCurrCode, 
			emefr.wToCurrCode, 
			emefr.wFxRate, 
			emefr.wFxRateDivide, 
			emefr.wFxRateDaily, 
			emefr.wFxRateDivideDaily,
			emefr.wType
			FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT vmefr.wYearMth,
			vmefr.wCurrCode, 
			vmefr.wToCurrCode, 
			vmefr.wFxRate, 
			vmefr.wFxRateDivide, 
			vmefr.wFxRateDaily, 
			vmefr.wFxRateDivideDaily,
			vmefr.wType
			FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArcheMthEndFxRate = 'Y'
    )
    SELECT * INTO #sAllMthEndFxRate FROM cteAllMthEndFxRate WHERE cteAllMthEndFxRate.wYearMth = @pSettlePeriod AND cteAllMthEndFxRate.wType = 'MTH_END_SETTLE';

	if (select COUNT(*) from #sAllMthEndFxRate where wYearMth = @pSettlePeriod AND wType = 'MTH_END_SETTLE') > 0 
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
		from #sAllMthEndFxRate 
		where 
			wYearMth = @pSettlePeriod
		AND 
			wType = 'MTH_END_SETTLE'		
	end
	else
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wCurrCode, wPeriodCodeIn, wTableType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wCurrCode, wPeriodCodeIn, wTableType  from dbo.eRollTran WITH (nolock)
		),
		cteAllIOUPenalty AS 
		(
			 SELECT eip.wCurrCode, eip.wPeriodCodeIn, eip.wStatus FROM dbo.eIOUPenalty AS eip
			--  UNION ALL
			--  SELECT vip.wCurrCode, vip.wPeriodCodeIn, vip.wStatus FROM arch.vwIOUPenalty AS vip
		),
		cteAllBFTran AS
		(
			 SELECT ebt.wCurrCode, ebt.wItemGrp, ebt.wActionType, ebt.wStatus, ebt.wExpirePeriod FROM dbo.eBFTran AS ebt
			 UNION ALL
			 SELECT vbt.wCurrCode, vbt.wItemGrp, vbt.wActionType, vbt.wStatus, vbt.wExpirePeriod FROM arch.vwBFTran AS vbt WHERE @sUseArcheBFTran = 'Y'
		),
		cteAllExpTran AS 
		(
		  SELECT eet.wCurCode, eet.wPeriodCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wCurCode, vet.wPeriodCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
		)
		insert into #sTempCurrList_MEC
		select 
			rt.wCurrCode
		from cteAllRollTran rt
		INNER JOIN dbo.mSettlePeriod sp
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
			cteAllIOUPenalty p
		INNER JOIN dbo.mSettlePeriod sp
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
			cteAllBFTran b
		--INNER JOIN mCompany mc 
		--	on b.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	on cg.wCageCodeIn = b.wCageCodeIn
		Where 		
			(
			(b.wItemGrp = 'DRINK' AND b.wExpirePeriod >= @pSettlePeriod)
			OR
			b.wItemGrp = 'BFEXP')
			AND b.wActionType = '' 
			AND b.wStatus = 'O' 
			
		Group by b.wCurrCode

		union

		select 
			et.wCurCode
		from cteAllExpTran et
		INNER JOIN dbo.mSettlePeriod sp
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

		SELECT * FROM #sTempCurrList_MEC;
		SELECT * FROM #sCurrList_MEC;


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

		INSERT INTO @sSettleCurrList
		        ( wYearMth ,
		          wType ,
		          wCurrCode ,
		          wToCurrCode ,
		          wFxRate ,
		          wFxRateDivide ,
		          wFxRateDaily ,
		          wFxRateDivideDaily
		        )
		select 		
			CAST(@pSettlePeriod as varchar(6)) as wYearMth,
			'' AS wType,
			cl.wCurrCode,
			cl.wToCurrCode,
			CAST(1 AS NUMERIC(12,6)) as wFxRate,  --ISNULL(mr.wFxRate, 1) as wFxRate, --Comment by Mark, TryRun MthEnd Issuse
			isnull(mr.wFxRateDivide, 1) as wFxRateDivide,
			CAST(1 AS NUMERIC(12,6)) as wFxRateDaily, --ISNULL(dr.wFxRate, 1) as wFxRateDaily, --Comment by Mark, TryRun MthEnd Issuse
			isnull(dr.wFxRateDivide, 1) as wFxRateDivideDaily
		from #sCurrList_MEC cl
		inner join #tempMthRate mr
			on cl.wCurrCode = mr.wCurrCode
			and cl.wToCurrCode = mr.wToCurrCode
		inner join #tempDailyRate dr
			on cl.wCurrCode = dr.wCurrCode
			and cl.wToCurrCode = dr.wToCurrCode

		;WITH cteRefCurrCode AS (
			SELECT sscl.wToCurrCode AS wCurrCode,
                   sscl.wCurrCode AS wToCurrCode,
                   (1 / sscl.wFxRateDivideDaily ) AS wFxRateDivideDaily
			FROM @sSettleCurrList sscl
			INNER JOIN @sRefCurrList srcl
				ON srcl.wCurrCode = sscl.wCurrCode
				AND srcl.wToCurrCode = sscl.wToCurrCode
		)
		UPDATE sscl
		SET sscl.wFxRateDivideDaily = crcc.wFxRateDivideDaily
		--SELECT * 
		FROM @sSettleCurrList sscl
		INNER JOIN cteRefCurrCode crcc
			ON crcc.wCurrCode = sscl.wCurrCode
			AND crcc.wToCurrCode = sscl.wToCurrCode

		SELECT wYearMth ,
               wType ,
               wCurrCode ,
               wToCurrCode ,
               wFxRate ,
               wFxRateDivide ,
               wFxRate AS wFxRateDaily , -- for testing
               wFxRateDivide AS wFxRateDivideDaily  -- for testing
		FROM @sSettleCurrList cl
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

	IF OBJECT_ID('tempdb..#sAllMthEndFxRate') IS NOT NULL
		DROP TABLE #sAllMthEndFxRate
END

GO
