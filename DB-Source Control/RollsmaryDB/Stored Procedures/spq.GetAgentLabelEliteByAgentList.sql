SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentLabelEliteByAgentList]
(
/*
   版面:SetAgentAccountTypeTranV4 取得AgentLabelElite List 
    2019-10-31_02:12:18  因原SP速度太慢, turn

	DECLARE @pAgentList NVARCHAR(max);
	SELECT @pAgentList=(SELECT TOP 500 ecaatudl.wAgentCodeIn FROM RollsMary_Sync.dbo.eCalAgentAccountTypeUpDownLog AS ecaatudl WHERE ecaatudl.wHasUpdate = 'Y'
              FOR JSON PATH);
    EXEC [spq].[GetAgentLabelEliteByAgentList] @pAgentList
*/
	@pAgentList NVARCHAR(max) = '' --Json List
)
AS

BEGIN
	SET NOCOUNT ON;
	DECLARE @pAgentCodeIn VARCHAR(14);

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


						
	CREATE TABLE #sAgentList_Label (		
				wAgentCodeIn	VARCHAR(14)
	)

	INSERT INTO #sAgentList_Label(wAgentCodeIn)
					 SELECT DISTINCT wAgentCodeIn
						FROM OPENJSON(@pAgentList)
						WITH(
						 wAgentCodeIn varchar(14)
						);

	--SELECT * FROM #sAgentList_Label;
	--FOR XML
	--DECLARE @sResult TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wLabel VARCHAR(30)
	--	,wSeq INT
	--	,wColorA VARCHAR(20)
	--	,wColorB VARCHAR(20)
	--	,wTitle NVARCHAR(100)
	--	,wTextColor VARCHAR(20)
	--)
	--SELECT * FROM @sResult; RETURN;

	CREATE TABLE #GetAgentLabel_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel VARCHAR(30)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
	)

	CREATE TABLE #AgentRollingYearMonth
	(
		wLvlAgentCodeIn VARCHAR(14),
		wYear VARCHAR(5)
		,wMonth VARCHAR(5)
	)

	CREATE TABLE #AgentRollingThreeDay
	(
	     wLvlAgentCodeIn VARCHAR(14),
         wAgentCodeIn VARCHAR(14)
		,wRollDateTime DATETIME2
	)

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
	      SELECT mal.wLvlAgentCodeIn,mal.wAgentCodeIn
		  FROM mAgentLevel mal
		  INNER JOIN #sAgentList_Label AS sall ON mal.wLvlAgentCodeIn = sall.wAgentCodeIn
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   --AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO #AgentRollingYearMonth(wLvlAgentCodeIn, wYear, wMonth)
	SELECT da.wLvlAgentCodeIn,ertd.wYear,ertd.wMonth
	FROM cteAllRollTran ert WITH (NOLOCK)
	LEFT JOIN cteAllRollTranDtl ertd WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	--INNER JOIN dbo.mAgent ma		
	--	ON ma.wAgentCodeIn = ert.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN ('A','I')  AND ma.wIsShareGrp = ''   
	INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ert.wAgentCodeIn
	--WHERE  ma.wUpLvlAgentCodeIn = @pAgentCodeIn  OR  ma.wAgentCodeIn = @pAgentCodeIn
	GROUP BY da.wLvlAgentCodeIn,ertd.wYear,ertd.wMonth
	--SELECT * FROM #AgentRollingYearMonth

	--獲取戶口包下線三天轉碼記錄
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
	      SELECT mal.wLvlAgentCodeIn,mal.wAgentCodeIn
		  FROM mAgentLevel mal
		   INNER JOIN #sAgentList_Label AS sall ON mal.wLvlAgentCodeIn = sall.wAgentCodeIn
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   --AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO #AgentRollingThreeDay(wLvlAgentCodeIn, wAgentCodeIn, wRollDateTime)
	SELECT da.wLvlAgentCodeIn,ert.wAgentCodeIn,ertd.wRollDateTime
	FROM cteAllRollTran ert WITH (NOLOCK)
	LEFT JOIN cteAllRollTranDtl ertd WITH (NOLOCK) ON ert.wTranNo = ertd.wTranNo
    INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ert.wAgentCodeIn
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = da.wLvlAgentCodeIn
	LEFT JOIN #sAgentList_Label AS sall ON da.wAgentCodeIn = sall.wAgentCodeIn
	WHERE (ma.wAgentType IN('AGENT','ALL') OR (ma.wAgentType = 'GAMBLERS' AND sall.wAgentCodeIn IS NOT NULL))
	      AND ertd.wRollDateTime >= DATEADD(DAY,-3,@sNowDate)
	--SELECT * FROM #AgentRollingThreeDay

	--IF EXISTS(select 1 FROM mAgentIdentity WHERE wType = 'COMPANY_ACCT' AND wValue = 'Y' AND wAgentCodeIn = @pAgentCodeIn) 
	BEGIN --公司戶口
        INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 1,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_COMPANY'
		INNER JOIN dbo.mAgentIdentity AS mai ON mai.wType = 'COMPANY_ACCT' AND mai.wValue = 'Y' AND mai.wAgentCodeIn = sall.wAgentCodeIn
		WHERE ma.wStatus IN ('A','I') --AND ma.wAgentCodeIn = @pAgentCodeIn
	END
    --ELSE IF EXISTS(SELECT 1 FROM mAgent ma 
    --        WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn AND (ma.wLineGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P') 
			 --  OR ma.wViewGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P'))) 
	BEGIN --外團戶口
	    INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 2,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_OVERSEAS'
		WHERE ma.wStatus IN ('A','I') --AND ma.wAgentCodeIn = @pAgentCodeIn
		AND (ma.wLineGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P') 
		  OR ma.wViewGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P'))
	END
	--ELSE IF (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC) IN ('A')
	--        AND EXISTS(SELECT 1 FROM mAgent WHERE wStatus IN ('A','I') AND wAgentCodeIn = @pAgentCodeIn AND wAccountType = 'N01') 
	BEGIN 
		--尊盈卡休息戶口（變為尊華會前，最後一次身份為尊盈）
		;WITH cteAccountType AS (
		   SELECT wAgentCodeIn,MAX(wUpdDt) AS wUpdDt FROM dbo.eAgentAccountTypeTranV2 GROUP BY wAgentCodeIn 
		)
		INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 3,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.eAgentAccountTypeTranV2 att ON att.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN cteAccountType at ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wUpdDt = att.wUpdDt
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_A'
		WHERE ma.wStatus IN ('A','I') AND ma.wAccountType = 'N01'  --AND ma.wAgentCodeIn = @pAgentCodeIn
		  AND LEFT(att.wAccountTypeFm,1) = 'A'
	END 
	--ELSE IF (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC) IN ('G')
	--        AND EXISTS(SELECT 1 FROM mAgent WHERE wStatus IN ('A','I') AND wAgentCodeIn = @pAgentCodeIn AND wAccountType = 'N01') BEGIN
	--尊悅卡休息戶口（變為尊華會前，最後一次身份為尊悅）
	BEGIN
	   ;WITH cteAccountType AS (
		   SELECT wAgentCodeIn,MAX(wUpdDt) AS wUpdDt FROM dbo.eAgentAccountTypeTranV2 GROUP BY wAgentCodeIn 
		)
		INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 4,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (nolock) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.eAgentAccountTypeTranV2 att ON att.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN cteAccountType at ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wUpdDt = att.wUpdDt
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_G'
		WHERE ma.wStatus IN ('A','I') AND ma.wAccountType = 'N01' --AND ma.wAgentCodeIn = @pAgentCodeIn
		  AND LEFT(att.wAccountTypeFm,1) = 'G'
	END
	--ELSE IF EXISTS(SELECT 1 FROM mAgent ma INNER JOIN  dbo.mAgentExt me ON ma.wAgentCodeIn  = me.wAgentCodeIn 
	--                WHERE wStatus IN ('A','I')  AND me.wIsManualAgentType <> 'Y' AND ma.wAgentCodeIn = @pAgentCodeIn) 
	--	  AND EXISTS(SELECT 1 FROM #AgentRollingThreeDay) BEGIN
	BEGIN
	    --未分類戶口(3天內本戶連下線有轉碼，但市場部未分類)
		INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 5,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN  dbo.mAgentExt me ON ma.wAgentCodeIn  = me.wAgentCodeIn 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NOTYPE'
		WHERE ma.wStatus IN ('A','I') AND ISNULL(me.wIsManualAgentType,'') <> 'Y' --AND ma.wAgentCodeIn = @pAgentCodeIn
		      AND  EXISTS(SELECT 1 FROM #AgentRollingThreeDay WHERE wLvlAgentCodeIn = sall.wAgentCodeIn)
	END
	--ELSE IF NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth) BEGIN
	BEGIN
	    --未曾開通戶口(本戶連下線沒有轉碼)
		INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 6,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		LEFT JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NEW'
		WHERE ma.wStatus IN ('A','I') --AND ma.wAgentCodeIn = @pAgentCodeIn
		   AND NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE wLvlAgentCodeIn = sall.wAgentCodeIn)
	END

	--轉賬戶口(6個月內，沒有轉碼而有轉賬或存款動作)
	--IF EXISTS(SELECT 1 FROM dbo.eChipTran ct INNER JOIN mSettlePeriod sp ON ct.wPeriodCodeIn = sp.wPeriodCodeIn  WHERE ct.wAgentCodeIn = @pAgentCodeIn AND ct.wStoreType = 'STORE_C' AND ct.wStatus = 'O' AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeSixM) 
	--   AND NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE (wYear + wMonth) >= @sYearMthBeforeSixM) 
	BEGIN
	    INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 7,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_TRANSFER'
		WHERE ma.wStatus IN ('A','I') --AND ma.wAgentCodeIn = @pAgentCodeIn
		AND EXISTS(SELECT 1 FROM dbo.eChipTran ct INNER JOIN mSettlePeriod sp ON ct.wPeriodCodeIn = sp.wPeriodCodeIn  WHERE ct.wAgentCodeIn = sall.wAgentCodeIn AND ct.wStoreType = 'STORE_C' AND ct.wStatus = 'O' AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeSixM) 
		AND NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE wLvlAgentCodeIn = sall.wAgentCodeIn AND (wYear + wMonth) >= @sYearMthBeforeSixM) 
	END

	--消費戶口 (12個月內，有太陽城所有訂務/卡內/卡外消費)
	--IF EXISTS(SELECT 1 FROM dbo.eExpTran et INNER JOIN mSettlePeriod sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn WHERE et.wAgentCodeIn = @pAgentCodeIn AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeOneYear)  
    BEGIN
	    INSERT INTO #GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 8,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN #sAgentList_Label AS sall ON ma.wAgentCodeIn = sall.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_EXPENSE'
		WHERE ma.wStatus IN ('A','I') --AND ma.wAgentCodeIn = @pAgentCodeIn
		 AND EXISTS(SELECT 1 FROM dbo.eExpTran et INNER JOIN mSettlePeriod sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn WHERE et.wAgentCodeIn = sall.wAgentCodeIn AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeOneYear)  
	END

	----月息戶口
	--IF EXISTS(SELECT 1 FROM dbo.eCapitalTran WHERE wType = 'M' AND wAgentCodeIn = @pAgentCodeIn) AND NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE (wYear + wMonth) >= @sYearMthBeforeSixM) BEGIN
    --  INSERT INTO #GetAgentLabel_ResultData
	--	SELECT ma.wAgentCodeIn,al.wLabelCode,al.wSeqNo,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
	--	FROM dbo.mAgent ma WITH (nolock) 
	--	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_CAPITAL_M'
	--	WHERE ma.wStatus = 'A' AND ma.wAgentCodeIn = @pAgentCodeIn
	--END

	SELECT * FROM #GetAgentLabel_ResultData ORDER BY wSeq

	--SELECT * FROM #AgentRollingThreeDay;
	--SELECT wLvlAgentCodeIn,STRING_AGG(wYear + wMonth,',') AS wYearMonth FROM #AgentRollingYearMonth GROUP BY wLvlAgentCodeIn

	IF OBJECT_ID('tempdb..#GetAgentLabel_ResultData') IS NOT NULL
	   DROP TABLE #GetAgentLabel_ResultData
	IF OBJECT_ID('tempdb..#AgentRollingYearMonth') IS NOT NULL
	   DROP TABLE #AgentRollingYearMonth
	IF OBJECT_ID('tempdb..#AgentRollingThreeDay') IS NOT NULL
	   DROP TABLE #AgentRollingThreeDay
	IF OBJECT_ID('tempdb..#sAgentList_Label') IS NOT NULL
		DROP TABLE #sAgentList_Label;
END
GO
