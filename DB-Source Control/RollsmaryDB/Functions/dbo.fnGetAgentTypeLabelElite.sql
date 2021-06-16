SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAgentTypeLabelElite]
(
	/*
	 版面:新查數易- [尊華會]獲取Agent類別Label
	 2019-08-20  fix 判斷轉碼要包含所有下線
	 2019-10-24  會員級別有增加，更新條件
	 2019-10-24  fix 取六個月不對的bug

	 select dbo.fnGetAgentTypeLabelElite('1000010180',default)
	*/
	@pAgentCodeIn VARCHAR(14),
	@pNow DATETIME2(7) = '2019-10-31'
)
RETURNS NVARCHAR(200)
AS
BEGIN

	DECLARE @sLabel AS NVARCHAR(200) = '';

	DECLARE @sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1) = 'Y',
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
	--EXEC spq.GetUseArch @pTable = 'eRollTran',       -- varchar(50)
	--					@pDateTime = @sDateTime,  -- varchar(20)
	--					@pUseArch =  @sUseArcheRollTran OUTPUT; 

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

	DECLARE @GetAgentLabel_ResultData AS TABLE
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel VARCHAR(30)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
	)

	DECLARE @AgentRollingYearMonth AS TABLE
	(
		wYear VARCHAR(5)
		,wMonth VARCHAR(5)
	)

	DECLARE @AgentRollingThreeDay AS TABLE
	(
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
	      SELECT mal.wAgentCodeIn
		  FROM mAgentLevel mal
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO @AgentRollingYearMonth
	SELECT ertd.wYear,ertd.wMonth
	FROM cteAllRollTran ert WITH (NOLOCK)
	LEFT JOIN cteAllRollTranDtl ertd WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	--INNER JOIN dbo.mAgent ma		
	--	ON ma.wAgentCodeIn = ert.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN ('A','I')  AND ma.wIsShareGrp = ''   
	INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ert.wAgentCodeIn
	--WHERE  ma.wUpLvlAgentCodeIn = @pAgentCodeIn  OR  ma.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ertd.wYear,ertd.wMonth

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
	      SELECT mal.wAgentCodeIn
		  FROM mAgentLevel mal
		  WHERE wEffectYearMth <= @sYearMth
		   AND (wExpireYearMth = '' OR wExpireYearMth >= @sYearMth)
		   AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO @AgentRollingThreeDay
	SELECT ert.wAgentCodeIn,ertd.wRollDateTime
	FROM cteAllRollTran ert WITH (NOLOCK)
	LEFT JOIN cteAllRollTranDtl ertd WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN dbo.mAgent ma		
		ON ma.wAgentCodeIn = @pAgentCodeIn
    INNER JOIN cteAllDownAgent da ON da.wAgentCodeIn = ert.wAgentCodeIn
	WHERE (ma.wAgentType IN('AGENT','ALL') OR (ma.wAgentType = 'GAMBLERS' AND da.wAgentCodeIn = @pAgentCodeIn))
	      AND ertd.wRollDateTime >= DATEADD(DAY,-3,@sNowDate)

	IF EXISTS(select 1 FROM mAgentIdentity WHERE wType = 'COMPANY_ACCT' AND wValue = 'Y' AND wAgentCodeIn = @pAgentCodeIn) 
	BEGIN
	    --公司戶口
        INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 1,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_COMPANY'
		WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn
	END
    ELSE IF EXISTS(SELECT 1 FROM mAgent ma 
            WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn AND (ma.wLineGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P') 
			   OR ma.wViewGrp in ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P'))) 
	BEGIN
	    --外團戶口
	    INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 2,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_OVERSEAS'
		WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC) IN ('A')
	        AND EXISTS(SELECT 1 FROM mAgent WHERE wStatus IN ('A','I') AND wAgentCodeIn = @pAgentCodeIn AND wAccountType = 'N01') BEGIN 
		--尊盈卡休息戶口（變為尊華會前，最後一次身份為尊盈）
		INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 3,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_A'
		WHERE ma.wStatus IN ('A','I')  AND ma.wAgentCodeIn = @pAgentCodeIn
	END 
	ELSE IF (SELECT TOP 1 LEFT(wAccountTypeFm,1) FROM dbo.eAgentAccountTypeTranV2 where wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC) IN ('G')
	        AND EXISTS(SELECT 1 FROM mAgent WHERE wStatus IN ('A','I') AND wAgentCodeIn = @pAgentCodeIn AND wAccountType = 'N01') BEGIN
		--尊悅卡休息戶口（變為尊華會前，最後一次身份為尊悅）
		INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 4,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (nolock) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_SLEEP_G'
		WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF EXISTS(SELECT 1 FROM mAgent ma INNER JOIN  dbo.mAgentExt me ON ma.wAgentCodeIn  = me.wAgentCodeIn 
	                WHERE wStatus IN ('A','I')  AND me.wIsManualAgentType <> 'Y' AND ma.wAgentCodeIn = @pAgentCodeIn) 
		  AND EXISTS(SELECT 1 FROM @AgentRollingThreeDay) BEGIN
	    --未分類戶口(3天內本戶連下線有轉碼，但市場部未分類)
		INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 5,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NOTYPE'
		WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF NOT EXISTS(SELECT 1 FROM @AgentRollingYearMonth) BEGIN
	    --未曾開通戶口(本戶連下線沒有轉碼)
		INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 6,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		LEFT JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_NEW'
		WHERE ma.wStatus IN ('A','I') AND ma.wAgentCodeIn = @pAgentCodeIn
	END

	--轉賬戶口(6個月內，沒有轉碼而有轉賬或存款動作)
	IF EXISTS(SELECT 1 FROM dbo.eChipTran ct INNER JOIN mSettlePeriod sp ON ct.wPeriodCodeIn = sp.wPeriodCodeIn  WHERE ct.wAgentCodeIn = @pAgentCodeIn AND ct.wStoreType = 'STORE_C' AND ct.wStatus = 'O' AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeSixM) 
	   AND NOT EXISTS(SELECT 1 FROM @AgentRollingYearMonth WHERE (wYear + wMonth) >= @sYearMthBeforeSixM) BEGIN
	    INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 7,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_TRANSFER'
		WHERE ma.wStatus = 'A' AND ma.wAgentCodeIn = @pAgentCodeIn
	END

	--消費戶口 (12個月內，有太陽城所有訂務/卡內/卡外消費)
	IF EXISTS(SELECT 1 FROM dbo.eExpTran et INNER JOIN mSettlePeriod sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn WHERE et.wAgentCodeIn = @pAgentCodeIn AND (sp.wYear + sp.wMonth) >= @sYearMthBeforeOneYear)  
    BEGIN
	    INSERT INTO @GetAgentLabel_ResultData
		SELECT ma.wAgentCodeIn,al.wLabelCode,wSeqNo = 8,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
		FROM dbo.mAgent ma WITH (NOLOCK) 
		INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_EXPENSE'
		WHERE ma.wStatus = 'A' AND ma.wAgentCodeIn = @pAgentCodeIn
	END

	----月息戶口
	--IF EXISTS(SELECT 1 FROM dbo.eCapitalTran WHERE wType = 'M' AND wAgentCodeIn = @pAgentCodeIn) AND NOT EXISTS(SELECT 1 FROM #AgentRollingYearMonth WHERE (wYear + wMonth) >= @sYearMthBeforeSixM) BEGIN
    --  INSERT INTO #GetAgentLabel_ResultData
	--	SELECT ma.wAgentCodeIn,al.wLabelCode,al.wSeqNo,al.wBackGroundColorA,al.wBackGroundColorB,al.wLabelTitle,al.wForeGroundColor
	--	FROM dbo.mAgent ma WITH (nolock) 
	--	INNER JOIN dbo.mAgentLabel al ON al.wLabelCode = 'AGENT_TYPE_CAPITAL_M'
	--	WHERE ma.wStatus = 'A' AND ma.wAgentCodeIn = @pAgentCodeIn
	--END



	 SELECT @sLabel =  STRING_AGG(CONVERT(VARCHAR, wSeq) + '.' + wTitle + ' ','') WITHIN GROUP(ORDER BY wSeq ) 
	 FROM @GetAgentLabel_ResultData 
	 GROUP BY wAgentCodeIn 
	



	RETURN @sLabel;
END
GO
