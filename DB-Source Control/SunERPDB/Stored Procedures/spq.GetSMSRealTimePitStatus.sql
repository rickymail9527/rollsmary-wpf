SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSRealTimePitStatus]
AS
BEGIN
	
	/*
		全日戶口: xx (在場人數) 離場人數
		此SECTION為全球
		在場: 總數 股東:xx 代理:xx 玩家:xx
		信貸戶口: 在場非現金客數 
		現金戶口: 在場現金客數(EXCLUDE有"可月結"LABEL)
		現金月結: 在場[現金客+可月結]數
		易加彩戶口: 在場&是"易加彩"類型PROGRAM的客人數
		人仔戶口: 在場人民幣入場客人數
		營運戶口: 在場營運入場客人數
		B數戶口: B數入場客人數
		現金分享: 在場&有TICK"推薦人"PROGRAM的客人數


		澳門
		全日戶口: xx (在場人數) 離場人數
		在場: 總數 股東:xx 代理:xx 玩家:xx
		信貸戶口: 在場非現金客數 
		現金戶口: 在場現金客數(EXCLUDE有"可月結"LABEL)
		現金月結: 在場[現金客+可月結]數
		易加彩戶口: 在場&是"易加彩"類型PROGRAM的客人數
		人仔戶口: 在場人民幣入場客人數
		營運戶口: 在場營運入場客人數
		B數戶口: B數入場客人數
		現金分享: 在場&有TICK"推薦人"PROGRAM的客人數


		馬尼拉
		全日戶口: xx (在場人數) 離場人數
		在場: 總數 股東:xx 代理:xx 玩家:xx
		港幣: 馬尼拉場館在場港幣入場客人數
		披索: 馬尼拉場館在場披索入場客人數
		1配1: 馬尼拉場館在場&是"1配1現金"類型PROGRAM的客人數
		交易碼: 馬尼拉場館在場交易碼入場客人數
		信貸戶口: 馬尼拉場館在場非現金客數
		現金月結: 馬尼拉場館在場[現金客+可月結]數


		越南
		全日戶口: xx (在場人數) 離場人數
		在場: 總數 股東:xx 代理:xx 玩家:xx
		A數: 越南場館A數入場客人數
		B數: 越南場館B數入場客人數
	*/

	SET NOCOUNT ON;

	DECLARE
		@sCurrDate			DATETIME2(7) = CONVERT(DATE, dbo.fnUTC8Now())


	CREATE TABLE #tmpPitList (
		AgentCodeIn				VARCHAR(14),
		PitTranRid				BIGINT,
		CurrCode				VARCHAR(3),
		RecStatus				VARCHAR(1),
		RollTranNo				VARCHAR(14),
		ShowType				VARCHAR(1),
		PitLocation				VARCHAR(50),
		IsAgent					VARCHAR(1) DEFAULT 'N',		-- 代理
		IsGamblers				VARCHAR(1) DEFAULT 'N',		-- 玩家
		IsShareGrp				VARCHAR(1) DEFAULT 'N',		-- 股東
		IsCashCust				VARCHAR(1) DEFAULT 'N',		-- 現金客
		IsMthEnd				VARCHAR(1) DEFAULT 'N',		-- 可月結
		IsOperate				VARCHAR(1) DEFAULT 'N',		-- 營運
		CashShare				VARCHAR(1) DEFAULT 'N',		-- 現金分享
		Cash_OTO				VARCHAR(1) DEFAULT 'N',		-- 一配一
		Quick_IOU				VARCHAR(1) DEFAULT 'N',		-- 易加彩
		Chip_DIS				VARCHAR(1) DEFAULT 'N'		-- 交易碼
	)

	CREATE TABLE #sTmpResult (
		GroupType			VARCHAR(30),
		RecType				VARCHAR(30),
		RecDesc				NVARCHAR(50),
		CheckInCount		INT DEFAULT 0,
		CheckOutCount		INT DEFAULT 0,
		ShareGrpCount		INT DEFAULT 0,
		AgentCount			INT DEFAULT 0,
		GamblersCount		INT DEFAULT 0
	)

	DECLARE @sResult TABLE  (
		GroupType			VARCHAR(30),
		GroupSeqNo			INT,
		RecType				VARCHAR(30),
		RecSeqNo			INT,
		RecDesc				NVARCHAR(50),
		CheckInCount		INT DEFAULT 0,
		CheckOutCount		INT DEFAULT 0,
		ShareGrpCount		INT DEFAULT 0,
		AgentCount			INT DEFAULT 0,
		GamblersCount		INT DEFAULT 0
	)

	--SELECT * FROM @sResult 
	--RETURN 

	INSERT INTO @sResult
	(
	    GroupType,
	    GroupSeqNo,
	    RecType,
	    RecSeqNo,
	    RecDesc
	)
	VALUES
	( 'GLOBAL',			1, 'PITCOUNT',			1,	N'全日戶口 + 在場' ),
	( 'GLOBAL',			1, 'CREDITAGENT',		2,	N'信貸戶口' ),
	( 'GLOBAL',			1, 'CASHCUST',			3,	N'現金戶口' ),
	( 'GLOBAL',			1, 'MTHEND',			4,	N'現金月結' ),
	( 'GLOBAL',			1, 'QUICKIOU',			5,	N'易加彩戶口' ),
	( 'GLOBAL',			1, 'CNYAGENT',			6,	N'人仔戶口' ),
	( 'GLOBAL',			1, 'OPERATEAGENT',		7,	N'營運戶口' ),
	( 'GLOBAL',			1, 'B_ROLLAGENT',		8,	N'B數戶口' ),
	( 'GLOBAL',			1, 'PROGRAMREFERRER',	9,	N'現金分享' ),

	( 'MACAU',			2, 'PITCOUNT',			1,	N'全日戶口 + 在場' ),
	( 'MACAU',			2, 'CREDITAGENT',		2,	N'信貸戶口' ),
	( 'MACAU',			2, 'CASHCUST',			3,	N'現金戶口' ),
	( 'MACAU',			2, 'MTHEND',			4,	N'現金月結' ),
	( 'MACAU',			2, 'QUICKIOU',			5,	N'易加彩戶口' ),
	( 'MACAU',			2, 'CNYAGENT',			6,	N'人仔戶口' ),
	( 'MACAU',			2, 'OPERATEAGENT',		7,	N'營運戶口' ),
	( 'MACAU',			2, 'B_ROLLAGENT',		8,	N'B數戶口' ),
	( 'MACAU',			2, 'PROGRAMREFERRER',	9,	N'現金分享' ),

	( 'PHILIPPINES',	3, 'PITCOUNT',			1,	N'全日戶口 + 在場' ),
	( 'PHILIPPINES',	3, 'CASHOTO',			9,	N'1配1' ),
	( 'PHILIPPINES',	3, 'CHIPDIS',			10, N'交易碼' ),
	( 'PHILIPPINES',	3, 'CREDITAGENT',		11, N'信貸戶口' ),
	( 'PHILIPPINES',	3, 'MTHEND',			12, N'現金月結' ),

	( 'VIETNAM',		4, 'PITCOUNT',			1,	N'全日戶口 + 在場' ),
	( 'VIETNAM',		4, 'A_ROLLING',			2,	N'A數' ),
	( 'VIETNAM',		4, 'B_ROLLING',			3,	N'B數' )


	-- Get 基本資料
	INSERT INTO #tmpPitList
	(
	    AgentCodeIn,
		PitTranRid,
	    CurrCode,
	    RecStatus,
	    RollTranNo,
	    ShowType,
	    PitLocation,
	    IsAgent,
	    IsGamblers,
	    IsShareGrp,
	    IsCashCust,
		IsMthEnd,
	    IsOperate,
	    CashShare,
	    Cash_OTO,
	    Quick_IOU,
	    Chip_DIS
	)
	SELECT 
		pt.AgentCodeIn,
		pt.RowID AS PitTranRid,
		pt.CurrCode,
		pt.RecStatus,
		pt.RollTranNo,		
		CASE WHEN ert.wShowType IN ('', 'BX') THEN 'A' ELSE 'B' END AS ShowType,
		mc.wLocation AS PitLocation,
		CASE WHEN ma.wAgentType = 'AGENT' THEN 'Y' ELSE 'N' END AS IsAgent,
		CASE WHEN ma.wAgentType <> 'AGENT' THEN 'Y' ELSE 'N' END AS IsGamblers,
		'N' AS IsShareGrp,
		Rollsmary.dbo.fnGetCashCustByAgent(pt.AgentCodeIn) AS IsCashCust,
		'N' AS IsMthEnd,
		CASE WHEN pt.OperateType = 'OP' THEN 'Y' ELSE 'N' END AS IsOperate,	
		CASE WHEN ISNULL(pc.ReferrerRID, 0) = 0 THEN 'N' ELSE 'Y' END AS CashShare,
		CASE WHEN ISNULL(p.CapitalType, '') = 'CASH_OTO' THEN 'Y' ELSE 'N' END AS Cash_OTO,
		CASE WHEN ISNULL(p.CapitalType, '') = 'QUICK_IOU' THEN 'Y' ELSE 'N' END AS Quick_IOU,
		'N' AS Chip_DIS
	FROM dbo.PitTran pt
	INNER JOIN Rollsmary.dbo.mCompany mc
		ON mc.wCompNo = pt.CompNo
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON pt.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON pt.RollTranNo = ert.wTranNo
	LEFT JOIN dbo.ProgramCentre pc
		ON ert.wProgramCentreRID = pc.RowID
	LEFT JOIN dbo.Program p
		ON pc.ProgramRID = p.RowID
	WHERE 
		(
			pt.RecStatus = 'A' 
			OR (pt.RecStatus = 'T' AND pt.CheckOutDT >= @sCurrDate))
		AND pt.RollTranNo <> ''
		--AND mc.wLocation = 'philippines'

	-- 殷東
	;WITH cteCapitalList AS (
		SELECT 
			mab.wAgentCodeIn,
			SUM(ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) AS CapitalAmt
		FROM #tmpPitList tpl
		INNER JOIN Rollsmary.dbo.mAgentBal mab
			ON mab.wAgentCodeIn = tpl.AgentCodeIn
		GROUP BY 
			mab.wAgentCodeIn
	),
	cteAgentList AS (
		SELECT 
			mal.wAgentCodeIn AS AgentCodeIn
		FROM cteCapitalList ccl
		INNER JOIN Rollsmary.dbo.mAgentLevel mal
			ON mal.wLvlAgentCodeIn = ccl.wAgentCodeIn
			AND mal.wExpireYearMth = ''
		WHERE 
			ccl.CapitalAmt > 0
	)
	UPDATE tpl
	SET 
		tpl.IsShareGrp = 'Y',
		tpl.IsAgent = 'N',
		tpl.IsGamblers = 'N'
	FROM #tmpPitList tpl
	INNER JOIN cteAgentList cal
		ON cal.AgentCodeIn = tpl.AgentCodeIn

	-- 交易碼 List
	;WITH cteRollingCentreList AS (
		SELECT 
			DISTINCT
			ercd.wBatchGuid,
			tpl.RollTranNo
		FROM Rollsmary.dbo.eRollingCentreDtl ercd
		INNER JOIN #tmpPitList tpl
			ON ercd.wRefNo = tpl.RollTranNo
			AND ercd.wType = 'ROLLING'
	), 
	cteChipDisList AS (
		SELECT 
			ercd.wBatchGuid
		FROM Rollsmary.dbo.eRollingCentreDtl ercd
		INNER JOIN cteRollingCentreList crc
			ON crc.wBatchGuid = ercd.wBatchGuid
		WHERE 
			ercd.wSourceType = 'CHIP_DIS'
	)
	UPDATE tpl
	SET
		tpl.Chip_DIS = 'Y'
	FROM #tmpPitList tpl
	INNER JOIN cteRollingCentreList crcl
		ON crcl.RollTranNo = tpl.RollTranNo
	INNER JOIN cteChipDisList ccdl
		ON ccdl.wBatchGuid = crcl.wBatchGuid


	-- 可月結
	;WITH cteMthEndList AS (
		SELECT 
			DISTINCT
			tpl.AgentCodeIn 
		FROM #tmpPitList tpl
		INNER JOIN Rollsmary.dbo.mAgentIdentity mai
			ON mai.wAgentCodeIn = tpl.AgentCodeIn
			AND mai.wType = 'CASHCUST_MTH'
		WHERE 
			mai.wValue = 'Y'
	)
	UPDATE tpl
	SET
		tpl.IsMthEnd = 'Y'
	FROM #tmpPitList tpl
	INNER JOIN cteMthEndList cmel
		ON cmel.AgentCodeIn = tpl.AgentCodeIn

	
	
	-- 計sms要既數
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'PITCOUNT' AS RecType,
		N'全日戶口 + 在場' AS RecDesc,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' THEN 1 ELSE 0 END), 0) AS CheckInCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'T' THEN 1 ELSE 0 END), 0) AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl

	
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'CREDITAGENT' AS RecType,
		N'信貸戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsCashCust = 'N' AND tpl.IsMthEnd = 'N'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'CASHCUST' AS RecType,
		N'現金戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsCashCust = 'Y' AND tpl.IsMthEnd = 'N'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'MTHEND' AS RecType,
		N'現金月結' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A'  AND tpl.IsMthEnd = 'Y'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'QUICKIOU' AS RecType,
		N'易加彩戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.Quick_IOU = 'Y'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'CNYAGENT' AS RecType,
		N'人仔戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.CurrCode = 'CNY'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'OPERATEAGENT' AS RecType,
		N'營運戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsOperate = 'Y'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'B_ROLLAGENT' AS RecType,
		N'B數戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.ShowType = 'B'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'GLOBAL' AS GroupType,
		'PROGRAMREFERRER' AS RecType,
		N'現金分享' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.CashShare = 'Y'


	-- 澳門
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'PITCOUNT' AS RecType,
		N'全日戶口 + 在場' AS RecDesc,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' THEN 1 ELSE 0 END), 0) AS CheckInCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'T' THEN 1 ELSE 0 END), 0) AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'macau'

	
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'CREDITAGENT' AS RecType,
		N'信貸戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsCashCust = 'N' AND tpl.IsMthEnd = 'N' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'CASHCUST' AS RecType,
		N'現金戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsCashCust = 'Y' AND tpl.IsMthEnd = 'N' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'MTHEND' AS RecType,
		N'現金月結' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A'  AND tpl.IsMthEnd = 'Y' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'QUICKIOU' AS RecType,
		N'易加彩戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.Quick_IOU = 'Y' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'CNYAGENT' AS RecType,
		N'人仔戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.CurrCode = 'CNY' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'OPERATEAGENT' AS RecType,
		N'營運戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.IsOperate = 'Y' AND tpl.PitLocation = 'macau'

	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'B_ROLLAGENT' AS RecType,
		N'B數戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.ShowType = 'B' AND tpl.PitLocation = 'macau'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'MACAU' AS GroupType,
		'PROGRAMREFERRER' AS RecType,
		N'現金分享' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.RecStatus = 'A' AND tpl.CashShare = 'Y' AND tpl.PitLocation = 'macau'


	-- 馬尼拉
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		'PITCOUNT' AS RecType,
		N'全日戶口 + 在場' AS RecDesc,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' THEN 1 ELSE 0 END), 0) AS CheckInCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'T' THEN 1 ELSE 0 END), 0) AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		tpl.CurrCode + '_ROLLING' AS RecType,
		tpl.CurrCode AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines' AND tpl.RecStatus = 'A'
	GROUP BY tpl.CurrCode
	ORDER BY tpl.CurrCode


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		'CASHOTO' AS RecType,
		N'1配1' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines' AND tpl.RecStatus = 'A' AND tpl.Cash_OTO = 'Y'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		'CHIPDIS' AS RecType,
		N'交易碼' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines' AND tpl.RecStatus = 'A' AND tpl.Chip_DIS = 'Y'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		'CREDITAGENT' AS RecType,
		N'信貸戶口' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines' AND tpl.RecStatus = 'A' AND tpl.IsCashCust = 'N' AND tpl.IsMthEnd = 'N'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'PHILIPPINES' AS GroupType,
		'MTHEND' AS RecType,
		N'現金月結' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'philippines' AND tpl.RecStatus = 'A' AND tpl.IsMthEnd = 'Y'



	-- 越南
	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'VIETNAM' AS GroupType,
		'PITCOUNT' AS RecType,
		N'全日戶口 + 在場' AS RecDesc,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' THEN 1 ELSE 0 END), 0) AS CheckInCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'T' THEN 1 ELSE 0 END), 0) AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.RecStatus = 'A' AND tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'vietnam'


	INSERT INTO #sTmpResult ( GroupType, RecType, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		'VIETNAM' AS GroupType,
		tpl.ShowType + '_ROLLING' AS RecType,
		tpl.ShowType + N'數' AS RecDesc,
		COUNT(tpl.PitTranRid) AS CheckInCount,
		0 AS CheckOutCount,
		ISNULL(SUM(CASE WHEN tpl.IsShareGrp = 'Y' THEN 1 ELSE 0 END), 0) AS ShareGrpCount,
		ISNULL(SUM(CASE WHEN tpl.IsAgent = 'Y' THEN 1 ELSE 0 END), 0) AS AgentCount,
		ISNULL(SUM(CASE WHEN tpl.IsGamblers = 'Y' THEN 1 ELSE 0 END), 0) AS GamblersCount
	FROM #tmpPitList tpl
	WHERE tpl.PitLocation = 'vietnam' AND tpl.RecStatus = 'A'
	GROUP BY tpl.ShowType


	--SELECT 
	--	sr.GroupType,
 --       sr.RecType,
 --       sr.RecDesc,
 --       sr.CheckInCount,
 --       sr.CheckOutCount,
 --       sr.ShareGrpCount,
 --       sr.AgentCount,
 --       sr.GamblersCount 
	--FROM #sTmpResult sr
	--SELECT * FROM #tmpPitList tpl

	-- 加返CurrCode set
	UPDATE sr
	SET 
		sr.CheckInCount = st.CheckInCount,
		sr.CheckOutCount = st.CheckOutCount,
		sr.ShareGrpCount = st.ShareGrpCount,
		sr.AgentCount = st.AgentCount,
		sr.GamblersCount = st.GamblersCount
	FROM @sResult sr
	INNER JOIN #sTmpResult st
		ON st.RecType = sr.RecType
		AND st.GroupType = sr.GroupType

	INSERT INTO @sResult ( GroupType, GroupSeqNo, RecType, RecSeqNo, RecDesc, CheckInCount, CheckOutCount, ShareGrpCount, AgentCount, GamblersCount )
	SELECT 
		tr.GroupType,
		3,
        tr.RecType,
		ROW_NUMBER() OVER (ORDER BY tr.RecType) + 1,
        REPLACE(tr.RecType, '_ROLLING', ''),
        tr.CheckInCount,
        tr.CheckOutCount,
        tr.ShareGrpCount,
        tr.AgentCount,
        tr.GamblersCount 
	FROM #sTmpResult tr
	WHERE 
		tr.GroupType = 'PHILIPPINES'
		AND tr.RecType LIKE '%_Rolling'


	SELECT 
		sr.GroupType,
        sr.GroupSeqNo,
        sr.RecType,
        sr.RecSeqNo,
        sr.RecDesc,
        sr.CheckInCount,
        sr.CheckOutCount,
        sr.ShareGrpCount,
        sr.AgentCount,
        sr.GamblersCount 
	FROM @sResult sr
	ORDER BY sr.GroupType, sr.RecSeqNo

	IF OBJECT_ID('tempdb..#tmpPitList') IS NOT NULL 
		DROP TABLE #tmpPitList

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
		DROP TABLE #sTmpResult

END
GO
