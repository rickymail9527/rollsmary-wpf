SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetTelebetTranLst_Telebet] (
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pLocation varchar(50),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pSessionID bigint,
	@pFmDate datetime2(7),
	@pToDate datetime2(7),
	@pAgentCodeIn varchar(14),
	@pSysStage varchar(5),
	@pStatus varchar(1) = '',
	@pShowWithDraw varchar(1) = '',
	@pPageNum INT,
    @pPageSize INT
	/*
	exec [spq].[GetTelebetTranLst_Telebet] '','','',30,'',753165,'2017-11-13','2017-11-15','','','','',1,999
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
          SET @pPageSize = 0

	DECLARE @sChipCodeExchangeList TABLE (
		wLocationGrp VARCHAR(30),
		wChipCode varchar(10),
		wFinalChipCode VARCHAR(10)
	)
	INSERT INTO @sChipCodeExchangeList ( wLocationGrp , wChipCode , wFinalChipCode )
	VALUES  ( 'philip02', 'HKDCNYA', 'HKDCNYA' ),
			( 'philip02', 'HKDCNYB', 'HKDCNYB' ),
			( 'philip02', 'CNYA', 'HKDCNYA' ),
			( 'philip02', 'CNYB', 'HKDCNYB' ),
			( 'philip01', 'HKDCNYA', 'CNYA' ),
			( 'philip01', 'HKDCNYB', 'CNYB' ),
			( 'philip01', 'CNYA', 'CNYA' ),
			( 'philip01', 'CNYB', 'CNYB' )

	SELECT mc.RowID
	INTO #sCustomerLst
	FROM dbo.mCustomer mc
	WHERE (
			@pCustCName = ''
			OR mc.wCustCName LIKE '%' + @pCustCName + '%'
			)
		AND (
			@pTelbCustomerID = ''
			OR mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			)
		AND (
			@pAgentCodeIn = mc.wAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)


	;WITH cteFundOutRid AS (
		SELECT  ettd.wRefRid, ettd.wTelebetTranRid 
		FROM dbo.eTelebetTranDtl ettd
		INNER JOIN dbo.eTelebetTran ett
			ON ett.RowID = ettd.wTelebetTranRid
		WHERE ettd.wType = 'FUND_OUT'
			AND ettd.wSysStatus = 'O'
			AND ett.wCompNo = @pCompNo
			AND ett.wCageCodeIn = @pCageCodeIn
		GROUP BY ettd.wRefRid, ettd.wTelebetTranRid 
	),cteAllTelebetTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID,
		wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt, wRatio 
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID,
		wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt, wRatio  
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteTelebetTranHdr AS (
		SELECT ett.RowID,
			ett.wCompNo,
			ett.wCageCodeIn,
			ett.wDate,
			ett.wShift,
			ett.wCurDateTime,
			ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wTelbTranVer,
			ett.wSessionID,
			ett.wRollTranRid,
			ett.wCurrCode,
			ett.wChipCode,
			ett.wTotRollingAmt,
			ett.wTotWinLoss,
			ett.wStatus,
			ett.wSysStage,
			ett.wUpdBy,
			ett.wUpdDt,
			ISNULL(mrc.wShowType,'A') AS wShowType,
			ett.wRatio
		FROM cteAllTelebetTran ett
		INNER JOIN #sCustomerLst scl
			ON scl.RowID = ett.wCustomerRid
		INNER JOIN dbo.mCompany mc2
			ON mc2.wCompNo = ett.wCompNo
		LEFT JOIN dbo.mRollCombo mrc 
			ON mrc.wChipCode = ett.wChipCode AND mrc.wPlayType = 'TEL' AND mrc.wLocationGrp = mc2.wLocationGrp AND mrc.wShowType = 'B'
			AND mrc.wCurrCode = ett.wCurrCode
		LEFT JOIN cteFundOutRid cfor
			ON cfor.wTelebetTranRid = ett.RowID
		WHERE (
				ett.wCompNo = @pCompNo
				OR ISNULL(@pCompNo, 0) = 0
				)
			AND (
				ett.wCageCodeIn = @pCageCodeIn
				OR ISNULL(@pCageCodeIn, '') = ''
				)
			AND (
				ett.wSessionID = @pSessionID
				OR ISNULL(@pSessionID, 0) = 0
				)
			AND (
				(
					@pFmDate IS NULL
					AND @pToDate IS NULL
					)
				OR ett.wCurDateTime BETWEEN @pFmDate AND @pToDate
				)
			AND (
				@pAgentCodeIn = ett.wAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			--AND (
			--	@pStatus = ett.wStatus
			--	OR ISNULL(@pStatus, '') = ''
			--	)
			AND (
				mc2.wLocation = @pLocation
				OR ISNULL(@pLocation, '') = ''
				)
			AND (
				ett.wSysStage = @pSysStage
				OR @pSysStage = ''
				)
			OR (
				@pShowWithDraw = 'Y' AND cfor.wTelebetTranRid IS NOT NULL
				)
			--AND @pTelbTranVer = ett.wTelbTranVer
	),cteTelebetTranDtl AS (
		SELECT ettd.wTelebetTranRid,
			SUM(ettd.wAmount) AS wTotCapital,
			SUM(CASE WHEN (ettd.wBPlayRefNo != '') THEN 1 ELSE 0 END) AS wBPlayCnt,
			MAX(ettd.wBPlayRefNo) AS wBPlayRefNo,
			MAX(ettd.wCurDateTime) AS wCurDateTime
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ctth.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'FUND_IN'
		GROUP BY ettd.wTelebetTranRid
	),cteTelebetTranDtl_FundOut AS (
		SELECT ettd.wTelebetTranRid,
			--ettd.wSysStatus,
			MAX(ettd.wCurDateTime) AS wCurDateTime
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ctth.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'FUND_OUT' --AND ettd.wSysStatus = 'O'
		GROUP BY ettd.wTelebetTranRid--,ettd.wSysStatus
	),cteTelebetTranDtl_FundOutProcess AS (
		SELECT ettd.wTelebetTranRid,
			SUM(ettd.wWithdrawal_Capital) AS wWithdrawCapital,
			SUM(ettd.wWithdrawal_Win) AS wWithdrawWin
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ctth.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'FUND_OUT_PROCESS' --AND ettd.wSysStatus = 'O'
		GROUP BY ettd.wTelebetTranRid
	),cteTelebetTranDtl_PLAYEXIT AS (
		SELECT ettd.wTelebetTranRid,
			SUM(ettd.wAmount) AS wAmount
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ctth.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'PLAYEXIT' --AND ettd.wSysStatus = 'O'
		GROUP BY ettd.wTelebetTranRid
	), cteAllTelebetTranCheckOut AS (
		SELECT RowID, wRolling, wWinLoss, wTableCheckOutAmt, wSessionID, wIsExit FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
		UNION ALL
		SELECT RowID, wRolling, wWinLoss, wTableCheckOutAmt, wSessionID, wIsExit FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
	), cteTelbRollingAndWL AS (
		SELECT ctth.wSessionID,
			SUM(ettco.wRolling) AS wTotRolling,
			SUM(ettco.wWinLoss) AS wTotWinLoss,
			SUM(ettco.wTableCheckOutAmt * (CASE WHEN ettco.wIsExit = 'Y' THEN 1 ELSE 0 END)) AS wTotTableCheckOutAmt
		FROM cteTelebetTranHdr ctth
		INNER JOIN cteAllTelebetTranCheckOut ettco
			ON ettco.wSessionID = ctth.wSessionID
		GROUP BY ctth.wSessionID
	), cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wRolling FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wRolling FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteTelbRolling_Mth AS (
		SELECT ettieb.wSessionID,
			SUM(ettieb.wRolling) AS wTotRolling
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		WHERE ettieb.wType = 'MTH_END_SETTLE'
		GROUP BY ettieb.wSessionID
	), cteAllBPlayTran AS (
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM arch.vwBPlayTran AS vbpt
     ), cteAllBPlayTranDtl AS
     (
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM arch.vwBPlayTranDtl AS vbptd
     ), cteAllBplayTranAgent AS (
		SELECT wBPlayTranRID,wAgentCodeIn,wParticipantName,
			wParticipantType,wRatio,wCommRate,wUpdBy,wUpdDt, wShareRatio
		FROM dbo.eBPlayTranAgent ebta
		UNION ALL 
		SELECT wBPlayTranRID,wAgentCodeIn,wParticipantName,
			wParticipantType,wRatio,wCommRate,wUpdBy,wUpdDt, wShareRatio 
		FROM arch.vwBPlayTranAgent vbta
	 ), cteBPlayTran AS (
		SELECT ebpt.wRefNo, MAX(ebptd.wSeqNo) AS wLastSeqNo
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteTelebetTranDtl cttd
			ON cttd.wBPlayRefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
		GROUP BY ebpt.wRefNo
 
	), cteBPlayTranDtl AS (
		SELECT cbpt.wRefNo,
			ebpt.RowID AS wBPlayTranRid,
			ebptd.RowID AS wBPlayTranDtlRid
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayTran cbpt
			ON cbpt.wRefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = cbpt.wLastSeqNo
	), cteBPlayTranAgent AS (
		SELECT cbpt.wRefNo, ebpt.RowID AS wBPlayTranRid, cabta.wAgentCodeIn, cabta.wRatio
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayTran cbpt
			ON cbpt.wRefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranAgent cabta ON ebpt.RowID = cabta.wBPlayTranRID
	), cteTelebetTranDtlFundOutCustBal AS (
		SELECT ettd2.wTelebetTranRid,ettd2.wCurDateTime,ettd2.wType,ettd2.wSysStatus,ettd2.wCustCurTableBal 
		FROM dbo.eTelebetTranDtl ettd2
		WHERE ettd2.wType = 'FUND_OUT'
		GROUP BY ettd2.wTelebetTranRid,ettd2.wCurDateTime,ettd2.wType,ettd2.wSysStatus,ettd2.wCustCurTableBal
	), cteSessionLastAction AS (
		SELECT MAX(ebgh.wTranDateTime) AS wTranDateTime, MAX(ebgh.wSeqNo) AS wSeqNo, ebgh.wSessionID
		FROM telb.eEasyBetGameHist ebgh
		INNER JOIN cteTelebetTranHdr tth ON tth.wSessionID = ebgh.wSessionID
		Group by ebgh.wSessionID
	), cteBalAmount AS (
		SELECT ebgh.wSessionID, (ebgh.wBalAmt + ebgh.wNRefBalAmt) AS wBalAmt
		FROM telb.eEasyBetGameHist ebgh
		INNER JOIN cteSessionLastAction sac ON ebgh.wSessionID = sac.wSessionID AND ebgh.wTranDateTime = sac.wTranDateTime AND ebgh.wSeqNo = sac.wSeqNo
	), cteRollingSum AS (
		SELECT ebgh.wSessionID, SUM(ebgh.wNRefTranAmt * -1) AS wWinLossAmt
		FROM telb.eEasyBetGameHist ebgh
		WHERE ebgh.wBetResult = 'L'
		GROUP BY ebgh.wSessionID
	), cteData AS (
		SELECT ctth.RowID,
			ctth.wCompNo,
			ctth.wCageCodeIn,
			ctth.wDate,
			ctth.wShift,
			ctth.wCurDateTime,
			ctth.wAgentCodeIn,
			ctth.wCustomerRid,
			ctth.wTelbTranVer,
			ctth.wSessionID,
			ctth.wRollTranRid,
			ctth.wCurrCode,
			sccel.wFinalChipCode AS wChipCode,
			ctth.wStatus,
			ctth.wSysStage,
			ctth.wUpdBy,
			ctth.wUpdDt,
			ettd.RowID AS wLastTelbTranDtlRid,
			ettd.wType,
			ma.wAgentCode,
			ma.wCName AS wAgentCName,
			ma.wEName AS wAgentEName,
			c.wCustCName,
			c.wCustEName,
			c.wTelbCustomerID,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			mc.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			mu.wCName AS wUpdByCName,
			ettd.wAmount,
			ettd.wAmount_C,
			ettd.wAmount_S,
			ettd.wAmount_I,
			ettd.wAmount_CI,
			ettd.wAmount_MI,
			ebptd.wCapitalType, 
			ebpt.wCapLimit,
			ebpt.wRollSource,
			(isnull(cttd.wTotCapital, 0)) AS wTotCapital,
			sla.wBalAmt AS wCustCurTableBal,
			(ISNULL(cttdfop.wWithdrawCapital,0) + ISNULL(cttdfop.wWithdrawWin,0)) AS wTotFundOut,
			rs.wWinLossAmt AS wTotRolling,
			isnull(ctrawl.wTotWinLoss, 0) AS wTotWinLoss,
			CASE WHEN (ISNULL(cttd.wBPlayCnt, 0) = 0) THEN 'N' ELSE 'Y' END AS wIsBPlay,
			ISNULL(cbptd.wRefNo, '') AS wBPlayRefNo,
			ISNULL(cbptd.wBPlayTranRid, 0) AS wBPlayTranRid,
			ISNULL(cbptd.wBPlayTranDtlRid, 0) AS wBPlayTranDtlRid,
			(CASE WHEN ettd2.wSysStatus = 'O' THEN 1 ELSE 0 END) AS wVisWithDraw,
			(CASE WHEN cttd.wBPlayRefNo <> '' THEN cabta.wRatio ELSE ctth.wRatio END) AS wRatio
		FROM cteTelebetTranHdr ctth 
		LEFT JOIN cteTelebetTranDtl cttd ON ctth.RowID = cttd.wTelebetTranRid
		LEFT JOIN cteTelebetTranDtl_FundOut cttdfo ON ctth.RowID = cttdfo.wTelebetTranRid
		LEFT JOIN cteTelebetTranDtl_FundOutProcess cttdfop ON cttdfop.wTelebetTranRid = ctth.RowID
		LEFT JOIN cteTelebetTranDtl_PLAYEXIT cttdp ON cttdp.wTelebetTranRid = ctth.RowID
		LEFT JOIN cteTelbRollingAndWL ctrawl ON ctrawl.wSessionID = ctth.wSessionID
		LEFT JOIN cteTelbRolling_Mth ctrm ON ctrm.wSessionID = ctth.wSessionID
		LEFT JOIN dbo.eTelebetTranDtl ettd ON cttd.wCurDateTime = ettd.wCurDateTime AND ettd.wTelebetTranRid = cttd.wTelebetTranRid AND ettd.wType = 'FUND_IN'
		LEFT JOIN cteTelebetTranDtlFundOutCustBal ettd2 ON cttdfo.wCurDateTime = ettd2.wCurDateTime AND ettd2.wTelebetTranRid = cttdfo.wTelebetTranRid AND ettd2.wType = 'FUND_OUT'
		LEFT JOIN cteAllBPlayTran ebpt
			ON ebpt.wRefNo = cttd.wBPlayRefNo
		LEFT JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = 1
		LEFT JOIN cteBPlayTranDtl cbptd
			ON cbptd.wRefNo = ebpt.wRefNo
		LEFT JOIN cteAllBplayTranAgent cabta ON cabta.wBPlayTranRID = ebpt.RowID AND cabta.wAgentCodeIn = ctth.wAgentCodeIn
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = ctth.wCompNo
		INNER JOIN dbo.mCompany mc2 ON mc2.wCompNo = ettd.wCompNo
		LEFT JOIN @sChipCodeExchangeList sccel
			ON sccel.wChipCode = ctth.wChipCode
			AND sccel.wLocationGrp = mc2.wLocationGrp
		INNER JOIN dbo.mCage mca ON ctth.wCageCodeIn = mca.wCageCodeIn AND mca.wCompNo = mc.wCompNo
		INNER JOIN dbo.mAgent ma ON ctth.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.mCustomer c ON c.RowID = ctth.wCustomerRid
		LEFT JOIN dbo.mUsr mu ON ctth.wUpdBy = mu.RowID
		LEFT JOIN cteRollingSum rs ON rs.wSessionID = ctth.wSessionID
		LEFT JOIN cteBalAmount sla ON sla.wSessionID = ctth.wSessionID
		WHERE 
			(ctth.wSysStage = @pSysStage
				OR @pSysStage = ''
				)
			OR (@pShowWithDraw = 'Y' AND ettd2.wSysStatus = 'O')
		
	),cteCnt AS ( SELECT   COUNT(cd.RowID) AS wRecordCount
               FROM     cteData cd
             )
    SELECT  *
    FROM	cteData cd,
            cteCnt cc
	ORDER BY cd.wCurDateTime DESC 
		,cd.wUpdDt desc		
		OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;

END
GO
