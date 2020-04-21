SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTypeLabelElite](
	/*
	 版面:新查數易- [尊華會]獲取Agent類別Label
	 2019-08-20  fix 判斷轉碼要包含所有下線
	 2019-10-24  會員級別有增加，更新條件
	 2019-10-24  fix 取六個月不對的bug
	 2019-11-25  修改可以參數傳個多Agent
	 2019-11-28 OP#34846,OP#32175, 取最後等級記錄用新表SUNERP.dbo.AgentAccType
	 2019-12-09_12:22:58 Return Json
	 2019-12-09_14:45:47 Turn SP

	 EXEC [spq].[GetAgentTypeLabelElite]  '1000010180'
	 EXEC [spq].[GetAgentTypeLabelElite]  '[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000010181"}]'
	*/
	@pAgentCodeInLst VARCHAR(MAX),    --單個Agent 或者 多個Agent Json
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--所有查詢 With NoLock
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sNowDate  DATE,
			@sYearMthBeforeSixM VARCHAR(6),
			@sYearMthBeforeOneYear VARCHAR(6),
			@sYearMth VARCHAR(6);

    SET @sNowDate = dbo.fnUTC8Now()
    SET @sYearMthBeforeSixM = CONVERT(VARCHAR(6),DATEADD(MONTH,-6,@sNowDate),112)
    SET @sYearMthBeforeOneYear = CONVERT(VARCHAR(6),DATEADD(MONTH,-12,@sNowDate),112)
	SET @sYearMth =  CONVERT(VARCHAR(6),@sNowDate,112)
	SELECT @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=95 AND @sNowDate BETWEEN wStartDate AND wEndDate

	SET @sDateTime = CONVERT(VARCHAR(4),YEAR(dbo.fnUTC8Now()))+ '0101';
	EXEC spq.GetUseArch @pTable = 'eRollTran',       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 

	--FOR XML
	--DECLARE @sResult TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wLabelCode VARCHAR(30)
	--	,wSeqNo INT
	--	,wLabelTitle NVARCHAR(100)
	--)
	--SELECT * FROM @sResult; RETURN;

	CREATE TABLE #sAgentList_GetAgentTypeLabelElite
	(		
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #GetAgentLabel_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wLabelCode VARCHAR(30)
		,wSeqNo INT
		,wLabelTitle NVARCHAR(100)
	)

	CREATE TABLE #AgentRollingYearMonth
	(
	    wAgentCodeIn VARCHAR(14)
		,wYear VARCHAR(5)
		,wMonth VARCHAR(5)
	)

	CREATE TABLE #AgentRollingThreeDay
	(
         wAgentCodeIn VARCHAR(14)
	)

	IF LEFT(LTRIM(@pAgentCodeInLst),1) = '{' OR LEFT(LTRIM(@pAgentCodeInLst),1) =  '[' BEGIN
	    INSERT #sAgentList_GetAgentTypeLabelElite(wAgentCodeIn)
		SELECT wAgentCodeIn
		FROM OPENJSON(@pAgentCodeInLst)
		WITH(wAgentCodeIn varchar(14));
	END 
	ELSE BEGIN
	     INSERT #sAgentList_GetAgentTypeLabelElite(wAgentCodeIn)
		 SELECT @pAgentCodeInLst
	END

	--獲取戶口包下線有轉碼的月份
	;WITH cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM arch.vwRollTranDtl WITH (NOLOCK)
		WHERE @sUseArcheRollTran = 'Y' 
		UNION ALL
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM dbo.eRollTranDtl WITH (NOLOCK)
	), cteAllDownAgent AS (
	      SELECT mal.wAgentCodeIn, al.wAgentCodeIn AS wLvlAgentCodeIn
		  FROM mAgentLevel mal
		  INNER JOIN #sAgentList_GetAgentTypeLabelElite al ON al.wAgentCodeIn = mal.wLvlAgentCodeIn
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   --AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO #AgentRollingYearMonth(wAgentCodeIn,wYear,wMonth)
	SELECT da.wLvlAgentCodeIn AS wAgentCodeIn,ertd.wYear,ertd.wMonth
	FROM cteAllRollTran ert
	LEFT JOIN cteAllRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
	INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ert.wAgentCodeIn
	GROUP BY da.wLvlAgentCodeIn,ertd.wYear,ertd.wMonth

	----獲取戶口包下線三天轉碼記錄
	-- 2019-12-09_14:45:55 Turn SP
	;WITH cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM arch.vwRollTranDtl WITH (NOLOCK)
		WHERE @sUseArcheRollTran = 'Y' 
		UNION ALL
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM dbo.eRollTranDtl WITH (NOLOCK)
	)
	SELECT ert.wAgentCodeIn,ertd.wTranNo,ertd.wRollDateTime
	INTO #sAllRollTranDtl_GetAgentTypeLabelElite
	FROM cteAllRollTran ert
	LEFT JOIN cteAllRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
	WHERE ertd.wRollDateTime >= DATEADD(DAY,-3,@sNowDate);

	--;WITH cteAllRollTran AS
	--(
	--	SELECT wAgentCodeIn, wTranNo, wChipCode FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
	--	UNION ALL
	--	SELECT wAgentCodeIn, wTranNo, wChipCode FROM dbo.eRollTran WITH (NOLOCK)
	--), cteAllRollTranDtl AS
	--(
	--	SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM arch.vwRollTranDtl WITH (NOLOCK)
	--	WHERE @sUseArcheRollTran = 'Y' 
	--	UNION ALL
	--	SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn FROM dbo.eRollTranDtl WITH (NOLOCK)
	--), 
	;WITH cteAllDownAgent AS (
	      SELECT mal.wAgentCodeIn, al.wAgentCodeIn AS wLvlAgentCodeIn,ma.wAgentType AS wLvlAgentType
		  FROM mAgentLevel mal
		  INNER JOIN #sAgentList_GetAgentTypeLabelElite al ON al.wAgentCodeIn = mal.wLvlAgentCodeIn
		  INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = al.wAgentCodeIn
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   --AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO #AgentRollingThreeDay(wAgentCodeIn)
	SELECT da.wLvlAgentCodeIn AS wAgentCodeIn
	FROM #sAllRollTranDtl_GetAgentTypeLabelElite  ertd
    INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ertd.wAgentCodeIn
	WHERE (da.wLvlAgentType = 'AGENT' OR (da.wLvlAgentType <> 'AGENT' AND da.wAgentCodeIn = da.wLvlAgentCodeIn))
	      AND ertd.wRollDateTime >= DATEADD(DAY,-3,@sNowDate)
    GROUP BY wLvlAgentCodeIn
	   	

	--公司戶口
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 1,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_COMPANY'
	INNER JOIN dbo.mAgentIdentity ai ON ai.wType = 'COMPANY_ACCT' AND ai.wValue = 'Y' AND ai.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE rd.wAgentCodeIn IS NULL

	--外團戶口
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 2,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_OVERSEAS'
	INNER JOIN mAgent ma2 ON ma2.wAgentCodeIn = ma.wAgentCodeIn AND (ma2.wLineGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P') OR ma2.wViewGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P'))
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE rd.wAgentCodeIn IS NULL

	--尊盈卡休息戶口（變為尊華會前，最後一次身份為尊盈）
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 3,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_A'
	INNER JOIN mAgent ma2 ON ma2.wAgentCodeIn = ma.wAgentCodeIn AND wAccountType = 'N01'
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ma.wAgentCodeIn
	WHERE rd.wAgentCodeIn IS NULL --AND (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = ma.wAgentCodeIn ORDER BY wUpdDt DESC) = 'A'
	    AND LEFT(aat.LastAccountTypeOrg,1) = 'A' --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType

	--尊悅卡休息戶口（變為尊華會前，最後一次身份為尊悅）
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 4,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_G'
	INNER JOIN mAgent ma2 ON ma2.wAgentCodeIn = ma.wAgentCodeIn AND wAccountType = 'N01'
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn 
	INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ma.wAgentCodeIn
	WHERE rd.wAgentCodeIn IS NULL --AND (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = ma.wAgentCodeIn ORDER BY wUpdDt DESC) = 'G'
	   AND LEFT(aat.LastAccountTypeOrg,1) = 'G' --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType

	--未分類戶口(3天內本戶連下線有轉碼，但市場部未分類)
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 5,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NOTYPE'
	INNER JOIN dbo.mAgentExt me ON me.wAgentCodeIn = ma.wAgentCodeIn AND me.wIsManualAgentType <> 'Y'
	INNER JOIN #AgentRollingThreeDay ar ON ar.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE rd.wAgentCodeIn IS NULL

    --未曾開通戶口(本戶連下線沒有轉碼)
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 6,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NEW'
	LEFT JOIN #GetAgentLabel_ResultData rd ON rd.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE rd.wAgentCodeIn IS NULL AND EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE wAgentCodeIn = ma.wAgentCodeIn)

	--轉賬戶口(6個月內，沒有轉碼而有轉賬或存款動作)
	INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 7,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_TRANSFER'
	WHERE EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE wAgentCodeIn = ma.wAgentCodeIn AND (wYear + wMonth) >= @sYearMthBeforeSixM)
	  AND EXISTS(
	            SELECT 1 FROM dbo.eChipTran ct 
			    INNER JOIN mSettlePeriod sp ON ct.wPeriodCodeIn = sp.wPeriodCodeIn  
			    WHERE ct.wAgentCodeIn = ma.wAgentCodeIn AND ct.wStoreType = 'STORE_C' AND ct.wStatus = 'O' AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeSixM
			)

	--消費戶口 (12個月內，有太陽城所有訂務/卡內/卡外消費)
    INSERT INTO #GetAgentLabel_ResultData(wAgentCodeIn,wLabelCode,wSeqNo,wLabelTitle)
	SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 8,al.wLabelTitle
	FROM #sAgentList_GetAgentTypeLabelElite ma
	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_EXPENSE'
	WHERE EXISTS(SELECT 1 FROM dbo.eExpTran et 
				INNER JOIN mSettlePeriod sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn 
				WHERE et.wAgentCodeIn = ma.wAgentCodeIn AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeOneYear
	)

	IF ISNULL(@pRtnResult,'Y') = 'Y'
	BEGIN
		SELECT * FROM #GetAgentLabel_ResultData ORDER BY wAgentCodeIn,wSeqNo
	END
	ELSE
	BEGIN
		SELECT @pResultJson = (
			SELECT *
				FROM #GetAgentLabel_ResultData
				FOR JSON PATH
		);
	END

    IF OBJECT_ID('tempdb..#sAgentList_GetAgentTypeLabelElite') IS NOT NULL
	   DROP TABLE #sAgentList_GetAgentTypeLabelElite
	IF OBJECT_ID('tempdb..#GetAgentLabel_ResultData') IS NOT NULL
	   DROP TABLE #GetAgentLabel_ResultData
	IF OBJECT_ID('tempdb..#AgentRollingYearMonth') IS NOT NULL
	   DROP TABLE #AgentRollingYearMonth
	IF OBJECT_ID('tempdb..#AgentRollingThreeDay') IS NOT NULL
	   DROP TABLE #AgentRollingThreeDay
	IF OBJECT_ID('tempdb..#sAllRollTranDtl_GetAgentTypeLabelElite') IS NOT NULL
		DROP TABLE #sAllRollTranDtl_GetAgentTypeLabelElite;
END
GO
