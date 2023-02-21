SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptEasyBetRolling]
(
	/*
	EXEC [spq].[GetRptEasyBetRolling] '','201802'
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
		wSessionID				bigint,
		wCurrCode				varchar(3),
		wBPlayTranRefNo 		varchar(15),
		wBplayRaito				numeric(18, 4) default 0,
		wTelbCustomerID			varchar(30),
		wCustCName				nvarchar(30),
        wCageCName				nvarchar(30),
		wCashRoll				numeric(18, 4) default 0,
		wCIOURoll				numeric(18, 4) default 0,
        wIOURoll				numeric(18, 4) default 0,
        wMCashRoll				numeric(18, 4) default 0,
		wCapitalRoll			numeric(18, 4) default 0,
		wMIRoll					numeric(18, 4) default 0,
		wRollSum				numeric(18, 4) default 0,
		wStatus					nvarchar(3),
		wSettleCommission		numeric(18, 4) default 0,
		wSettleInstantAgentCode	nvarchar(30),
		wWinLossSum				numeric(18, 4) default 0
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
		wAgentCode_Display NVARCHAR(30),
		wStatus CHAR(1),
		wWinLossSum numeric(18, 4) default 0,
	)

	CREATE TABLE #settleInstantTranAgent
	(
		wAgentCode_Display NVARCHAR(30),
		wSessionID BIGINT
	)
	--------------------------------------------------------------------------------------------------------
	--Old Flow
	IF @pYearMth <= '201712' BEGIN
		--A數
		;WITH cteBPlayLst AS (
			SELECT
				DISTINCT 
				ett.wSessionID
			FROM dbo.eTelebetTranDtl ettd		
			INNER JOIN dbo.eTelebetTran ett
				ON ettd.wTelebetTranRid = ett.RowID
			Where ettd.wBPlayRefNo = ''
		),
		cteRolling AS (
			SELECT ma.wAgentCode_Old, ertd.wAgentCodeIn, ert.wCompNo, ertdr.wRollInput AS wRolling, ertd.wSettleInstantTranNo, cb.wSessionID
			FROM cteBPlayLst cb
			INNER JOIN dbo.eRollTran ert
				ON cb.wSessionID = ert.wTelbSessionID
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = ertd.wAgentCodeIn
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID
			WHERE 
				ertd.wSettleInstantTranNo != ''
				AND ertdr.wRollTypeCode IN ('C', 'MI')
				AND ertdr.wRollInput <> 0
				AND ertd.wYear + ertd.wMonth = @pYearMth
				AND ert.wShowType = 'E'
		),
		cteinstLst AS (
			SELECT 		
				DISTINCT
				ma.wAgentCode_Old, ertd.wAgentCodeIn, ertd.wCompNo, ertd.wRolling, ertd.wSettleInstantTranNo, cr.wSessionID
			FROM cteRolling cr
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wCompNo = cr.wCompNo
				AND ertd.wSettleInstantTranNo = cr.wSettleInstantTranNo
				AND ertd.wAgentCodeIn <> cr.wAgentCodeIn			
				AND (cr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = ertd.wAgentCodeIn
			WHERE 
				cr.wRolling + ertd.wRolling = 0
				AND ertd.wYear + ertd.wMonth = @pYearMth
		)
		INSERT INTO #settleInstantTranAgent	( wAgentCode_Display, wSessionID )
		SELECT ma.wAgentCode_Display, cr.wSessionID
		FROM dbo.eChipTran ect
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ect.wAgentCodeIn
		INNER JOIN cteinstLst cr
			ON cr.wSettleInstantTranNo = ect.wSettleInstantTranNo
			AND cr.wAgentCodeIn = ect.wAgentCodeIn
			AND cr.wCompNo = ect.wCompNo
		WHERE ect.wPrtPage = 1
		GROUP BY ma.wAgentCode_Display, cr.wSessionID


		--BE數 舊Flow
		SELECT DISTINCT 
			bps.RowID, bps.wCompNo, ebptd.wAgentCodeIn, bps.wRefNo, ett.wSessionID, bps.wCommRate*100 AS wCommRate, bps.wSettleCommission, bps.wSettleInstantTranNo
		INTO #sBPlayLst
		FROM eBPlayTranSettle bps WITH (NOLOCK)
		INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
			ON ebpt.wRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
			ON ebptd.wBPlayTranRID = ebpt.RowID
			AND ebptd.wSeqNo = 1
		INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)
			ON ettd.wBPlayRefNo = bps.wRefNo
		INNER JOIN dbo.eTelebetTran ett WITH (NOLOCK)
			ON ettd.wTelebetTranRid = ett.RowID
		Where bps.wRollTranYearMth = @pYearMth
			AND (@pAgentCodeIn = '' OR  bps.wAgentCodeIn = @pAgentCodeIn)
			And isnull(bps.wSettleInstantTranNo,'') <> ''
			AND bps.wType = 'MTHCOMM_EB'		
			And isnull(ebptd.wCapitalType,'') In ('C','CM')	
			AND bps.wSettleCommission > 0
		;WITH cteIntNo AS (
			SELECT DISTINCT sbpl.wSettleInstantTranNo, sbpl.wCompNo FROM #sBPlayLst sbpl 	
		)	
		SELECT 
			ert.wTelbSessionID, ertd.wAgentCodeIn, ertd.wCompNo, ert.wChipCode, ert.wCurrCode, ertdr.wRollTypeCode, ertdr.wRollRatio AS wRolling, ertd.wSettleInstantTranNo
		INTO #sRollLst
		FROM cteIntNo cb
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON cb.wSettleInstantTranNo = ertd.wSettleInstantTranNo
			AND ertd.wCompNo = cb.wCompNo
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON ert.wTranNo = ertd.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr WITH (NOLOCK)
			ON ertdr.wReferRID = ertd.RowID
		WHERE 
			ertd.wYear + ertd.wMonth = @pYearMth
			AND ertdr.wRollRatio <> 0
			AND ertd.wRemark LIKE N'%好E投%'

		;WITH cteRolling AS (
			SELECT srl.*, sbpl.wCommRate, sbpl.wSettleCommission FROM #sRollLst srl
			INNER JOIN #sBPlayLst sbpl
				ON sbpl.wCompNo = srl.wCompNo
				AND sbpl.wSettleInstantTranNo = srl.wSettleInstantTranNo
				AND sbpl.wSessionID = srl.wTelbSessionID
		),
		cteInstantRolling AS (
			SELECT 
				ert.*, cr.wCommRate, cr.wSettleCommission
			FROM #sRollLst ert
			INNER JOIN cteRolling cr 
				ON cr.wSettleInstantTranNo = ert.wSettleInstantTranNo
				AND cr.wCompNo = ert.wCompNo
			WHERE 
				ert.wRolling * -1 = cr.wRolling
				AND ert.wTelbSessionID = 9999999999
		)
		INSERT INTO #settleInstantTranAgent	( wAgentCode_Display, wSessionID )
		SELECT DISTINCT ma.wAgentCode_Display, cr.wTelbSessionID
		FROM cteInstantRolling cr
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = cr.wAgentCodeIn
	

		--BE數 新Flow
		;WITH cteTeb AS (
			SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission, e.wSettleInstantTranNo
			FROM eTelebetTranSettle e
			WHERE 
				e.wYearMth = @pYearMth
				AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
				AND ISNULL(e.wSettleInstantTranNo, '') <> ''
				AND e.wRollTypeCode IN ('C', 'MI')
				AND e.wSettleCommission <> 0
		),
		cteRolling AS (
			SELECT 
				ertd.wAgentCodeIn, cb.wCompNo, ertdr.wRollTypeCode, SUM(ertdr.wRollRatio) AS wRolling, cb.wCommRate, ertd.wSettleInstantTranNo, ert.wCurrCode, SUM(cb.wSettleCommission) AS wSettleCommission, cb.wSessionID
			FROM cteTeb cb
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
				ON cb.wSessionID = ert.wTelbSessionID
				AND ert.wCompNo = cb.wCompNo
			INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
				ON ertd.wTranNo = ert.wTranNo
				AND ertd.wSettleInstantTranNo = cb.wSettleInstantTranNo
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID
			WHERE 
				ertd.wYear + ertd.wMonth = @pYearMth
				AND ertd.wAgentCodeIn <> cb.wAgentCodeIn
				AND ertdr.wRollRatio <> 0
			GROUP BY
				ertd.wAgentCodeIn, cb.wCompNo, ertdr.wRollTypeCode, cb.wCommRate, ertd.wSettleInstantTranNo, ert.wCurrCode, cb.wSessionID
		)
		INSERT INTO #settleInstantTranAgent	( wAgentCode_Display, wSessionID )
		SELECT DISTINCT ma.wAgentCode_Display, cr.wSessionID
		FROM cteRolling cr
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = cr.wAgentCodeIn


		;With cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM arch.vwTelebetTran AS vtt WITH (nolock)
		), cteRollTranDtl AS
		(
			SELECT RowID, wCurrCode, wCageCodeIn, wGuid, wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo, ertd.wTranNo FROM dbo.eRollTranDtl AS ertd
			UNION ALL
			SELECT RowID, wCurrCode, wCageCodeIn, wGuid, wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo, artd.wTranNo FROM arch.vwRollTranDtl AS artd
		),
		cteRollTran AS (
			SELECT ert.wTranNo, ert.wTelbSessionID FROM dbo.eRollTran ert
			UNION ALL
			SELECT vrt.wTranNo, vrt.wTelbSessionID FROM arch.vwRollTran vrt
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
		cteBPlayRefNo AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wBPlayRefNo FROM cteAllTelebetTranDtl ttd
			WHERE 
				ttd.wType = 'FUND_IN'
			Group By ttd.wTelebetTranRid, ttd.wBPlayRefNo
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
				( wTelebetTranRid, wCurrCode, wCageCodeIn, wBPlayRefNo, wCashRoll, wCIOURoll, wIOURoll, wMCashRoll, wCapitalRoll,
					wMIRoll, wRollSum, wAgentCode_Display, wStatus, wWinLossSum )
		SELECT 
			ttd.wTelebetTranRid,
			tt.wCurrCode,
			wleb.wCageCodeIn,
			brn.wBPlayRefNo,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'C' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'I' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') != '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMCashRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'S' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMIRoll,
			ISNULL(SUM(rtdr.wRollRatio),0) AS wRollSum,
			sti.wAgentCode_Display,
			--(CASE WHEN RIGHT(ttd.wGuid, 3) = 'TRT' THEN 'C' ELSE 'A' END) AS wStatus, --改為用tt.wStatus去判斷
			tt.wStatus, 
			ISNULL(wleb.wWinLossSum,0) AS wWinLossSum --OP#23086, 好e投轉碼月結報表加入上下數, 因為有重複的wSessionID，所以用Max
		FROM cteWinLoss_EasyBet wleb
		INNER JOIN cteAllTelebetTran tt 
			ON wleb.wSessionID = tt.wSessionID
		INNER JOIN cteAllTelebetTranDtl ttd	
			ON tt.RowID = ttd.wTelebetTranRid
		LEFT JOIN cteRollTranDtl rtd 
			ON rtd.wGuid = ttd.wGuid AND rtd.wCageCodeIn = wleb.wCageCodeIn AND (rtd.wYear + rtd.wMonth) = @pYearMth
		LEFT JOIN cteRollTranDtlRatio rtdr 
			ON rtd.RowID = rtdr.wReferRID
		LEFT JOIN cteBPlayRefNo brn
			ON brn.wTelebetTranRid = ttd.wTelebetTranRid
		LEFT JOIN #settleInstantTranAgent sti 
			ON sti.wSessionID = tt.wSessionID
		LEFT JOIN #mCashAgentList mcal 
			ON mcal.wAgentCodeIn = tt.wAgentCodeIn
		LEFT JOIN #excludeAgentList eal 
			ON eal.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			(@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn)
			AND ttd.wType in ('Rolling','MTH_END_SETTLE')
			AND eal.wAgentCodeIn IS NULL
		Group by 
			ttd.wTelebetTranRid, 
			tt.wCurrCode, 
			wleb.wCageCodeIn, 
			brn.wBPlayRefNo, 
			sti.wAgentCode_Display, 
			--CASE WHEN RIGHT(ttd.wGuid, 3) = 'TRT' THEN 'C' ELSE 'A' END
			tt.wStatus, --改為用tt.wStatus去判斷
			ISNULL(wleb.wWinLossSum,0)

	END

	--New Flow
	IF @pYearMth > '201712' BEGIN
		--Get 即出戶口 By New Flow
		;WITH cteAgent AS
		(
			SELECT
				rt.wShowType,
				ama.wAgentCode_Display AS wAPlayAgentCode_Display,
				bma.wAgentCode_Display AS wBPlayAgentCode_Display, 
				rt.wTelbSessionID	
			FROM	eSettleTranInstant esti
			INNER JOIN dbo.eRollTranDtl rtd ON rtd.wSettleInstantTranNo = esti.wSettleTranNo
			INNER JOIN dbo.eRollTran rt ON rt.wTranNo = rtd.wTranNo
			LEFT JOIN dbo.mAgent ama ON ama.wAgentCodeIn = esti.wToAgentCodeIn
			LEFT JOIN dbo.mAgent bma ON bma.wAgentCodeIn = esti.wToEasyBetAgentCodeIn
			WHERE ISNULL(rtd.wSettleInstantTranNo,'') != ''
			AND (@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn)
			AND (rtd.wYear + rtd.wMonth) = @pYearMth
			AND esti.wType = 'NORMAL'
		)
		INSERT INTO #settleInstantTranAgent
		        ( wAgentCode_Display, wSessionID )
		SELECT DISTINCT
			CASE WHEN (a.wShowType = 'E') THEN a.wAPlayAgentCode_Display ELSE CASE WHEN (a.wShowType = 'BE') THEN a.wBPlayAgentCode_Display ELSE '' END END AS wAgentCode_Display,
			a.wTelbSessionID
		FROM cteAgent a

		;With cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM arch.vwTelebetTran AS vtt WITH (nolock)
		),  cteRollTranDtl AS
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
		cteBPlayRefNo AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wBPlayRefNo FROM cteAllTelebetTranDtl ttd
			WHERE 
				ttd.wType = 'FUND_IN'
			Group By ttd.wTelebetTranRid, ttd.wBPlayRefNo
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
				( wTelebetTranRid, wCurrCode, wCageCodeIn, wBPlayRefNo, wCashRoll, wCIOURoll, wIOURoll, wMCashRoll, wCapitalRoll,
					wMIRoll, wRollSum, wAgentCode_Display, wStatus, wWinLossSum )
		SELECT 
			ttd.wTelebetTranRid,
			tt.wCurrCode,
			wleb.wCageCodeIn,
			brn.wBPlayRefNo,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'C' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'I' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') != '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMCashRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'S' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN rtdr.wRollRatio ELSE 0 END),0) AS wMIRoll,
			ISNULL(SUM(rtdr.wRollRatio),0) AS wRollSum,
			sti.wAgentCode_Display,
			--(CASE WHEN RIGHT(ttd.wGuid, 3) = 'TRT' THEN 'C' ELSE 'A' END) AS wStatus, --改為用tt.wStatus去判斷
			tt.wStatus,
			ISNULL(wleb.wWinLossSum,0) AS wWinLossSum --OP#23086, 好e投轉碼月結報表加入上下數, 因為有重複的wSessionID，所以用Max
		FROM cteWinLoss_EasyBet wleb 
		INNER JOIN cteAllTelebetTran tt 
			ON wleb.wSessionID = tt.wSessionID
		INNER JOIN cteAllTelebetTranDtl ttd	
			ON tt.RowID = ttd.wTelebetTranRid
		LEFT JOIN cteRollTranDtl rtd 
			ON rtd.wGuid = ttd.wGuid AND rtd.wCageCodeIn = wleb.wCageCodeIn AND (rtd.wYear + rtd.wMonth) = @pYearMth
		LEFT JOIN cteRollTranDtlRatio rtdr 
			ON rtd.RowID = rtdr.wReferRID
		LEFT JOIN cteBPlayRefNo brn
			ON brn.wTelebetTranRid = ttd.wTelebetTranRid
		LEFT JOIN #settleInstantTranAgent sti 
			ON sti.wSessionID = tt.wSessionID
		LEFT JOIN #mCashAgentList mcal 
			ON mcal.wAgentCodeIn = tt.wAgentCodeIn
		LEFT JOIN #excludeAgentList eal 
			ON eal.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			(@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn)
			AND ttd.wType in ('Rolling','MTH_END_SETTLE')
			AND eal.wAgentCodeIn IS NULL
		Group by ttd.wTelebetTranRid, tt.wCurrCode, wleb.wCageCodeIn, brn.wBPlayRefNo, sti.wAgentCode_Display, tt.wStatus, ISNULL(wleb.wWinLossSum,0)
	END
	
	;WITH cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteAllTelebetTranSettle AS
	(
		SELECT RowID, wSessionID, wSettleCommission, wCageCodeIn, wSettleCurrCode, wSettleInstantTranNo, etts.wYearMth FROM dbo.eTelebetTranSettle etts
		UNION
		SELECT RowID, wSessionID, wSettleCommission, wCageCodeIn, wSettleCurrCode, wSettleInstantTranNo, atts.wYearMth FROM arch.vwTelebetTranSettle atts
	),
	cteMthEndBE AS
	(
		SELECT 
			tts.wSessionID,
			tts.wCageCodeIn,
			tts.wSettleCurrCode,
			SUM(wSettleCommission) AS wSettleCommission
		FROM cteAllTelebetTranSettle tts
		INNER JOIN cteAllTelebetTran tt ON tt.wSessionID = tts.wSessionID
		INNER JOIN #rollingSum rs ON rs.wTelebetTranRid = tt.RowID AND rs.wCageCodeIn = tts.wCageCodeIn AND tts.wSettleCurrCode = rs.wCurrCode
		WHERE tts.wYearMth = @pYearMth 
		Group by tts.wSessionID, tts.wCageCodeIn, tts.wSettleCurrCode
	),
	cteAllBPlayTran AS
	(
		SELECT wRefNo, RowID FROM dbo.eBPlayTran AS ebpt
		UNION ALL
		SELECT wRefNo, RowID FROM arch.vwBPlayTran AS vbpt
	), 
	cteAllBPlayTranAgent AS (
		 SELECT wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
		 UNION ALL
		 SELECT wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
	),
	cteBPlayRatio AS
	(
		SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
		cteAllBPlayTranAgent bpta
		GROUP BY bpta.wBPlayTranRID
	),
	cteBPlaySettleCommision AS
	(
		SELECT bps.wRefNo, bps.wCompNo, bps.wSettleCurrCode, SUM(bps.wSettleCommission) AS wSettleCommission FROM eBPlayTranSettle bps WITH (NOLOCK)
		where bps.wRollTranYearMth = @pYearMth
			AND (@pAgentCodeIn = '' OR  bps.wAgentCodeIn = @pAgentCodeIn)
			AND bps.wSettleCommission > 0
			AND bps.wType = 'MTHCOMM_EB'
		GROUP BY bps.wRefNo, bps.wCompNo, bps.wSettleCurrCode
	)
	SELECT tt.wSessionID,
		   rtd.wCurrCode,
		   ISNULL(rtd.wBPlayRefNo,'-') AS wBPlayTranRefNo,
		   ISNULL(bpta.wRatio, tt.wRatio) AS wBplayRaito,
		   wTelbCustomerID,
		   c.wCustCName,
		   ca.wCName AS wCageCName,
		   rtd.wCashRoll,
		   rtd.wCIOURoll,
		   rtd.wIOURoll,
		   rtd.wMCashRoll,
		   rtd.wCapitalRoll,
		   rtd.wMIRoll,
		   rtd.wRollSum,
		   CASE WHEN rtd.wStatus = 'C' THEN N'已離場' ELSE N'已入場' END AS wStatus,
		   ISNULL(bsc.wSettleCommission,tts.wSettleCommission) AS wSettleCommission,
		   rtd.wAgentCode_Display AS wSettleInstantAgentCode,
		   rtd.wWinLossSum
	FROM #rollingSum rtd
	INNER JOIN cteAllTelebetTran tt ON rtd.wTelebetTranRid = tt.RowID 
	INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'
	INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = rtd.wCageCodeIn
	LEFT JOIN cteMthEndBE tts ON tts.wSessionID = tt.wSessionID AND tts.wCageCodeIn = rtd.wCageCodeIn AND tts.wSettleCurrCode = rtd.wCurrCode
	LEFT JOIN cteBPlaySettleCommision bsc ON bsc.wRefNo = rtd.wBPlayRefNo AND bsc.wCompNo = ca.wCompNo AND bsc.wSettleCurrCode = rtd.wCurrCode
	LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = rtd.wBPlayRefNo
	LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
	Order by tt.wSessionID, tt.wStatus
	--------------------------------------------------------------------------------------------------------  

	IF OBJECT_ID('tempdb..#mCashAgentList') IS NOT NULL
		DROP TABLE #mCashAgentList

	IF OBJECT_ID('tempdb..#excludeAgentList') IS NOT NULL
		DROP TABLE #excludeAgentList

	IF OBJECT_ID('tempdb..#rollingSum') IS NOT NULL
		DROP TABLE #rollingSum

	IF OBJECT_ID('tempdb..#sBPlayLst') IS NOT NULL
		DROP TABLE #sBPlayLst

	IF OBJECT_ID('tempdb..#sRollLst') IS NOT NULL
		DROP TABLE #sRollLst
		
	IF OBJECT_ID('tempdb..#settleInstantTranAgent') IS NOT NULL
		DROP TABLE #settleInstantTranAgent	
		
END
GO
