SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlementCurrListCross]
(
	/*
		EXEC dbo.spqGetSettlementCurrList 'mac01','201502'
		EXEC dbo.spqGetSettlementCurrList 'aust01','201502'
		EXEC dbo.spqGetSettlementCurrList 'kor01','201502'
		EXEC spq.GetSettlementCurrListCross '201510'
		----
		EXEC test.spqGetSettlementCurrList 'mac01','201405','1000024347'
	*/
	
	@pSettlePeriod		VARCHAR(6)
	
)
AS
BEGIN
	SET NOCOUNT ON
Create table #sSettleCurrList 
    (	
		wCurr			VARCHAR(3),
		wCName			NVARCHAR(20),
		wEName			NVARCHAR(20),
		wFxRate			NUMERIC(12,6) default 0,
		wFxRateDivide	NUMERIC(12,6) default 0,
		wToCurr			VARCHAR(3)
    );

	Create table #sRtnLst 
    (	
		wTableType			VARCHAR(5),
		wCurr				VARCHAR(3),
		wFxRate				NUMERIC(12,6) default 0,
		wFxRateDivide		NUMERIC(12,6) default 0,
		wFxRateDaily		NUMERIC(12,6) default 0,
		wFxRateDivideDaily	NUMERIC(12,6) default 0,
		wToCurr				VARCHAR(3)
    );

	Create table #sSettleTempCurrList
    (	
		wCurrCode			VARCHAR(3),
    );

	--DECLARE @sRtnLst TABLE
 --   (	
	--	wTableType			NVARCHAR(5),
	--	wCurr				NVARCHAR(10),
	--	wFxRate				NUMERIC(18,4) default 0,
	--	wFxRateDivide		NUMERIC(18,4) default 0,
	--	wFxRateDaily		NUMERIC(18,4) default 0,
	--	wFxRateDivideDaily	NUMERIC(18,4) default 0,
	--	wToCurr				NVARCHAR(10)
 --   );
	--SELECT * FROM @sRtnLst

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pSettlePeriod, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pSettlePeriod, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wPeriodCodeIn, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wPeriodCodeIn, wCurrCode from dbo.eRollTran WITH (nolock)
	)
	INSERT INTO #sSettleTempCurrList
	SELECT wCurrCode FROM cteAllRollTran WHERE wPeriodCodeIn LIKE '%' + @pSettlePeriod +'%' GROUP BY wCurrCode

	
	SELECT ROW_NUMBER() OVER(ORDER BY wCurrCode) AS wRid,wCurrCode
	INTO #sLoopDtl
	From #sSettleTempCurrList e
				
	DECLARE @sLoopStart AS INT,@sLoopCount AS INT, @sLocalCurrCode AS VARCHAR(3)
	DECLARE @sLoopDtlStart AS INT,@sLoopDtlCount AS INT, @sLocalDtlCurrCode AS VARCHAR(3)
	SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM #sSettleTempCurrList
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN
			
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sSettleTempCurrList
			SELECT @sLocalCurrCode = wCurrCode FROM #sLoopDtl WHERE wRid = 	@sLoopStart			
			
			WHILE @sLoopDtlStart <= @sLoopDtlCount 
			BEGIN
				SELECT @sLocalDtlCurrCode = wCurrCode FROM #sLoopDtl WHERE wRid = 	@sLoopDtlStart			
				INSERT INTO #sSettleCurrList(wCurr,wToCurr) 	
				Select @sLocalCurrCode,@sLocalDtlCurrCode
			
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
			
			SET  @sLoopStart =  @sLoopStart + 1;
		END;


	;WITH cte
			 AS (SELECT ROW_NUMBER() OVER (PARTITION BY wCurr,wToCurr
				ORDER BY ( SELECT 0)) RN
				FROM   #sSettleCurrList)
			DELETE FROM cte
			WHERE  RN > 1
	DELETE #sSettleCurrList WHERE wCurr = wToCurr	
--SELECT * from #sSettleCurrList
	-------------------------------------

	DECLARE @sFrmFxRate AS NUMERIC(12,6),@sToFxRate AS NUMERIC(12,6)
	SELECT ROW_NUMBER() OVER(ORDER BY wCurr) AS wRid,wCurr,wToCurr
	INTO #sLoopCurrDtl
	From #sSettleCurrList e

	SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM #sSettleCurrList
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN
			
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sSettleCurrList
			SELECT @sLocalCurrCode = wCurr,@sLocalDtlCurrCode = wToCurr FROM #sLoopCurrDtl WHERE wRid = @sLoopStart			
			
			SELECT @sFrmFxRate = wFxRateDivide FROM  dbo.fnGetCurrList(@sLocalCurrCode, 'HKD', @pSettlePeriod, '', '')
			SELECT @sToFxRate = wFxRateDivide FROM  dbo.fnGetCurrList(@sLocalDtlCurrCode, 'HKD', @pSettlePeriod, '', '')
			UPDATE #sSettleCurrList SET wFxRate = 1,wFxRateDivide = @sFrmFxRate * @sToFxRate WHERE wCurr = @sLocalCurrCode AND wToCurr = @sLocalDtlCurrCode
			SET  @sLoopStart =  @sLoopStart + 1;
		END;



--select * from #sSettleCurrList
	-------------------------------------
	INSERT INTO #sRtnLst (
		wTableType,
		wCurr,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily,
		wToCurr
	) 
	--SELECT 
	--	'',
	--	wCurr,
	--	1,
	--	wFxRateDivide,
	--	1,
	--	wFxRateDivide,
	--	wToCurr
	SELECT 
		'',
		wCurr,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN wFxRate ELSE  1 END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN 1 ELSE  wFxRateDivide END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN wFxRate ELSE  1 END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN 1 ELSE  wFxRateDivide END,
		wToCurr
	FROM	
		#sSettleCurrList
	--SELECT 
	--	'',
	--	wCurr,
	--	1,
	--	0.812356,
	--	1,
	--	0.812356,
	--	wToCurr
	--FROM	
	--	#sSettleCurrList
	-------------------------------------
	--Not Use 港幣枱
	--//
	--DELETE FROM #sSettleCurrList		

	--SELECT 
	--	er.wCurrCode 
	--INTO #HKDTalble
	--FROM 
	--	eRollTran er
	--INNER JOIN 
	--	mCompany mc on er.wCompNo = mc.wCompNo
	--WHERE 
	--	(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
	--And
	--	er.wPeriodCodeIn LIKE '%' + @pSettlePeriod + '%'
	--And
	--	er.wCurrCode != @sLocalCurrCode
	--And
	--	(@pAgentCodeIn = '' or er.wAgentCodeIn = @pAgentCodeIn)
	--And
	--	ISNULL(er.wTableType,'') = 'HKD'
	--GROUP BY er.wCurrCode 

	--SELECT @sCount =  COUNT(*) FROM #HKDTalble WHERE wCurrCode = 'HKD'
	---- If HKD Talbe 有 HKD 就 拿番該貨幣 對 HKD的 FxRate
	--IF (@sCount > 0 ) BEGIN
	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList  'HKD',@sLocalCurrCode, @pSettlePeriod, ''
	--END
	
	--IF (@pLocationGrp  != 'mac01') BEGIN
	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList @sLocalCurrCode,'HKD',  @pSettlePeriod, ''
	--END 

	--SELECT @sCount =  COUNT(*) FROM #HKDTalble WHERE wCurrCode = 'RMB'
	---- If HKD Talbe 有 RMB 就 拿番該貨幣 對 RMB 的 FxRate 及 RMB 對HKD FxRate
	--IF (@sCount > 0 ) BEGIN
	--	IF (@sLocalCurrCode != 'HKD') BEGIN
	--		INSERT INTO #sSettleCurrList
	--		exec spqGetCurrList 'RMB', @sLocalCurrCode, @pSettlePeriod, ''
	--	END 

	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList 'RMB', 'HKD', @pSettlePeriod, ''
	--END
	
	--INSERT INTO #sRtnLst (
	--	wTableType,
	--	wCurr,
	--	wFxRate,
	--	wFxRateDivide,
	--	wToCurr
	--) 
	--SELECT 
	--	'HKD',
	--	wCurr,
	--	1,
	--	wFxRateDivide,
	--	wToCurr
	--FROM	
	--	#sSettleCurrList
	--//
	SELECT * FROM #sRtnLst


	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END
GO
