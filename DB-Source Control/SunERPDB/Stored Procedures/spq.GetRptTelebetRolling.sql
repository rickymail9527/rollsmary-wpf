SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptTelebetRolling]
(
	/*
	版面: 報表->E城->E城轉碼月結報表
	Remark:參考RollsMary.spq.GetRptEasyBetRolling

	關聯: 修改時要 [spq].[GetRptTelebetRollingSumByCage]一齊改
	2019-04-18 Fix E城轉碼月結報表---轉碼明顯重複  修改取得轉碼的Table加上CageCodeIn的Join
	2019-04-25 Fix  E城轉碼月結報表---轉碼數不正確(因爲Join TelebetTranDtl(同一AdmissionID,CageCodeIn 有多條)時數據多了,取的是這兩個的Rolling dbo.TelebetTranDailySnapshot/dbo.TelebetTranDailySettlement  )

    EXEC      [spq].[GetRptTelebetRolling] '','201811',0
	*/
	@pAgentCodeIn 	AS 		VARCHAR(14),
	@pYearMth		AS		VARCHAR(6),  -- 年月 列：201602
	@pTelbTranVer   AS      INT          -- 0 所有 1 電投  2 好E投
)
AS
BEGIN
   SET NOCOUNT ON;
   SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
    /*  -- FOR edmx
	Declare @rtnList table
    (
	    TelbTranVerType         nvarchar(10),
		AdmissionID				bigint,
		TelbTranVerName         nvarchar(3),
		CurrCode				varchar(3),
		BPlayTranRefNo 		    varchar(15),
		BPlayRaito				numeric(18, 4) default 0,
		TelbCustomerID			varchar(30),
		CustCName				nvarchar(30),
        CageCName				nvarchar(30),
		WinLossSum			numeric(18, 4) default 0,
		TipsSum	   			numeric(18, 4) default 0,
		CashRoll				numeric(18, 4) default 0,
		CIOURoll				numeric(18, 4) default 0,
        IOURoll				    numeric(18, 4) default 0,
        MCashRoll				numeric(18, 4) default 0,
		CapitalRoll			    numeric(18, 4) default 0,
		MIRoll					numeric(18, 4) default 0,
		RollSum				    numeric(18, 4) default 0,
		SysStatus			    nvarchar(3),
		SettleCommission		numeric(18, 4) default 0,
		SettleInstantAgentCode	nvarchar(30)
	);
	Select * from @rtnList

	return
--*/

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
		AgentCodeDisplay NVARCHAR(30),
		SysStatus CHAR(1),
		WinLossSum NUMERIC(18, 4) DEFAULT 0,
		TipsSum NUMERIC(18, 4) DEFAULT 0
	)

	CREATE TABLE #settleInstantTranAgent
	(
		wAgentCode_Display NVARCHAR(30),
		wSessionID BIGINT
	)
	--------------------------------------------------------------------------------------------------------
	--Get 即出戶口 
	;WITH cteAgent AS
	(
		SELECT
			rt.wShowType,
			ama.wAgentCode_Display AS wAPlayAgentCode_Display,
			bma.wAgentCode_Display AS wBPlayAgentCode_Display, 
			rt.wTelbSessionID	
		FROM RollsMary.dbo.eSettleTranInstant esti
		INNER JOIN RollsMary.dbo.eRollTranDtl rtd ON rtd.wSettleInstantTranNo = esti.wSettleTranNo
		INNER JOIN RollsMary.dbo.eRollTran rt ON rt.wTranNo = rtd.wTranNo
		LEFT JOIN RollsMary.dbo.mAgent ama ON ama.wAgentCodeIn = esti.wToAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgent bma ON bma.wAgentCodeIn = esti.wToEasyBetAgentCodeIn
		WHERE ISNULL(rtd.wSettleInstantTranNo,'') != ''
			AND (@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn)
			AND (rtd.wYear + rtd.wMonth) = @pYearMth
			AND esti.wType = 'NORMAL'
	)
	INSERT INTO #settleInstantTranAgent( wAgentCode_Display, wSessionID )
	SELECT DISTINCT
		CASE WHEN (a.wShowType = 'E') THEN a.wAPlayAgentCode_Display ELSE CASE WHEN (a.wShowType = 'BE') THEN a.wBPlayAgentCode_Display ELSE '' END END AS wAgentCode_Display,
		a.wTelbSessionID
	FROM cteAgent a

	;WITH cteAllTelebetTran AS (
		SELECT RowID, AdmissionID, TelbTranVer, CrtTimestamp, CurrCode, SysStage, CustomerRID, CageCodeIn, AgentCodeIn, SysStatus, Ratio
		FROM dbo.TelebetTran AS ett WITH (nolock)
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
		--FROM dbo.TelebetTranDtl ettd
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
		SELECT AdmissionID, CageCodeIn, SUM(ISNULL(WinLoss,0)) AS WinLossSum,SUM(ISNULL(Tips,0)) AS TipsSum
		FROM dbo.TelebetTranDailySnapshot 
		WHERE (PitYear + PitMonth) = @pYearMth
		GROUP BY AdmissionID, CageCodeIn
	)
	INSERT INTO #rollingSum(AdmissionID, CurrCode, CageCodeIn, BPlayRefNo, CashRoll, CIOURoll, IOURoll, 
		                        MCashRoll, CapitalRoll,MIRoll, RollSum, AgentCodeDisplay, SysStatus, WinLossSum, TipsSum )
	SELECT 
		ttds.AdmissionID,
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
		sti.wAgentCode_Display AS AgentCodeDisplay,
		tt.SysStatus,
		ISNULL(ttds.WinLossSum,0) AS WinLossSum,
		ISNULL(ttds.TipsSum,0) AS TipsSum
	FROM cteTelebetTranDaily ttds 
	INNER JOIN cteAllTelebetTran tt 
		ON ttds.AdmissionID = tt.AdmissionID
	LEFT JOIN cteBPlayRefNo brn
		ON brn.AdmissionID = ttds.AdmissionID
	LEFT JOIN cteAllTelebetTranDtl ttd	
		ON tt.AdmissionID = ttd.AdmissionID AND  ttds.CageCodeIn = ttd.CageCodeIn 
		--2019-04-25 Fix  E城轉碼月結報表---轉碼數不正確(因爲Join TelebetTranDtl(同一AdmissionID,CageCodeIn 有多條)時數據多了
		--ON tt.AdmissionID = ttd.AdmissionID AND ttd.ActionType IN ('ROLLING','MTH_END_SETTLE')
	LEFT JOIN cteDailySettlement ds 
		ON ds.AdmissionID = ttds.AdmissionID AND ds.CageCodeIn = ttds.CageCodeIn --	2019-04-18 Fix E城轉碼月結報表---轉碼明顯重複  修改取得轉碼的Table加上CageCodeIn的Join
	LEFT JOIN #settleInstantTranAgent sti 
		ON sti.wSessionID = tt.AdmissionID
	LEFT JOIN #mCashAgentList mcal 
		ON mcal.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN #excludeAgentList eal 
		ON eal.wAgentCodeIn = tt.AgentCodeIn
	WHERE (@pAgentCodeIn = '' OR tt.AgentCodeIn = @pAgentCodeIn)
			AND eal.wAgentCodeIn IS NULL
			AND (ISNULL(@pTelbTranVer,0) = 0 OR tt.TelbTranVer = @pTelbTranVer)
	GROUP BY ttds.AdmissionID, tt.CurrCode, ttds.CageCodeIn, brn.RefNo, sti.wAgentCode_Display, tt.SysStatus, ISNULL(ttds.WinLossSum,0), ISNULL(ttds.TipsSum,0)
	
	;WITH cteAllTelebetTran AS (
		SELECT RowID, AdmissionID, TelbTranVer, CrtTimestamp, CurrCode, SysStage, CustomerRID, CageCodeIn, AgentCodeIn, SysStatus, Ratio
		FROM dbo.TelebetTran AS ett WITH (nolock)
	),cteTelebetTranDtlTFundIn AS 
	(
		SELECT AdmissionID 
		FROM dbo.TelebetTranDtl 
		WHERE ActionType = 'TRANSFER_FUND_IN' 
		  AND TelbTranVer = 1
		  AND SysStatus = 'C'
        GROUP BY AdmissionID
	),
	cteAllTelebetTranSettle AS
	(
		SELECT AdmissionID, SettleCommission, CageCodeIn, SettleCurrCode, SettleInstantTranNo, YearMth 
		FROM dbo.TelebetTranSettle 
	),
	cteMthEndBE AS
	(
		SELECT 
			tts.AdmissionID,
			tts.CageCodeIn,
			tts.SettleCurrCode,
			SUM(SettleCommission) AS SettleCommission
		FROM cteAllTelebetTranSettle tts
		INNER JOIN cteAllTelebetTran tt ON tt.AdmissionID = tts.AdmissionID
		INNER JOIN #rollingSum rs ON rs.AdmissionID = tt.AdmissionID AND rs.CageCodeIn = tts.CageCodeIn AND tts.SettleCurrCode = rs.CurrCode
		WHERE tts.YearMth = @pYearMth 
		GROUP BY tts.AdmissionID, tts.CageCodeIn, tts.SettleCurrCode
	),
	cteBPlaySettleCommision AS
	(
		SELECT bps.wRefNo, bps.wCompNo, bps.wSettleCurrCode, SUM(bps.wSettleCommission) AS wSettleCommission 
		FROM RollsMary.dbo.eBPlayTranSettle bps WITH (NOLOCK)
		WHERE bps.wRollTranYearMth = @pYearMth
			AND (@pAgentCodeIn = '' OR  bps.wAgentCodeIn = @pAgentCodeIn)
			AND bps.wSettleCommission > 0
			AND bps.wType = 'MTHCOMM_EB'
		GROUP BY bps.wRefNo, bps.wCompNo, bps.wSettleCurrCode
	)
	SELECT CASE WHEN (tt.TelbTranVer = 2 OR ttd.AdmissionID IS NOT NULL) THEN N'錢包' ELSE N'非錢包' END AS TelbTranVerType,
	       tt.AdmissionID,
		   CASE tt.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END AS TelbTranVerName,
		   rtd.CurrCode,
		   ISNULL(rtd.BPlayRefNo,'-') AS BPlayTranRefNo,
		   tt.Ratio AS BPlayRaito,
		   c.wTelbCustomerID AS TelbCustomerID,
		   c.wCustCName AS CustCName,
		   ca.wCName AS CageCName,
		   rtd.WinLossSum,
		   rtd.TipsSum,
		   rtd.CashRoll,
		   rtd.CIOURoll,
		   rtd.IOURoll,
		   rtd.MCashRoll,
		   rtd.CapitalRoll,
		   rtd.MIRoll,
		   rtd.RollSum,
		   CASE WHEN rtd.SysStatus = 'C' THEN N'已離場' ELSE N'已入場' END AS SysStatus,
		   ISNULL(bsc.wSettleCommission,tts.SettleCommission) AS SettleCommission,
		   rtd.AgentCodeDisplay AS SettleInstantAgentCode
	FROM #rollingSum rtd
	INNER JOIN cteAllTelebetTran tt ON rtd.AdmissionID = tt.AdmissionID 
	LEFT JOIN cteTelebetTranDtlTFundIn ttd ON ttd.AdmissionID = rtd.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer c ON c.RowID = tt.CustomerRid AND c.wIsTelbet = 'Y'
	INNER JOIN RollsMary.dbo.mCage ca ON ca.wCageCodeIn = rtd.CageCodeIn
	LEFT JOIN cteMthEndBE tts ON tts.AdmissionID = tt.AdmissionID AND tts.CageCodeIn = rtd.CageCodeIn AND tts.SettleCurrCode = rtd.CurrCode
	LEFT JOIN cteBPlaySettleCommision bsc ON bsc.wRefNo = rtd.BPlayRefNo AND bsc.wCompNo = ca.wCompNo AND bsc.wSettleCurrCode = rtd.CurrCode
	ORDER BY tt.AdmissionID, tt.SysStatus
	--------------------------------------------------------------------------------------------------------  

	IF OBJECT_ID('tempdb..#mCashAgentList') IS NOT NULL
		DROP TABLE #mCashAgentList

	IF OBJECT_ID('tempdb..#excludeAgentList') IS NOT NULL
		DROP TABLE #excludeAgentList

	IF OBJECT_ID('tempdb..#rollingSum') IS NOT NULL
		DROP TABLE #rollingSum
		
	IF OBJECT_ID('tempdb..#settleInstantTranAgent') IS NOT NULL
		DROP TABLE #settleInstantTranAgent	
		
END
GO
