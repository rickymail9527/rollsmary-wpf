SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptTelebetRollingSumByCage]
(
	/*
	 版面: 報表->E城->E城轉碼月結報表
	 
	 關聯: 修改時要 [spq].[GetRptTelebetRolling] 一齊改
	2019-04-18 Fix E城轉碼月結報表---轉碼明顯重複  修改取得轉碼的Table加上CageCodeIn的Join
	2019-04-25 Fix  E城轉碼月結報表---轉碼數不正確(因爲Join TelebetTranDtl(同一AdmissionID,CageCodeIn 有多條)時數據多了,取的是這兩個的Rolling dbo.TelebetTranDailySnapshot/dbo.TelebetTranDailySettlement  )


	 EXEC [spq].[GetRptTelebetRollingSumByCage]  '','201811',0


	*/
	@pAgentCodeIn 	AS 		VARCHAR(14),
	@pYearMth		AS		VARCHAR(6),
	@pTelbTranVer   AS      INT          -- 0 所有 1 電投  2 好E投   
)
AS
BEGIN

	--/* FOR edmx */
    /*
	Declare @rtnList table
    (
        CageCName				nvarchar(30),
		CurrCode				varchar(3),
		CashRoll				numeric(18, 4) default 0,
		CIOURoll				numeric(18, 4) default 0,
        IOURoll				    numeric(18, 4) default 0,
        MCashRoll				numeric(18, 4) default 0,
		CapitalRoll			    numeric(18, 4) default 0,
		MIRoll					numeric(18, 4) default 0,
		RollSum				    numeric(18, 4) default 0,
		WinLossSum   			numeric(18, 4) default 0,
		TipsSum	   			    numeric(18, 4) default 0,
		CashRollBE				numeric(18, 4) default 0,
		CIOURollBE				numeric(18, 4) default 0,
        IOURollBE				numeric(18, 4) default 0,
        MCashRollBE			    numeric(18, 4) default 0,
		CapitalRollBE			numeric(18, 4) default 0,
		MIRollBE				numeric(18, 4) default 0,
		RollSumBE				numeric(18, 4) default 0,
		WinLossSumBE   			numeric(18, 4) default 0,
		TipsSumBE	   			numeric(18, 4) default 0
	);
	Select * from @rtnList

	return
--*/
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	CREATE TABLE #mCashAgentList
	(
		wAgentCodeIn VARCHAR(14)
	)

	--Hardcoded MCash Agent List
	INSERT INTO #mCashAgentList (wAgentCodeIn)
	SELECT wValue AS wAgentCodeIn 
	FROM  RollsMary.dbo.mAgentCategory 
	WHERE wType = 'SPECIAL_M_ACC'
	--SELECT DISTINCT ma.wAgentCodeIn
	--FROM RollsMary.dbo.mAgent ma
	--LEFT JOIN RollsMary.dbo.mAgent mua
	--	ON mua.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	--WHERE ma.wAgentCode_Old IN (
	--		'ADDB3366', 'AA071', 'AA1000', 'AA10001', 'AA1090', 'AA11116', 'AA11688', 'AA133333', 'AA1446', 
	--		'AA1552', 'AA1558', 'AA1581', 'AA16688', 'AA1795', 'AA1807', 'AA18188', 'AA18888', 'AA2252', 
	--		'AA2257', 'AA2267', 'AA2282', 'AA2571', 'AA26366', 'AA2725', 'AA33399', 'AA3638', 'AA36666', 
	--		'AA39666', 'AA424', 'AA454', 'AA4884', 'AA533', 'AA5567', 'AA567', 'AA56789', 'AA632', 'AA777', 
	--		'AA84', 'AA8558', 'AA8768', 'AA8777', 'AA888888', 'AA9011', 'AA9990', 'AA999999', 'AAAAAC666', 
	--		'AAAAAH13799', 'AAAAAL5', 'AAAAAM1', 'AAAAAN111111', 'AAAAAW68731', 'AAAAAX176', 'AAAAAY1', 
	--		'AAAAG1', 'AAAAR5298', 'AAAAR533', 'AAAAR5558', 'AAAAY1', 'AAAR3987', 'AAZ1', 'ADD1', 'ADDB2', 
	--		'AJC1', 'AJCL13', 'AZ119', 'ELS618', 'EO1212', 'EO1458', 'EO3584', 'HH1177', 'HH1668', 'HH2', 
	--		'HH2001', 'HH6', 'HH8', 'HH8888', 'II18528', 'JJ1629', 'JJ2681', 'JJ3723', 'JJ38888', 'JJR38', 
	--		'JT126', 'JV2004', 'OA555', 'XBD1212', 'XBD1826', 'XBD2555', 'XX2082', 'XX2618', 'XX4700', 'XX5593', 
	--		'XX61111', 'XX61888', 'XX761122', 'XX80747', 'XX86870', 'XX89595', 'XX99108', 'XXF1', 'XXI268', 
	--		'XXQ75', 'XXT777', 'XXZ11', 'XXZ27', 'ZCD1', 'ZN1', 'ZNWWA18', 'ZZ10045', 'ZZ10092', 'ZZ10207', 
	--		'ZZ10400', 'ZZ24633', 'ZZ28223', 'ZZ40393', 'ZZ5262', 'ZZ599', 'ZZ70709', 'ZZ71616', 'ZZ76565', 
	--		'ZZ77226', 'ZZ8711', 'ZZ90585', 'ZZS8282', 'ZZZG1', 'ZZZI998', 'ZZZK9999', 'ZZZO1', 'ZZZT1', 'ZZZU9'
	--		, 'ZZZV8888', 'ZZZW888', 'ZZZZX10158', 'AA9938','AAAAAT5','AAAAAT5518'
	--		)
	--	OR mua.wAgentCode_Old = 'ZCD1'

	CREATE TABLE #excludeAgentList
	(
		wAgentCodeIn VARCHAR(14)
	)
	INSERT INTO #excludeAgentList
	SELECT mst.wValue
	FROM RollsMary.dbo.mSysTable mst
	WHERE mst.wItemCode IN ('PROPS_CHIP_ACCT', 'EASYBET_B_STORE_CARD', 'EASYBET_STORE_CARD')

	CREATE TABLE #rollingSum
	(
		AdmissionID BIGINT,
		CurrCode VARCHAR(3),
		CageCodeIn VARCHAR(14),
		BPlayRefNo VARCHAR(15),
		CashRoll NUMERIC(18, 4) DEFAULT 0,
		CIOURoll NUMERIC(18, 4) DEFAULT 0,
		IOURoll NUMERIC(18, 4) DEFAULT 0,
		MCashRoll NUMERIC(18, 4) DEFAULT 0,
		CapitalRoll NUMERIC(18, 4) DEFAULT 0,
		MIRoll NUMERIC(18, 4) DEFAULT 0,
		RollSum NUMERIC(18, 4) DEFAULT 0,
		WinLossSum NUMERIC(18, 4) DEFAULT 0,
		TipsSum NUMERIC(18, 4) DEFAULT 0,
		Ratio NUMERIC(18, 4) DEFAULT 0
	)
	--------------------------------------------------------------------------------------------------------
	;WITH cteAllTelebetTran AS (
		SELECT RowID, AdmissionID, TelbTranVer, CrtTimestamp, CurrCode, SysStage, CustomerRID, CageCodeIn, AgentCodeIn, SysStatus, Ratio
		FROM dbo.TelebetTran WITH (NOLOCK)
	), cteDailySettlement AS 
	(
		SELECT AdmissionID, CompNo, CageCodeIn, CrtTimestamp, PitDate, PitYear, PitMonth, Rolling, RollingC, RollingS, RollingI, RollingCI, RollingMI 
		FROM [dbo].[TelebetTranDailySettlement]
		WHERE (PitYear + PitMonth) = @pYearMth
	), 
	cteAllTelebetTranDtl AS 
	(
		--2019-04-25 Fix  E城轉碼月結報表---轉碼數不正確(因爲Join TelebetTranDtl(同一AdmissionID,CageCodeIn 有多條)時數據多了
		--SELECT RowID, AdmissionID, UUID, ActionType 
		--FROM dbo.TelebetTranDtl
		SELECT  AdmissionID,  CageCodeIn
		FROM dbo.TelebetTranDtl ettd
		WHERE ettd.ActionType IN ('ROLLING','MTH_END_SETTLE') 
		GROUP BY AdmissionID,  CageCodeIn
	),
	cteBPlayRefNo AS
	(
		SELECT RowID, AdmissionID, PlayType, RefNo 
		FROM dbo.TelebetTranPlayTypeInfo 
		WHERE PlayType = 'BPLAY'
	),
	cteTelebetTranDaily AS( 
	    SELECT AdmissionID, CageCodeIn, SUM(ISNULL(WinLoss,0)) AS WinLossSum, SUM(ISNULL(Tips,0)) AS TipsSum
		FROM dbo.TelebetTranDailySnapshot 
		WHERE (PitYear + PitMonth) = @pYearMth
		GROUP BY AdmissionID, CageCodeIn
    )
	INSERT INTO #rollingSum
	SELECT 
		ttd.AdmissionID,
		tt.CurrCode,
		ttds.CageCodeIn,
		brn.RefNo AS BPlayRefNo,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') = '' THEN ds.RollingC ELSE 0 END),0) AS CashRoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') = '' THEN ds.RollingCI ELSE 0 END),0) AS CIOURoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') = '' THEN ds.RollingI ELSE 0 END),0) AS IOURoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '')!= '' THEN ds.Rolling ELSE 0 END),0) AS MCashRoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') = '' THEN ds.RollingS ELSE 0 END),0) AS CapitalRoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') = '' THEN ds.RollingMI ELSE 0 END),0) AS MIRoll,
		ISNULL(SUM(ds.Rolling),0) AS RollSum,
		ISNULL(ttds.WinLossSum,0) AS WinLossSum,
		ISNULL(ttds.TipsSum,0) AS TipsSum,
		tt.Ratio
	FROM cteTelebetTranDaily ttds
	INNER JOIN cteAllTelebetTran tt ON ttds.AdmissionID = tt.AdmissionID
	LEFT JOIN cteAllTelebetTranDtl ttd 
	ON tt.AdmissionID = ttd.AdmissionID AND  ttds.CageCodeIn = ttd.CageCodeIn 
		--2019-04-25 Fix  E城轉碼月結報表---轉碼數不正確(因爲Join TelebetTranDtl(同一AdmissionID,CageCodeIn 有多條)時數據多了
		--ON tt.AdmissionID = ttd.AdmissionID AND ttd.ActionType IN ('ROLLING','MTH_END_SETTLE')
	LEFT JOIN cteDailySettlement ds ON ds.AdmissionID = ttds.AdmissionID AND ds.CageCodeIn = ttds.CageCodeIn  --2019-04-18 Fix E城轉碼月結報表---轉碼明顯重複  修改取得轉碼的Table加上CageCodeIn的Join
	LEFT JOIN cteBPlayRefNo brn ON brn.AdmissionID = ttds.AdmissionID
	LEFT JOIN #mCashAgentList mcal ON mcal.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN #excludeAgentList eal ON eal.wAgentCodeIn = tt.AgentCodeIn
	WHERE (@pAgentCodeIn = '' OR tt.AgentCodeIn = @pAgentCodeIn)
		AND eal.wAgentCodeIn IS NULL
		AND (ISNULL(@pTelbTranVer,0) = 0 OR tt.TelbTranVer = @pTelbTranVer)
	GROUP BY ttd.AdmissionID, tt.CurrCode, ttds.CageCodeIn,brn.RefNo, ISNULL(ttds.WinLossSum,0), ISNULL(ttds.TipsSum,0), tt.Ratio

	SELECT 
		ca.wCName AS CageCName,
		rtd.CurrCode,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.CashRoll ELSE 0 END),0) AS CashRoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.CIOURoll ELSE 0 END),0) AS CIOURoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.IOURoll ELSE 0 END),0) AS IOURoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.MCashRoll ELSE 0 END),0) AS MCashRoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.CapitalRoll ELSE 0 END),0) AS CapitalRoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.MIRoll ELSE 0 END),0) AS MIOURoll,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.RollSum ELSE 0 END),0) AS RollSum,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.WinLossSum ELSE 0 END),0) AS WinLossSum,
		ISNULL(SUM(CASE WHEN rtd.Ratio = 0 AND ISNULL(rtd.BPlayRefNo,'') = '' THEN  rtd.TipsSum ELSE 0 END),0) AS TipsSum,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.CashRoll ELSE 0 END),0) AS CashRollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.CIOURoll ELSE 0 END),0) AS CIOURollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.IOURoll ELSE 0 END),0) AS IOURollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.MCashRoll ELSE 0 END),0) AS MCashRollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.CapitalRoll ELSE 0 END),0) AS CapitalRollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.MIRoll ELSE 0 END),0) AS MIOURollBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 OR ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.RollSum ELSE 0 END),0) AS RollSumBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 AND ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.WinLossSum ELSE 0 END),0) AS WinLossSumBE,
		ISNULL(SUM(CASE WHEN rtd.Ratio <> 0 AND ISNULL(rtd.BPlayRefNo,'') <> '' THEN  rtd.TipsSum ELSE 0 END),0) AS TipsSumBE
	FROM #rollingSum rtd
	INNER JOIN RollsMary.dbo.mCage ca ON ca.wCageCodeIn = rtd.CageCodeIn
	GROUP BY ca.wCName, rtd.CurrCode
	ORDER BY ca.wCName, rtd.CurrCode
	--------------------------------------------------------------------------------------------------------  

	IF OBJECT_ID('tempdb..#mCashAgentList') IS NOT NULL
		DROP TABLE #mCashAgentList

	IF OBJECT_ID('tempdb..#excludeAgentList') IS NOT NULL
		DROP TABLE #excludeAgentList

	IF OBJECT_ID('tempdb..#rollingSum') IS NOT NULL
		DROP TABLE #rollingSum

END
GO
