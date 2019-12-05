SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayCommissionSummary] (
	/*
		exec spq.GetBPlayCommissionSummary '201711', '9000033834', 'Y'
		exec spq.GetBPlayCommissionSummary '201506', '1000031235', 'N'

	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRun varchar(1)
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1),
			@sUseArcheTelebetTranInfo_EasyBet VARCHAR(1),
			@sUseArcheTelebetTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;

	SET @sTable = 'eTelebetTranInfo_EasyBet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTranInfo_EasyBet OUTPUT;
						
	SET @sTable = 'eTelebetTran';	
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTran OUTPUT;
	DECLARE @cnt int

	DECLARE @rtn TABLE (
		RowID					bigint,
		wType					varchar(30),
		wTypeName				nvarchar(30),
		wCompNo					int,
		wCompCName				nvarchar(30),
		wCageCodeIn				varchar(14),
		wCageCName				nvarchar(30),
		wLocation				varchar(30),
		wLocationGrp			varchar(30),
		wLocationGrpCName		nvarchar(50),
		wSettleCurrCode			nvarchar(30),
		wSettleCurrCName		nvarchar(50),
		wCashRoll				numeric(18, 4) default 0,
		wCIOURoll				numeric(18, 4) default 0,
        wIOURoll				numeric(18, 4) default 0,
        wMCashRoll				numeric(18, 4) default 0,
		wCapitalRoll			numeric(18, 4) default 0,
		wMIRoll					numeric(18, 4) default 0,
		wRollSum				numeric(18, 4) default 0,
		wSettleCommission		numeric(18, 4) default 0
	)

	--For dbml
	 --SELECT * FROM @rtn; RETURN;
	IF (@pYearMth < '201904')
	BEGIN

		IF (@pTryRun = 'Y')
		BEGIN
			;WITH cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			)
			SELECT @cnt = COUNT(1)
			FROM cteAllSettleTranDtl_TryRun estd with (nolock)
			WHERE estd.wYearMth = @pYearMth
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wShowType = 'B'

			SELECT @cnt = @cnt + COUNT(1)
			FROM dbo.eTelebetTranSettle etts with (nolock)
			INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = etts.wSessionID
			INNER JOIN dbo.eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
			WHERE etts.wYearMth = @pYearMth
			AND etts.wAgentCodeIn = @pAgentCodeIn
			AND (ett.wRatio != 0 OR ISNULL(ettd.wBPlayRefNo,'') != '')
			Group by etts.wSessionID
		END
		ELSE
		BEGIN
			;WITH cteAllSettleTranDtl AS (
				SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM dbo.eSettleTranDtl AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
			)
			SELECT @cnt = COUNT(1)
			FROM cteAllSettleTranDtl estd with (nolock)
			WHERE estd.wYearMth = @pYearMth
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wShowType = 'B'

			SELECT @cnt = @cnt + COUNT(1)
			FROM dbo.eTelebetTranSettle etts with (nolock)
			INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = etts.wSessionID
			INNER JOIN dbo.eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
			WHERE etts.wYearMth = @pYearMth
			AND etts.wAgentCodeIn = @pAgentCodeIn
			AND (ett.wRatio != 0 OR ISNULL(ettd.wBPlayRefNo,'') != '')
			Group by etts.wSessionID
		END

		IF (@cnt > 0)
		BEGIN
			--Hardcoded MCash Agent List
			Create table #mCashAgentList
			(
				wAgentCodeIn varchar(14)
			)

			INSERT INTO #mCashAgentList (wAgentCodeIn)
			SELECT DISTINCT ma.wAgentCodeIn
			FROM mAgent ma
			LEFT JOIN mAgent mua ON mua.wUpLvlAgentCodeIn = ma.wAgentCodeIn
			where ma.wAgentCode_Old in ('ADDB3366',
			'AA071',
			'AA1000',
			'AA10001',
			'AA1090',
			'AA11116',
			'AA11688',
			'AA133333',
			'AA1446',
			'AA1552',
			'AA1558',
			'AA1581',
			'AA16688',
			'AA1795',
			'AA1807',
			'AA18188',
			'AA18888',
			'AA2252',
			'AA2257',
			'AA2267',
			'AA2282',
			'AA2571',
			'AA26366',
			'AA2725',
			'AA33399',
			'AA3638',
			'AA36666',
			'AA39666',
			'AA424',
			'AA454',
			'AA4884',
			'AA533',
			'AA5567',
			'AA567',
			'AA56789',
			'AA632',
			'AA777',
			'AA84',
			'AA8558',
			'AA8768',
			'AA8777',
			'AA888888',
			'AA9011',
			'AA9990',
			'AA999999',
			'AAAAAC666',
			'AAAAAH13799',
			'AAAAAL5',
			'AAAAAM1',
			'AAAAAN111111',
			'AAAAAW68731',
			'AAAAAX176',
			'AAAAAY1',
			'AAAAG1',
			'AAAAR5298',
			'AAAAR533',
			'AAAAR5558',
			'AAAAY1',
			'AAAR3987',
			'AAZ1',
			'ADD1',
			'ADDB2',
			'AJC1',
			'AJCL13',
			'AZ119',
			'ELS618',
			'EO1212',
			'EO1458',
			'EO3584',
			'HH1177',
			'HH1668',
			'HH2',
			'HH2001',
			'HH6',
			'HH8',
			'HH8888',
			'II18528',
			'JJ1629',
			'JJ2681',
			'JJ3723',
			'JJ38888',
			'JJR38',
			'JT126',
			'JV2004',
			'OA555',
			'XBD1212',
			'XBD1826',
			'XBD2555',
			'XX2082',
			'XX2618',
			'XX4700',
			'XX5593',
			'XX61111',
			'XX61888',
			'XX761122',
			'XX80747',
			'XX86870',
			'XX89595',
			'XX99108',
			'XXF1',
			'XXI268',
			'XXQ75',
			'XXT777',
			'XXZ11',
			'XXZ27',
			'ZCD1',
			'ZN1',
			'ZNWWA18',
			'ZZ10045',
			'ZZ10092',
			'ZZ10207',
			'ZZ10400',
			'ZZ24633',
			'ZZ28223',
			'ZZ40393',
			'ZZ5262',
			'ZZ599',
			'ZZ70709',
			'ZZ71616',
			'ZZ76565',
			'ZZ77226',
			'ZZ8711',
			'ZZ90585',
			'ZZS8282',
			'ZZZG1',
			'ZZZI998',
			'ZZZK9999',
			'ZZZO1',
			'ZZZT1',
			'ZZZU9',
			'ZZZV8888',
			'ZZZW888',
			'ZZZZX10158')
			OR mua.wAgentCode_Old = 'ZCD1'

			CREATE TABLE #settleInstantTranAgent
			(
				wAgentCodeIn VARCHAR(14),
				wSessionID BIGINT
			)

			CREATE TABLE #easyBetTempTable
			(
				wCompNo INT,
				wCageCodeIn VARCHAR(14),
				wSettleCurrCode VARCHAR(3),
				wCashRoll numeric(18, 4) default 0,
				wCIOURoll numeric(18, 4) default 0,
				wIOURoll numeric(18, 4) default 0,
				wMCashRoll numeric(18, 4) default 0,
				wCapitalRoll numeric(18, 4) default 0,
				wMIRoll numeric(18, 4) default 0,
				wRollSum numeric(18, 4) default 0,
				wSettleCommission numeric(18, 4) default 0
			)

		--B數
			;WITH cteAllTelebetTranInfo_EasyBet AS (
				SELECT RowID, wSessionID, wYearMth FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
				UNION ALL
				SELECT RowID, wSessionID, wYearMth FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
			), cteAllTelebetTranDtl AS (
				SELECT RowID, wBPlayRefNo, wTelebetTranRid FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
				UNION ALL
				SELECT RowID, wBPlayRefNo, wTelebetTranRid FROM arch.vwTelebetTranDtl AS vttd WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
			), cteAllTelebetTran AS (
				SELECT RowID, wSessionID, wAgentCodeIn FROM dbo.eTelebetTran AS ett WITH (nolock)
				UNION ALL
				SELECT RowID, wSessionID, wAgentCodeIn FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
			), cteEasyBet AS (
				SELECT 
					DISTINCT ettd.wBPlayRefNo 
				FROM cteAllTelebetTranInfo_EasyBet ettieb
				INNER JOIN cteAllTelebetTran ett
					ON ett.wSessionID = ettieb.wSessionID
				INNER JOIN cteAllTelebetTranDtl ettd
					ON ettd.wTelebetTranRid = ett.RowID
				WHERE 
					ettieb.wYearMth = @pYearMth
					AND ett.wAgentCodeIn = @pAgentCodeIn
			), cteBPlayDetail AS 
			(
				SELECT
					ebt.RowID,
					(CASE WHEN isnull(ebtd.wCapitalType,'') In ('C','CM') THEN 'C' 
					 WHEN isnull(ebtd.wCapitalType,'') In ('M') THEN 'MI' 
					 ELSE ebtd.wCapitalType END) as wRollTypeCode,
					ebtd.wRolling
				FROM dbo.eBPlayTranDtl ebtd
				INNER JOIN eBPlayTran ebt ON ebt.RowID = ebtd.wBPlayTranRID
				INNER JOIN eBPlayTranSettle ebts ON ebts.wBPlayTranRID = ebt.RowID 
				WHERE ebts.wType = 'MTHCOMM'
				AND ebt.wIsSecretPlay <> 'Y'
				AND ebts.wRollTranYearMth = @pYearMth
				AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn
				AND ISNULL(ebts.wSettleInstantTranNo ,'') = ''
				AND ebts.wSettleCommission > 0
			), cteBPlaySum AS
			(
				SELECT
					bpd.RowID,
					ISNULL(SUM(CASE WHEN bpd.wRollTypeCode = 'C' THEN bpd.wRolling ELSE 0 END),0) AS wCashRoll,
					ISNULL(SUM(CASE WHEN bpd.wRollTypeCode = 'CI' THEN bpd.wRolling ELSE 0 END),0) AS wCIOURoll,
					ISNULL(SUM(CASE WHEN bpd.wRollTypeCode = 'I' THEN bpd.wRolling ELSE 0 END),0) AS wIOURoll,
					0 AS wMCashRoll,
					ISNULL(SUM(CASE WHEN bpd.wRollTypeCode = 'S'  THEN bpd.wRolling ELSE 0 END),0) AS wCapitalRoll,
					ISNULL(SUM(CASE WHEN bpd.wRollTypeCode = 'MI' THEN bpd.wRolling ELSE 0 END),0) AS wMIRoll,
					ISNULL(SUM(bpd.wRolling),0) AS wRollSum
				FROM cteBPlayDetail bpd
				Group by bpd.RowID
			)
			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 	ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'B',
				ebt.wCompNo,
				mc.wCName AS wCompCName,
				ebt.wCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				ebts.wSettleCurrCode,
				mc2.wCName AS wSettleCurrCName,
				ISNULL(SUM(bps.wCashRoll),0) AS wCashRoll,
				ISNULL(SUM(bps.wCIOURoll),0) AS wCIOURoll,
				ISNULL(SUM(bps.wIOURoll),0) AS wIOURoll,
				0 AS wMCashRoll,
				ISNULL(SUM(bps.wCapitalRoll),0) AS wCapitalRoll,
				ISNULL(SUM(bps.wMIRoll),0) AS wMIRoll,
				ISNULL(SUM(bps.wRollSum),0) AS wRollSum,
				ISNULL(SUM(ebts.wSettleCommission),0) AS wSettleCommission
			FROM eBPlayTranSettle ebts with (nolock)
			INNER JOIN dbo.eBPlayTran ebt with (nolock)
				ON ebts.wBPlayTranRID = ebt.RowID
			INNER JOIN dbo.eBPlayTranAgent ebta with (nolock)
				ON ebta.wBPlayTranRID = ebts.wBPlayTranRID
					AND ebts.wBPlayAgentCodeIn = ebta.wAgentCodeIn
			INNER JOIN cteBPlaySum bps with (nolock)
				ON bps.RowID = ebt.RowID
			INNER JOIN dbo.mCompany mc with (nolock)
				ON mc.wCompNo = ebt.wCompNo
			INNER JOIN dbo.mCage cg with (nolock)
				ON cg.wCageCodeIn = ebt.wCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = ebts.wSettleCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			LEFT JOIN cteEasyBet ceb
				ON ceb.wBPlayRefNo = ebts.wRefNo
			WHERE ebts.wType = 'MTHCOMM'
				AND ebt.wIsSecretPlay <> 'Y'
				AND ebts.wRollTranYearMth = @pYearMth
				AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn
				AND ISNULL(ebts.wSettleInstantTranNo ,'') = ''
				AND ebts.wSettleCommission > 0
				AND ceb.wBPlayRefNo IS NULL
				AND ebts.wRefNo NOT IN ('BTA257783', 'BTA257786', 'BTA257804')
	
			GROUP by ebt.wCompNo, mc.wCName,  ebt.wCageCodeIn, cg.wCName, mc.wLocation, mc.wLocationGrp, mlu.wTitle, ebts.wSettleCurrCode, mc2.wCName

		--Easy Bet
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
			INSERT INTO #settleInstantTranAgent	( wAgentCodeIn, wSessionID )
			SELECT DISTINCT ma.wAgentCodeIn, cr.wTelbSessionID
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
			INSERT INTO #settleInstantTranAgent	( wAgentCodeIn, wSessionID )
			SELECT DISTINCT ma.wAgentCodeIn, cr.wSessionID
			FROM cteRolling cr
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = cr.wAgentCodeIn
			where cr.wAgentCodeIn = @pAgentCodeIn

			INSERT INTO #easyBetTempTable
			(
				wCompNo,
				wCageCodeIn,
				wSettleCurrCode,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT
				tts.wCompNo,
				tts.wCageCodeIn,
				tts.wSettleCurrCode,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'C' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCashRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'CI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCIOURoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'I' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wIOURoll,
				ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') != '' THEN tts.wRollingAmt ELSE 0 END),0) AS wMCashRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'S' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCapitalRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'MI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wMIRoll,
				ISNULL(SUM(tts.wRollingAmt),0) AS wRollSum,
				ISNULL(SUM(tts.wSettleCommission),0) AS wSettleCommission
			FROM #settleInstantTranAgent sit
			INNER JOIN dbo.eTelebetTranSettle tts 
				ON tts.wSessionID = sit.wSessionID
			LEFT JOIN #mCashAgentList mcal with (nolock)
				ON mcal.wAgentCodeIn = tts.wAgentCodeIn
			Group by tts.wCompNo, tts.wCageCodeIn, tts.wSettleCurrCode
		
			-- ;With cteAllTelebetTranDtl AS 
			-- (
			-- 	SELECT RowID, wTelebetTranRid, wBPlayRefNo, wGuid, wType FROM dbo.eTelebetTranDtl ettd
			-- 	UNION ALL
			-- 	SELECT RowID, wTelebetTranRid, wBPlayRefNo, wGuid, wType FROM arch.vwTelebetTranDtl attd WHERE @sUseArch = 'Y'
			-- ),
			-- cteAllTelebetTran AS (
			-- 	SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			-- 	FROM dbo.eTelebetTran AS ett WITH (nolock)
			-- 	UNION ALL
			-- 	SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			-- 	FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArch = 'Y'
			-- ),
			-- cteAllTelebetTranSettle AS
			-- (
			-- 	SELECT RowID, wSessionID, wSettleCommission, wCageCodeIn, wCompNo, wSettleCurrCode, wYearMth, wAgentCodeIn, wRollTypeCode, wRollingAmt FROM dbo.eTelebetTranSettle etts
			-- 	UNION
			-- 	SELECT RowID, wSessionID, wSettleCommission, wCageCodeIn, wCompNo, wSettleCurrCode, wYearMth, wAgentCodeIn, wRollTypeCode, wRollingAmt FROM arch.vwTelebetTranSettle atts WHERE @sUseArch = 'Y'
			-- )
			INSERT INTO #easyBetTempTable
			(
				wCompNo,
				wCageCodeIn,
				wSettleCurrCode,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT
				tts.wCompNo,
				tts.wCageCodeIn,
				tts.wSettleCurrCode,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'C' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCashRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'CI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCIOURoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'I' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wIOURoll,
				ISNULL(SUM(CASE WHEN ISNULL(mcal.wAgentCodeIn, '') != '' THEN tts.wRollingAmt ELSE 0 END),0) AS wMCashRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'S' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wCapitalRoll,
				ISNULL(SUM(CASE WHEN tts.wRollTypeCode = 'MI' AND ISNULL(mcal.wAgentCodeIn, '') = '' THEN tts.wRollingAmt ELSE 0 END),0) AS wMIRoll,
				ISNULL(SUM(tts.wRollingAmt),0) AS wRollSum,
				ISNULL(SUM(tts.wSettleCommission),0) AS wSettleCommission
			FROM dbo.eTelebetTranSettle tts 
			LEFT JOIN #mCashAgentList mcal with (nolock)
				ON mcal.wAgentCodeIn = tts.wAgentCodeIn
			WHERE (@pAgentCodeIn = '' OR tts.wAgentCodeIn = @pAgentCodeIn)
				AND tts.wYearMth = @pYearMth
				AND tts.wSettleCommission <> 0
				AND ISNULL(tts.wSettleInstantTranNo, '') = ''
			Group by tts.wCompNo, tts.wCageCodeIn, tts.wSettleCurrCode

			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 
				ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'EASYBET',
				ebt.wCompNo,
				mc.wCName AS wCompCName,
				ebt.wCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				ebt.wSettleCurrCode,
				mc2.wCName AS wSettleCurrCName,
				SUM(ebt.wCashRoll),
				SUM(ebt.wCIOURoll),
				SUM(ebt.wIOURoll),
				SUM(ebt.wMCashRoll),
				SUM(ebt.wCapitalRoll),
				SUM(ebt.wMIRoll),
				SUM(ebt.wRollSum),
				SUM(ebt.wSettleCommission)
			FROM #easyBetTempTable ebt with (nolock)
			INNER JOIN dbo.mCompany mc with (nolock)
				ON mc.wCompNo = ebt.wCompNo
			INNER JOIN dbo.mCage cg with (nolock)
				ON cg.wCageCodeIn = ebt.wCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = ebt.wSettleCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			Group by ebt.wCompNo, mc.wCName,  ebt.wCageCodeIn, cg.wCName, mc.wLocation, mc.wLocationGrp, mlu.wTitle, ebt.wSettleCurrCode, mc2.wCName

			Update @rtn
			SET wTypeName = CASE WHEN wType = 'B' THEN N'B數' ELSE N'好易投' END
			where RowID = 1;
		END
	END
	ELSE
	BEGIN
		IF (@pTryRun = 'Y')
		BEGIN
			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 
				ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'B',
				estdtr.wSettleCompNo,
				mc.wCName AS wCompCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				estdtr.wCurrCode,
				mc2.wCName AS wSettleCurrCName,
				ISNULL(SUM(estdtr.wC_RollOrg),0) AS wCashRoll,
				ISNULL(SUM(estdtr.wCI_RollOrg),0) AS wCIOURoll,
				ISNULL(SUM(estdtr.wI_RollOrg),0) AS wIOURoll,
				0 AS wMCashRoll,
				ISNULL(SUM(estdtr.wS_RollOrg),0) AS wCapitalRoll,
				ISNULL(SUM(estdtr.wMI_RollOrg),0) AS wMIRoll,
				ISNULL(SUM(estdtr.wC_RollOrg+estdtr.wCI_RollOrg+estdtr.wI_RollOrg+estdtr.wS_RollOrg+estdtr.wMI_RollOrg),0) AS wRollSum,
				ISNULL(SUM(estdtr.wC_CommOrg+estdtr.wCI_CommOrg+estdtr.wI_CommOrg+estdtr.wS_CommOrg+estdtr.wMI_CommOrg),0) AS wSettleCommission 
			FROM dbo.eSettleTranDtl_TryRun estdtr
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			INNER JOIN dbo.mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = estdtr.wCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wAgentCodeIn = @pAgentCodeIn
				AND estdtr.wShowType = 'B'
				AND estdtr.wTranType = 'D'
				AND estdtr.wIsRewards = 'N'
			GROUP BY 
				estdtr.wSettleCompNo,
				mc.wCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle,
				estdtr.wCurrCode,
				mc2.wCName

			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 
				ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'BE',
				estdtr.wSettleCompNo,
				mc.wCName AS wCompCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				estdtr.wCurrCode,
				mc2.wCName AS wSettleCurrCName,
				ISNULL(SUM(estdtr.wC_RollOrg),0) AS wCashRoll,
				ISNULL(SUM(estdtr.wCI_RollOrg),0) AS wCIOURoll,
				ISNULL(SUM(estdtr.wI_RollOrg),0) AS wIOURoll,
				0 AS wMCashRoll,
				ISNULL(SUM(estdtr.wS_RollOrg),0) AS wCapitalRoll,
				ISNULL(SUM(estdtr.wMI_RollOrg),0) AS wMIRoll,
				ISNULL(SUM(estdtr.wC_RollOrg+estdtr.wCI_RollOrg+estdtr.wI_RollOrg+estdtr.wS_RollOrg+estdtr.wMI_RollOrg),0) AS wRollSum,
				ISNULL(SUM(estdtr.wC_CommOrg+estdtr.wCI_CommOrg+estdtr.wI_CommOrg+estdtr.wS_CommOrg+estdtr.wMI_CommOrg),0) AS wSettleCommission 
			FROM dbo.eSettleTranDtl_TryRun estdtr
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			INNER JOIN dbo.mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = estdtr.wCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wAgentCodeIn = @pAgentCodeIn
				AND estdtr.wShowType = 'BE'
				AND estdtr.wTranType = 'D'
				AND estdtr.wIsRewards = 'N'
			GROUP BY 
				estdtr.wSettleCompNo,
				mc.wCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle,
				estdtr.wCurrCode,
				mc2.wCName
		END
		ELSE
		BEGIN
			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 
				ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'B',
				estdtr.wSettleCompNo,
				mc.wCName AS wCompCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				estdtr.wCurrCode,
				mc2.wCName AS wSettleCurrCName,
				ISNULL(SUM(estdtr.wC_RollOrg),0) AS wCashRoll,
				ISNULL(SUM(estdtr.wCI_RollOrg),0) AS wCIOURoll,
				ISNULL(SUM(estdtr.wI_RollOrg),0) AS wIOURoll,
				0 AS wMCashRoll,
				ISNULL(SUM(estdtr.wS_RollOrg),0) AS wCapitalRoll,
				ISNULL(SUM(estdtr.wMI_RollOrg),0) AS wMIRoll,
				ISNULL(SUM(estdtr.wC_RollOrg+estdtr.wCI_RollOrg+estdtr.wI_RollOrg+estdtr.wS_RollOrg+estdtr.wMI_RollOrg),0) AS wRollSum,
				ISNULL(SUM(estdtr.wC_CommOrg+estdtr.wCI_CommOrg+estdtr.wI_CommOrg+estdtr.wS_CommOrg+estdtr.wMI_CommOrg),0) AS wSettleCommission 
			FROM dbo.eSettleTranDtl estdtr
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			INNER JOIN dbo.mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = estdtr.wCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wAgentCodeIn = @pAgentCodeIn
				AND estdtr.wShowType = 'B'
				AND estdtr.wTranType = 'D'
				AND estdtr.wIsRewards = 'N'
			GROUP BY 
				estdtr.wSettleCompNo,
				mc.wCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle,
				estdtr.wCurrCode,
				mc2.wCName

			INSERT INTO @rtn(
				RowID,
				wType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wLocation,
				wLocationGrp,
				wLocationGrpCName,
				wSettleCurrCode,
				wSettleCurrCName,
				wCashRoll,
				wCIOURoll,
				wIOURoll,
				wMCashRoll,
				wCapitalRoll,
				wMIRoll,
				wRollSum,
				wSettleCommission
			)
			SELECT 
				ROW_NUMBER() OVER (
					PARTITION BY mlu.wTitle, mc2.wCName ORDER BY mlu.wTitle, mc2.wCName
					) AS RowID,
				'BE',
				estdtr.wSettleCompNo,
				mc.wCName AS wCompCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName AS wCageCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle AS wLocationGrpCName,
				estdtr.wCurrCode,
				mc2.wCName AS wSettleCurrCName,
				ISNULL(SUM(estdtr.wC_RollOrg),0) AS wCashRoll,
				ISNULL(SUM(estdtr.wCI_RollOrg),0) AS wCIOURoll,
				ISNULL(SUM(estdtr.wI_RollOrg),0) AS wIOURoll,
				0 AS wMCashRoll,
				ISNULL(SUM(estdtr.wS_RollOrg),0) AS wCapitalRoll,
				ISNULL(SUM(estdtr.wMI_RollOrg),0) AS wMIRoll,
				ISNULL(SUM(estdtr.wC_RollOrg+estdtr.wCI_RollOrg+estdtr.wI_RollOrg+estdtr.wS_RollOrg+estdtr.wMI_RollOrg),0) AS wRollSum,
				ISNULL(SUM(estdtr.wC_CommOrg+estdtr.wCI_CommOrg+estdtr.wI_CommOrg+estdtr.wS_CommOrg+estdtr.wMI_CommOrg),0) AS wSettleCommission 
			FROM dbo.eSettleTranDtl estdtr
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			INNER JOIN dbo.mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			LEFT JOIN dbo.mCurrency mc2 with (nolock)
				ON mc2.wCurrCode = estdtr.wCurrCode
			LEFT JOIN dbo.mLookUp mlu with (nolock)
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wAgentCodeIn = @pAgentCodeIn
				AND estdtr.wShowType = 'BE'
				AND estdtr.wTranType = 'D'
				AND estdtr.wIsRewards = 'N'
			GROUP BY 
				estdtr.wSettleCompNo,
				mc.wCName,
				estdtr.wSettleCageCodeIn,
				cg.wCName,
				mc.wLocation,
				mc.wLocationGrp,
				mlu.wTitle,
				estdtr.wCurrCode,
				mc2.wCName

		END
		
		Update @rtn
		SET wTypeName = CASE WHEN wType = 'B' THEN N'B數' ELSE N'E城' END
		where RowID = 1;
	END

	SELECT * FROM @rtn ORDER BY wType, wLocationGrp, wSettleCurrCode, wCageCodeIn

	IF OBJECT_ID('tempdb..#mCashAgentList') IS NOT NULL
		DROP TABLE #mCashAgentList

	IF OBJECT_ID('tempdb..#settleInstantTranAgent') IS NOT NULL
		DROP TABLE #settleInstantTranAgent

	IF OBJECT_ID('tempdb..#easyBetTempTable') IS NOT NULL
		DROP TABLE #easyBetTempTable

	IF OBJECT_ID('tempdb..#sBPlayLst') IS NOT NULL
		DROP TABLE #sBPlayLst

	IF OBJECT_ID('tempdb..#sRollLst') IS NOT NULL
		DROP TABLE #sRollLst
END
GO
