SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRemittanceLabel] (
	@pAgentCodeIn VARCHAR(14),
	@pAgentCodeInJson NVARCHAR(max) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14)

	SET @sAgentCodeIn = @pAgentCodeIn


	CREATE TABLE #sGetRemittanceLabel_Agent
	(
		wAgentCodeIn VARCHAR(14)
	)

	IF (ISNULL(@pAgentCodeInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetRemittanceLabel_Agent
		(
			wAgentCodeIn
		)
		SELECT
			DISTINCT wAgentCodeIn
		FROM OPENJSON (@pAgentCodeInJson) 
		WITH (
			wAgentCodeIn varchar(14) '$.wAgentCodeIn'				
		) 
	END

	IF (ISNULL(@pAgentCodeIn, '') <> '' AND (SELECT COUNT(1) FROM #sGetRemittanceLabel_Agent sgrl WHERE sgrl.wAgentCodeIn = @pAgentCodeIn) = 0 )
	BEGIN
		INSERT INTO #sGetRemittanceLabel_Agent
		(wAgentCodeIn)VALUES(@pAgentCodeIn)
	END	
	
	/*
		SHARE					= 股東
		SEC_SHARE				= 二線股東
		GAMBLERS				= 玩家
		AGENT					= 代理
		CREDIT_GAMBLERS			= 批額玩家
		CREDIT_AGENT			= 批額代理
		SEC_GAMBLERS			= 二線玩家
		SEC_AGENT				= 二線代理
		SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
		SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額

		--1		大額代理						開工本金	300萬以上			AGENT_LARGE
		--2		中額代理						開工本金	100-300萬以上		AGENT_MIDDLE
		--3		小額代理						開工本金	100萬以下			AGENT_SMALL
		--8		非現場大額代理				開工本金100-300萬以上			AGENT_TEL_LARGE
		--9		非現場中額代理				開工本金30-100萬				AGENT_TEL_MIDDLE
		--10	非現場小額代理				開工本金30萬以下				AGENT_TEL_SMALL

		--4		股東														SHARE
	
		--5		大額玩家						開工本金	300萬以上			GAMBLERS_LARGE
		--6		中額玩家						開工本金	100-300萬以上		GAMBLERS_MIDDLE
		--7		小額玩家						開工本金	100萬以下			GAMBLERS_SMALL
		--11	非現場大額玩家				開工本金100-300萬以上			GAMBLERS_TEL_LARGE
		--12	非現場中額玩家				開工本金30-100萬				GAMBLERS_TEL_MIDDLE
		--13	非現場小額玩家				開工本金30萬以下				GAMBLERS_TEL_SMALL
	
		--14	馬尼拉現場大額玩家			開工本金100-300萬以上			GAMBLERS_MANILA_LARGE

	*/

	DECLARE 
	@sRollingKey NUMERIC(18,6) = 0,
	@sRollingKey_Tel NUMERIC(18,6) = 0,
	@sRollingKey_Manila NUMERIC(18,6) = 0

	DECLARE @sResult TABLE (
		[wAgentCodeIn] varchar(14), [wLabel] varchar(30), [wSeq] int, [wColorA] varchar(20), [wColorB] varchar(20), [wTitle] nvarchar(100), [wTextColor] varchar(20) 
	)

	--SELECT * FROM @sResult return

		
	DECLARE @sSort TABLE (
		wAgentCodeIn VARCHAR(14)
		,wCode VARCHAR(20)
		,wRollingKey NUMERIC(18,6)
	)


	DECLARE @sAgentIdentity TABLE (
		[wAgentCodeIn] varchar(14), [wShareLevel] int, [wAgentLevel] int, [wAgentType] varchar(15), [wDirectCredit] char(1), [wIsDownLevel] varchar(1), [wIsCapital] varchar(1), [wIsCredit] varchar(1), [wAgentIdentity] varchar(19)
	)

	DECLARE @sXML NVARCHAR(MAX) = (SELECT (SELECT * FROM #sGetRemittanceLabel_Agent FOR XML RAW('Record'), TYPE) FOR XML PATH('DataSet'))
	
	INSERT INTO @sAgentIdentity
	(
	    wAgentCodeIn,
	    wShareLevel,
	    wAgentLevel,
	    wAgentType,
	    wDirectCredit,
	    wIsDownLevel,
	    wIsCapital,
	    wIsCredit,
	    wAgentIdentity
	)
	EXEC [spq].[GetAgentIdentity] @sXML

	INSERT INTO @sSort
	(
	    wAgentCodeIn,
	    wCode,
	    wRollingKey
	)
	SELECT wAgentCodeIn, 'SHARE', 99999999999
	FROM @sAgentIdentity
	WHERE wAgentIdentity IN ('SHARE','SEC_SHARE')


	DECLARE @sAgentRolling TABLE (
		wAgentCodeIn VARCHAR(14), wRollingKey NUMERIC(22,4), wRollingKey_Tel NUMERIC(22,4), wRollingKey_Manila NUMERIC(22,4) 
	)

	--現場轉碼
	INSERT INTO @sAgentRolling
	SELECT 
	wAgentCodeIn = ma.wAgentCodeIn
	,wRollingKey = MAX(CASE WHEN ISNULL(rt.wTelbSessionID,0) = 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) 
	,wRollingKey_Tel = MAX(CASE WHEN ISNULL(rt.wTelbSessionID,0) <> 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) 
	,wRollingKey_Manila = MAX(CASE WHEN mc.wLocationGrp = 'philip02' AND ISNULL(rt.wTelbSessionID,0) = 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) 
	FROM dbo.eRollTranDtl dtl
	INNER JOIN dbo.eRollTran rt
	ON rt.wTranNo = dtl.wTranNo
	INNER JOIN #sGetRemittanceLabel_Agent ma
	ON rt.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN dbo.mCompany mc
	ON dtl.wCompNo = mc.wCompNo
	WHERE dtl.wRollDateTime >= DATEADD(DAY, -90, GETDATE())
			AND dtl.wSetType = 'KEY'
			AND dtl.wRolling > 0
			AND dtl.wSettleInstantTranNo = ''
	GROUP BY ma.wAgentCodeIn

	--好易投買點
	--SELECT @sRollingKey_Tel = CASE WHEN ISNULL(MAX(ettd.wAmount),0) >  @sRollingKey_Tel THEN ISNULL(MAX(ettd.wAmount),0) ELSE @sRollingKey_Tel END
	;WITH cteOS AS (
		SELECT ett.wAgentCodeIn, ISNULL(MAX(ettd.wAmount),0) AS wRollingKey_Tel_OS
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN #sGetRemittanceLabel_Agent ma
		ON ett.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ettd.wCurDateTime >= DATEADD(DAY, -90, GETDATE())
		AND ettd.wType = 'FUND_IN'
		GROUP BY ett.wAgentCodeIn
	)

	UPDATE ar SET ar.wRollingKey_Tel = os.wRollingKey_Tel_OS
	FROM @sAgentRolling ar
	INNER JOIN cteOS os
	ON ar.wAgentCodeIn = os.wAgentCodeIn
	WHERE os.wRollingKey_Tel_OS > ar.wRollingKey_Tel

	INSERT INTO @sSort SELECT sar.wAgentCodeIn, 'ROLLINGKEY', sar.wRollingKey FROM @sAgentRolling sar
	INSERT INTO @sSort SELECT sar.wAgentCodeIn, 'ROLLINGKEY_TEL', sar.wRollingKey_Tel FROM @sAgentRolling sar
	INSERT INTO @sSort SELECT sar.wAgentCodeIn, 'ROLLINGKEY_MANILA', sar.wRollingKey_Manila FROM @sAgentRolling sar


	--代理
	--IF ((SELECT TOP 1 wAgentIdentity FROM @sAgentIdentity) IN ('SHARE','SEC_SHARE','AGENT','CREDIT_AGENT','SEC_AGENT','SEC_CREDIT_AGENT'))
	--BEGIN

		;WITH cteRollingKey AS (
			SELECT ROW_NUMBER() OVER(PARTITION BY ss.wAgentCodeIn ORDER BY ss.wRollingKey desc) AS wSeq, ss.* 
			FROM @sSort ss
			INNER JOIN @sAgentIdentity ai
			ON ss.wAgentCodeIn = ai.wAgentCodeIn 
			WHERE ai.wAgentIdentity IN ('SHARE','SEC_SHARE','AGENT','CREDIT_AGENT','SEC_AGENT','SEC_CREDIT_AGENT')
		)

		INSERT INTO @sResult
		SELECT s.wAgentCodeIn AS wAgentCodeIn
		,CASE 
			WHEN wCode = 'SHARE' THEN 'SHARE'
			WHEN wCode = 'ROLLINGKEY' THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN 'AGENT_SMALL'
				WHEN wRollingKey > 3000000 THEN 'AGENT_LARGE'
				else 'AGENT_MIDDLE' END
			WHEN wCode = 'ROLLINGKEY_TEL' THEN 
			CASE 
				WHEN wRollingKey < 300000 THEN 'AGENT_TEL_SMALL'
				WHEN wRollingKey > 1000000 THEN 'AGENT_TEL_LARGE'
				else 'AGENT_TEL_MIDDLE' END 
		END AS wLabel
		,wSeq AS wSeq
		,CASE 
			WHEN wSeq = 1 THEN '#000000'
			WHEN wSeq = 2 THEN '#2F75B5'
			WHEN wSeq = 3 THEN '#808080' 
			ELSE '#808080'
		END AS wColorA
		,CASE 
			WHEN wSeq = 1 THEN '#000000'
			WHEN wSeq = 2 THEN '#2F75B5'
			WHEN wSeq = 3 THEN '#808080' 
			ELSE '#808080'
		END  AS wColorB
		,CASE 
			WHEN wCode = 'SHARE' THEN N'股東'
			WHEN wCode = 'ROLLINGKEY' THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額代理'
				WHEN wRollingKey > 3000000 THEN N'大額代理'
				else N'中額代理' END
			WHEN wCode = 'ROLLINGKEY_TEL' THEN 
			CASE 
				WHEN wRollingKey < 300000 THEN N'非現場小額代理'
				WHEN wRollingKey > 1000000 THEN N'非現場大額代理'
				else N'非現場中額代理' END 
		END AS wTitle
		,'#FFFFFF' AS wTextColor
		FROM cteRollingKey s 
		WHERE s.wCode <> 'ROLLINGKEY_MANILA' AND wRollingKey > 0
		ORDER BY s.wRollingKey desc

	
	--END
	--ELSE
	----玩家
	--BEGIN

		;WITH cteRollingKey AS (
			SELECT ROW_NUMBER() OVER(PARTITION BY ss.wAgentCodeIn ORDER BY ss.wRollingKey desc) AS wSeq, ss.* 
			FROM @sSort ss
			INNER JOIN @sAgentIdentity ai
			ON ss.wAgentCodeIn = ai.wAgentCodeIn 
			WHERE ai.wAgentIdentity NOT IN ('SHARE','SEC_SHARE','AGENT','CREDIT_AGENT','SEC_AGENT','SEC_CREDIT_AGENT')
		)

		INSERT INTO @sResult
		SELECT s.wAgentCodeIn AS wAgentCodeIn
		,CASE 
			WHEN wCode = 'ROLLINGKEY_MANILA' THEN 'GAMBLERS_MANILA_LARGE'
			WHEN wCode = 'ROLLINGKEY' THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN 'GAMBLERS_SMALL'
				WHEN wRollingKey > 3000000 THEN 'GAMBLERS_LARGE'
				else 'GAMBLERS_MIDDLE' END
			WHEN wCode = 'ROLLINGKEY_TEL' THEN 
			CASE 
				WHEN wRollingKey < 300000 THEN 'GAMBLERS_TEL_SMALL'
				WHEN wRollingKey > 1000000 THEN 'GAMBLERS_TEL_LARGE'
				else 'GAMBLERS_TEL_MIDDLE' END 
		END AS wLabel
		,wSeq AS wSeq
		,CASE 
			WHEN wSeq = 1 THEN '#000000'
			WHEN wSeq = 2 THEN '#2F75B5'
			WHEN wSeq = 3 THEN '#808080' 
			ELSE '#808080'
		END AS wColorA
		,CASE 
			WHEN wSeq = 1 THEN '#000000'
			WHEN wSeq = 2 THEN '#2F75B5'
			WHEN wSeq = 3 THEN '#808080' 
			ELSE '#808080'
		END  AS wColorB
		,CASE 
			WHEN wCode = 'ROLLINGKEY_MANILA' THEN N'馬尼拉現場大額玩家'
			WHEN wCode = 'SHARE' THEN N'股東'
			WHEN wCode = 'ROLLINGKEY' THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額玩家'
				WHEN wRollingKey > 3000000 THEN N'大額玩家'
				else N'中額玩家' END
			WHEN wCode = 'ROLLINGKEY_TEL' THEN 
			CASE 
				WHEN wRollingKey < 300000 THEN N'非現場小額玩家'
				WHEN wRollingKey > 1000000 THEN N'非現場大額玩家'
				else N'非現場中額玩家' END 
		END AS wTitle
		,'#FFFFFF' AS wTextColor
		FROM cteRollingKey s 
		WHERE (s.wCode <> 'ROLLINGKEY_MANILA' AND wRollingKey > 0)
		OR (s.wCode = 'ROLLINGKEY_MANILA' AND wRollingKey > 1000000)
		ORDER BY s.wRollingKey desc

	--END
 
	SELECT * FROM @sResult


	IF OBJECT_ID('tempdb..#sGetRemittanceLabel_Agent') IS NOT NULL
	DROP TABLE #sGetRemittanceLabel_Agent
    
END







GO
