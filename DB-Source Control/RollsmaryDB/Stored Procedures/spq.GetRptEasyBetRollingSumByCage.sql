SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptEasyBetRollingSumByCage]
(
	/*
	EXEC [spq].[GetRptEasyBetRollingSumByCage] '','201703'
	*/
	@pAgentCodeIn 	AS 		varchar(14),
	@pYearMth		AS		varchar(6)
)
AS
BEGIN

	--/* FOR edmx */
/*
	Declare @rtnList table
    (
        wCageCName				nvarchar(30),
		wCurrCode				varchar(3),
		wCashRoll				numeric(18, 4) default 0,
		wCIOURoll				numeric(18, 4) default 0,
        wIOURoll				numeric(18, 4) default 0,
        wMCashRoll				numeric(18, 4) default 0,
		wCapitalRoll			numeric(18, 4) default 0,
		wMIRoll					numeric(18, 4) default 0,
		wRollSum				numeric(18, 4) default 0,
		wWinLossSum				numeric(18, 4) default 0,
		wCashRollBE				numeric(18, 4) default 0,
		wCIOURollBE				numeric(18, 4) default 0,
        wIOURollBE				numeric(18, 4) default 0,
        wMCashRollBE			numeric(18, 4) default 0,
		wCapitalRollBE			numeric(18, 4) default 0,
		wMIRollBE				numeric(18, 4) default 0,
		wRollSumBE				numeric(18, 4) default 0,
		wWinLossSumBE			numeric(18, 4) default 0
	);
	Select * from @rtnList

	return
--*/
	SET NOCOUNT ON
	Create table #mCashAgentList
	(
		wAgentCodeIn varchar(14)
	)

	--Hardcoded MCash Agent List
	INSERT INTO #mCashAgentList (wAgentCodeIn)
	SELECT DISTINCT ma.wAgentCodeIn
	FROM mAgent ma
	LEFT JOIN mAgent mua
		ON mua.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCode_Old IN (
			'ADDB3366', 'AA071', 'AA1000', 'AA10001', 'AA1090', 'AA11116', 'AA11688', 'AA133333', 'AA1446', 
			'AA1552', 'AA1558', 'AA1581', 'AA16688', 'AA1795', 'AA1807', 'AA18188', 'AA18888', 'AA2252', 
			'AA2257', 'AA2267', 'AA2282', 'AA2571', 'AA26366', 'AA2725', 'AA33399', 'AA3638', 'AA36666', 
			'AA39666', 'AA424', 'AA454', 'AA4884', 'AA533', 'AA5567', 'AA567', 'AA56789', 'AA632', 'AA777', 
			'AA84', 'AA8558', 'AA8768', 'AA8777', 'AA888888', 'AA9011', 'AA9990', 'AA999999', 'AAAAAC666', 
			'AAAAAH13799', 'AAAAAL5', 'AAAAAM1', 'AAAAAN111111', 'AAAAAW68731', 'AAAAAX176', 'AAAAAY1', 
			'AAAAG1', 'AAAAR5298', 'AAAAR533', 'AAAAR5558', 'AAAAY1', 'AAAR3987', 'AAZ1', 'ADD1', 'ADDB2', 
			'AJC1', 'AJCL13', 'AZ119', 'ELS618', 'EO1212', 'EO1458', 'EO3584', 'HH1177', 'HH1668', 'HH2', 
			'HH2001', 'HH6', 'HH8', 'HH8888', 'II18528', 'JJ1629', 'JJ2681', 'JJ3723', 'JJ38888', 'JJR38', 
			'JT126', 'JV2004', 'OA555', 'XBD1212', 'XBD1826', 'XBD2555', 'XX2082', 'XX2618', 'XX4700', 'XX5593', 
			'XX61111', 'XX61888', 'XX761122', 'XX80747', 'XX86870', 'XX89595', 'XX99108', 'XXF1', 'XXI268', 
			'XXQ75', 'XXT777', 'XXZ11', 'XXZ27', 'ZCD1', 'ZN1', 'ZNWWA18', 'ZZ10045', 'ZZ10092', 'ZZ10207', 
			'ZZ10400', 'ZZ24633', 'ZZ28223', 'ZZ40393', 'ZZ5262', 'ZZ599', 'ZZ70709', 'ZZ71616', 'ZZ76565', 
			'ZZ77226', 'ZZ8711', 'ZZ90585', 'ZZS8282', 'ZZZG1', 'ZZZI998', 'ZZZK9999', 'ZZZO1', 'ZZZT1', 'ZZZU9'
			, 'ZZZV8888', 'ZZZW888', 'ZZZZX10158', 'AA9938','AAAAAT5','AAAAAT5518'
			)
		OR mua.wAgentCode_Old = 'ZCD1'

	CREATE TABLE #excludeAgentList
	(
		wAgentCodeIn varchar(14)
	)
	INSERT INTO #excludeAgentList
	SELECT mst.wValue
	FROM dbo.mSysTable mst
	WHERE mst.wItemCode IN ('PROPS_CHIP_ACCT', 'EASYBET_B_STORE_CARD', 'EASYBET_STORE_CARD')

	CREATE TABLE #rollingSum
	(
		wTelebetTranRid BIGINT,
		wCurrCode VARCHAR(3),
		wCageCodeIn VARCHAR(14),
		wBPlayRefNo VARCHAR(15),
		wCashRoll numeric(18, 4) default 0,
		wCIOURoll numeric(18, 4) default 0,
		wIOURoll numeric(18, 4) default 0,
		wMCashRoll numeric(18, 4) default 0,
		wCapitalRoll numeric(18, 4) default 0,
		wMIRoll numeric(18, 4) default 0,
		wRollSum numeric(18, 4) default 0,
		wWinLossSum numeric(18, 4) default 0,
		wRatio numeric(18, 4) default 0
	)
	--------------------------------------------------------------------------------------------------------
	;WITH cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteRollTranDtl AS
	(
		SELECT RowID, wCurrCode, wCageCodeIn, wGuid, wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo FROM dbo.eRollTranDtl AS ertd
		UNION ALL
		SELECT RowID, wCurrCode, wCageCodeIn, wGuid, wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo FROM arch.vwRollTranDtl AS artd
	),
	cteRollTranDtlRatio AS
	(
		SELECT RowID, wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT RowID, wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS artdr
	), 
	cteAllTelebetTranDtl AS 
	(
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wGuid, wType FROM dbo.eTelebetTranDtl ettd
		UNION ALL
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wGuid, wType FROM arch.vwTelebetTranDtl attd
	),
	cteTelebetTranInfo_EasyBet AS( --OP#23086, 好e投轉碼月結報表加入上下數
		SELECT ettieb.wSessionID, ettieb.wType, ettieb.wWinLoss, ettieb.wYearMth, ettieb.wCageCodeIn FROM dbo.eTelebetTranInfo_EasyBet ettieb 
		UNION ALL
		SELECT vttieb.wSessionID, vttieb.wType, vttieb.wWinLoss, vttieb.wYearMth, vttieb.wCageCodeIn FROM arch.vwTelebetTranInfo_EasyBet vttieb
	),
	cteWinLoss_EasyBet AS(
		SELECT wleb.wSessionID, wleb.wCageCodeIn, SUM(wleb.wWinLoss) AS wWinLossSum 
		FROM cteTelebetTranInfo_EasyBet wleb
		WHERE wleb.wType = 'DAY_END_SETTLE' AND 
			  wleb.wYearMth = @pYearMth
		Group By wleb.wSessionID, wleb.wCageCodeIn
	)
	INSERT INTO #rollingSum
	SELECT 
		ttd.wTelebetTranRid,
		tt.wCurrCode,
		wleb.wCageCodeIn,
		ttd.wBPlayRefNo,
		ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'C' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
		ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
		ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'I' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
		ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') != '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMCashRoll,
		ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'S' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
		ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMIRoll,
		ISNULL(SUM(rtdr.wRollRatio),0) AS wRollSum,
		ISNULL(wleb.wWinLossSum,0) AS wWinLossSum,
		tt.wRatio
	FROM cteWinLoss_EasyBet wleb
	INNER JOIN cteAllTelebetTran tt ON wleb.wSessionID = tt.wSessionID
	INNER JOIN cteAllTelebetTranDtl ttd ON tt.RowID = ttd.wTelebetTranRid 
	LEFT JOIN cteRollTranDtl rtd ON rtd.wGuid = ttd.wGuid AND rtd.wCageCodeIn = wleb.wCageCodeIn AND (rtd.wYear + rtd.wMonth) = @pYearMth
	LEFT JOIN cteRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
	LEFT JOIN #mCashAgentList mcal ON mcal.wAgentCodeIn = tt.wAgentCodeIn
	LEFT JOIN #excludeAgentList eal ON eal.wAgentCodeIn = rtd.wAgentCodeIn
	WHERE (@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn)
	AND ttd.wType in ('Rolling','MTH_END_SETTLE')
	AND eal.wAgentCodeIn IS NULL
	Group by ttd.wTelebetTranRid, tt.wCurrCode, wleb.wCageCodeIn, ttd.wBPlayRefNo, ISNULL(wleb.wWinLossSum,0), tt.wRatio

	SELECT 
		ca.wCName AS wCageCName,
		rtd.wCurrCode,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wCashRoll ELSE 0 END),0) AS wCashRoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wCIOURoll ELSE 0 END),0) AS wCIOURoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wIOURoll ELSE 0 END),0) AS wIOURoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wMCashRoll ELSE 0 END),0) AS wMCashRoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wCapitalRoll ELSE 0 END),0) AS wCapitalRoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wMIRoll ELSE 0 END),0) AS wMIOURoll,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wRollSum ELSE 0 END),0) AS wRollSum,
		ISNULL(SUM(CASE WHEN rtd.wRatio = 0 AND ISNULL(rtd.wBPlayRefNo,'') = '' THEN  rtd.wWinLossSum ELSE 0 END),0) AS wWinLossSum,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wCashRoll ELSE 0 END),0) AS wCashRollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wCIOURoll ELSE 0 END),0) AS wCIOURollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wIOURoll ELSE 0 END),0) AS wIOURollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wMCashRoll ELSE 0 END),0) AS wMCashRollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wCapitalRoll ELSE 0 END),0) AS wCapitalRollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wMIRoll ELSE 0 END),0) AS wMIOURollBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wRollSum ELSE 0 END),0) AS wRollSumBE,
		ISNULL(SUM(CASE WHEN rtd.wRatio <> 0 OR ISNULL(rtd.wBPlayRefNo,'') <> '' THEN  rtd.wWinLossSum ELSE 0 END),0) AS wWinLossSumBE
	FROM #rollingSum rtd
	INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = rtd.wCageCodeIn
	Group By ca.wCName, rtd.wCurrCode
	Order by ca.wCName, rtd.wCurrCode
	--------------------------------------------------------------------------------------------------------  

	IF OBJECT_ID('tempdb..#mCashAgentList') IS NOT NULL
		DROP TABLE #mCashAgentList

	IF OBJECT_ID('tempdb..#excludeAgentList') IS NOT NULL
		DROP TABLE #excludeAgentList

	IF OBJECT_ID('tempdb..#rollingSum') IS NOT NULL
		DROP TABLE #rollingSum

END
GO
