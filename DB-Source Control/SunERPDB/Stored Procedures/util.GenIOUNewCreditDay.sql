SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[GenIOUNewCreditDay] (
    @pDate	   DATE		= NULL,
    @pAgentCodeIn VARCHAR(14) = '',
    @pTranNo	   VARCHAR(14) = '',
    @pIsUpdate	   CHAR(1)	= 'N'
)
AS
--DECLARE
--    @pDate	   DATE		= '2013-10-06',
--    @pAgentCodeIn VARCHAR(14) = '',
--    @pTranNo	   VARCHAR(14) = '',
--    @pIsUpdate	   CHAR(1)	= 'N';
BEGIN
    /*
    OP#15377

    由2018年1月1日所開MARKER而乎合下列要求計算優惠天期
    1. 股東 & 直接授信戶口 (不包含二線股東)
    2. 場面記錄所有客人必須是實名登記 (OP#15296)
    3. 帳房離場時場面總輸數用作計算優惠指標 (以HKD日匯率計算)
    ' <500萬  = 20天期
    ' >=500萬 & <2000萬 = 25天期
    ' >= 2000萬 & <5000萬 = 30天期
    ' >= 5000萬 = 45天期
    4. MARKER 共適用於A / B / 營運 數 (海外團M不用)
    5. 股東享有額外多5天優惠 (20+5, 25+5, 30+5, 45+5)天期
    6. 如原定借貸寬限天期高於優惠天期應以最高天期數作指標

    補充條件:
    1. 帳房轉碼為已離場狀態
    2. 下數
    3. 有綁定Marker單 (只計算第一個綁該張Marker 單的轉碼卡)
    4. 單一客人有實名登記
    5. 計算天期, 如優惠天期低於最高天期取最高天期 (每張MARKER 單優惠天期只會計算一次)
*/
    SET NOCOUNT ON;

    DECLARE
	   @sNow		DATETIME2 = dbo.fnUTC8Now(),
	   @sLoopStart INT		= 1,
	   @sRecCount	INT;

    IF (@pDate IS NULL)
    BEGIN
	   SET @pDate = DATEADD(DAY, -1, dbo.fnUTC8Now());
    END;

    SELECT * INTO #sCurrList FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', @pDate) AS fgclbd;

	-- 股東 & 直接授信戶口 (不包含二線股東)
    WITH cteShareDirectCreditAgent AS
	(
		SELECT mab.wAgentCodeIn,
			   'S' AS wType
		FROM RollsMary.dbo.mAgentBal AS mab
		INNER JOIN RollsMary.dbo.mAgent AS ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE ma.wShareLevel = 1
		GROUP BY mab.wAgentCodeIn
		HAVING SUM(ISNULL(mab.wCapitalAmt, 0) + mab.wForeignCapitalAmt) > 0
		UNION ALL
		SELECT ma.wAgentCodeIn,
			   'D' AS wType
		FROM RollsMary.dbo.mAgent AS ma
		WHERE ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
	)
	SELECT rtn.wAgentCodeIn,
		   MAX(rtn.wType) AS wType -- S > D
	INTO #sAgentLst
	FROM cteShareDirectCreditAgent AS rtn
	GROUP BY rtn.wAgentCodeIn;

    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    WITH cteFirstIOURoll AS
    (
	   SELECT
		  MIN(ert.wInDateTime) AS wInDateTime,
		  eit.RowID AS wIOURefRid,
		  eit.wRefNo AS wIOURefNo,
		  'eIOUTran' AS wIOURefTable
	   FROM RollsMary.dbo.eRollTran AS ert
	   INNER JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
	   INNER JOIN RollsMary.dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
	   INNER JOIN RollsMary.dbo.eIOUTran AS eit ON eit.wRefNo = ertdi.wIOURefNo
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  ISNULL(@pTranNo, '') = ''
				  OR ert.wTranNo = @pTranNo
			   )
		    AND CONVERT(DATE, ert.wOutDateTime) = @pDate
		    AND ert.wStatus = 'C'
		    AND eit.wTranType IN ('CIO', 'IO', 'SO','PO')
		    AND eit.wCurDateTime >= '2018-01-01' --由2018年1月1日所開MARKER而乎合下列要求計算優惠天期
	   GROUP BY eit.RowID,
			  eit.wRefNo
	   UNION
	   SELECT
		  MIN(ert.wInDateTime) AS wInDateTime,
		  esit.RowID AS wIOURefRid,
		  esit.wRefNo AS wIOURefNo,
		  'eSpecialIOUTran' AS wIOURefTable
	   FROM RollsMary.dbo.eRollTran AS ert
	   INNER JOIN RollsMary.dbo.eSpecialIOUTran AS esit ON esit.wOperateRefNo = ert.wRefNoOperate
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  ISNULL(@pTranNo, '') = ''
				  OR ert.wTranNo = @pTranNo
			   )
		    AND CONVERT(DATE, ert.wOutDateTime) = @pDate
		    AND ert.wStatus = 'C'
		    AND esit.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
		    AND ISNULL(ert.wRefNoOperate, '') <> ''
		    AND esit.wCurDateTime >= '2018-01-01' --由2018年1月1日所開MARKER而乎合下列要求計算優惠天期
	   GROUP BY esit.RowID,
			  esit.wRefNo
    )
    SELECT DISTINCT
	   fir.wInDateTime,
	   fir.wIOURefRid,
	   fir.wIOURefNo,
	   fir.wIOURefTable
    INTO #sFirstIOURoll
    FROM cteFirstIOURoll AS fir
	LEFT JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi ON  ertdi.wIOURefNo = fir.wIOURefNo
    LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd2 ON ertd2.RowID = ertdi.wReferRID
								 
    LEFT JOIN RollsMary.dbo.eRollTran AS ert2 ON ert2.wTranNo = ertd2.wTranNo
							    AND ert2.wStatus = 'O'
    LEFT JOIN RollsMary.dbo.eSpecialIOUTran AS esit2 ON esit2.wRefNo = fir.wIOURefNo
									 AND fir.wIOURefTable = 'eSpecialIOUTran'
    LEFT JOIN RollsMary.dbo.eRollTran AS ert3 ON ert3.wRefNoOperate = esit2.wOperateRefNo
							    AND ert3.wStatus = 'O'
    LEFT JOIN RollsMary.dbo.eIOUNewCreditDayUpdateHistory AS eincduh ON eincduh.wIOURefNo = fir.wIOURefNo
												  AND eincduh.wIOURefTable = fir.wIOURefTable
    WHERE ert2.RowID IS NULL
		AND ert3.RowID IS NULL
		AND eincduh.RowID IS NULL
		AND fir.wIOURefTable = 'eIOUTran';

    WITH cteIOURoll AS
    (
	   SELECT
		  eit.wCompNo,
		  eit.wCageCodeIn,
		  ert.wAgentCodeIn,
		  ert.wTranNo,
		  eit.RowID AS wIOURefRid,
		  eit.wRefNo AS wIOURefNo,
		  fir.wIOURefTable AS wIOURefTable,
		  eit.wCreditDay AS wOrgCreditDay,
		  (eit.wAmount - ISNULL(eit.wTotSetAmt, 0)) AS wPendingAmount
	   FROM RollsMary.dbo.eRollTran AS ert
	   INNER JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
	   INNER JOIN RollsMary.dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
	   INNER JOIN RollsMary.dbo.eIOUTran AS eit ON eit.wRefNo = ertdi.wIOURefNo
	   INNER JOIN #sFirstIOURoll AS fir ON fir.wInDateTime = ert.wInDateTime
								    AND fir.wIOURefRid = eit.RowID
								    AND fir.wIOURefTable = 'eIOUTran'
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  ISNULL(@pTranNo, '') = ''
				  OR ert.wTranNo = @pTranNo
			   )
		    AND CONVERT(DATE, ert.wOutDateTime) = @pDate
		    AND ert.wStatus = 'C'
		    AND eit.wTranType IN ('CIO', 'IO', 'SO','PO')
	   UNION
	   SELECT
		  esit.wCompNo,
		  esit.wCageCodeIn,
		  ert.wAgentCodeIn,
		  ert.wTranNo,
		  esit.RowID AS wIOURefRid,
		  esit.wRefNo AS wIOURefNo,
		  fir.wIOURefTable AS wIOURefTable,
		  esit.wCreditDay AS wOrgCreditDay,
		  (esit.wAmount - ISNULL(esit.wTotSetAmt, 0)) AS wPendingAmount
	   FROM RollsMary.dbo.eRollTran AS ert
	   INNER JOIN RollsMary.dbo.eSpecialIOUTran AS esit ON esit.wOperateRefNo = ert.wRefNoOperate
	   INNER JOIN #sFirstIOURoll AS fir ON fir.wInDateTime = ert.wInDateTime
								    AND fir.wIOURefRid = esit.RowID
								    AND fir.wIOURefTable = 'eSpecialIOUTran'
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  ISNULL(@pTranNo, '') = ''
				  OR ert.wTranNo = @pTranNo
			   )
		    AND CONVERT(DATE, ert.wOutDateTime) = @pDate
		    AND ert.wStatus = 'C'
		    AND esit.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
    )
    SELECT * INTO #sIOURoll FROM cteIOURoll;

    --SELECT * FROM #sIOURoll AS sir ORDER BY sir.wIOURefNo;

    WITH cteRollingCard AS
    (
	   SELECT DISTINCT cir.wTranNo FROM #sIOURoll AS cir
    ),
	    cteBplayRatio as 
	(
		SELECT SUM(wRatio) AS wRatio, ebta.wBPlayTranRID
		FROM RollsMary.dbo.eBPlayTranAgent ebta
		WHERE ISNULL(ebta.wAgentCodeIn,'') <> ''
		GROUP BY ebta.wBPlayTranRID--,ebta.wAgentCodeIn
	), 
		cteRolling AS
    (
	   SELECT
		  ert.wAgentCodeIn,
		  sal.wType,
		  ert.wTranNo,
		  SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) AS wTtlLoss,
		  CASE
			  WHEN ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) < 5000000 THEN 20
			  WHEN ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) >= 5000000
				  AND ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) < 20000000 THEN 25
			  WHEN ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) >= 20000000
				  AND ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) < 50000000 THEN 30
			  WHEN ((SUM(ISNULL(ecwlt.wWinLoss, 0) * cl.wFxRate) * -1) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) >= 50000000 THEN 45
		  END AS wNewCreditDay,
		  ISNULL(ecwlt.wCustomerRid, 0) AS wCustomerRid,
		  ISNULL(mc.wCustCName, '') AS wCustomerCName,
		  ISNULL(mc.wIDType, '') AS wCustomerIDType,
		  ISNULL(mc.wIDNo, '') AS wCustomerIDNo,
		  ISNULL(mc.wIsCertification, 'N') AS wIsCertification,
		  ert.wOutDateTime,
		  ert.wShowType
	   FROM RollsMary.dbo.eRollTran AS ert
	   INNER JOIN cteRollingCard AS rcd ON rcd.wTranNo = ert.wTranNo
	   LEFT JOIN RollsMary.dbo.eCustWinLossTran AS ecwlt ON ecwlt.wRollTranNo = ert.wTranNo
	   LEFT JOIN RollsMary.dbo.eBPlayTran ebt ON ert.wRefNoBPlay = ebt.wRefNo AND ebt.wAgentCodeIn = ert.wAgentCodeIn
	   --LEFT JOIN dbo.eBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = ert.wAgentCodeIn
	   LEFT JOIN cteBplayRatio ebta ON ebta.wBPlayTranRID = ebt.RowID
	   LEFT JOIN RollsMary.dbo.mCustomer AS mc ON mc.RowID = ecwlt.wCustomerRid
	   LEFT JOIN #sCurrList AS cl ON cl.wCurr = ecwlt.wCurrCode
	   LEFT JOIN #sAgentLst AS sal ON sal.wAgentCodeIn = ert.wAgentCodeIn
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  ISNULL(@pTranNo, '') = ''
				  OR ert.wTranNo = @pTranNo
			   )
		    AND CONVERT(DATE, ert.wOutDateTime) = @pDate
		    AND ert.wStatus = 'C'
	   GROUP BY ert.wAgentCodeIn,
			  sal.wType,
			  ert.wTranNo,
			  ecwlt.wCustomerRid,
			  mc.wCustCName,
			  mc.wIDType,
			  mc.wIDNo,
			  mc.wIsCertification,
			  ert.wOutDateTime,
			  ert.wShowType,
			  ebta.wRatio
    --HAVING SUM(ecwlt.wWinLoss * cl.wFxRate) < 0
    ),
	    cteTmpResult AS
    (
	   SELECT
		  cd.wAgentCodeIn,
		  cd.wType,
		  cd.wTranNo,
		  cd.wTtlLoss,
		  cd.wCustomerRid,
		  cd.wCustomerCName,
		  cd.wCustomerIDType,
		  cd.wCustomerIDNo,
		  cd.wIsCertification,
		  cd.wOutDateTime,
		  cd.wShowType,
		  CASE WHEN cd.wTtlLoss < 0 THEN (CASE cd.wType WHEN 'S' THEN cd.wNewCreditDay + 5 WHEN 'D' THEN cd.wNewCreditDay ELSE 0 END) ELSE 0 END AS wNewCreditDay
	   FROM cteRolling AS cd
    ),
	    cteUniqueTranNo AS
    (
	   SELECT tmp.wTranNo, COUNT(1) AS wCnt FROM cteTmpResult AS tmp GROUP BY tmp.wTranNo
    )
    SELECT *
    INTO #sToDoLst
    FROM
    (   SELECT
		  ROW_NUMBER() OVER (PARTITION BY tmp.wTranNo, fir.wIOURefNo, fir.wIOURefTable ORDER BY tmp.wCustomerRid) AS wSeq,
		  fir.wCompNo,
		  fir.wCageCodeIn,
		  tmp.wAgentCodeIn,
		  tmp.wTranNo,
		  tmp.wCustomerRid,
		  tmp.wCustomerCName,
		  tmp.wCustomerIDType,
		  tmp.wCustomerIDNo,
		  tmp.wOutDateTime,
		  fir.wIOURefRid,
		  fir.wIOURefNo,
		  fir.wIOURefTable,
		  fir.wPendingAmount,
		  fir.wOrgCreditDay,
		  CASE WHEN tmp.wNewCreditDay = 0 OR wCnt <> 1 THEN fir.wOrgCreditDay ELSE tmp.wNewCreditDay END AS wNewCreditDay,
		  CASE
			  WHEN (	 tmp.wIsCertification = 'Y'
					 AND ISNULL(tmp.wCustomerIDType, '') <> ''
					 AND ISNULL(tmp.wCustomerIDNo, '') <> ''
				  )
				  AND wCnt = 1
				  AND ISNULL(tmp.wShowType, '') <> 'BG' THEN (CASE WHEN tmp.wNewCreditDay > fir.wOrgCreditDay THEN 'Y' ELSE 'N' END)
			  ELSE 'N'
		  END AS wIsUpdate,
		  CASE WHEN (tmp.wIsCertification = 'Y' AND ISNULL(tmp.wCustomerIDType, '') <> '' AND ISNULL(tmp.wCustomerIDNo, '') <> '') AND wCnt = 1 THEN 'Y' ELSE 'N' END AS wIsCertification,
		  cteUniqueTranNo.wCnt
	   FROM cteTmpResult AS tmp
	   INNER JOIN #sIOURoll AS fir ON fir.wTranNo = tmp.wTranNo
	   LEFT JOIN cteUniqueTranNo ON cteUniqueTranNo.wTranNo = tmp.wTranNo
    ) AS d
    WHERE wSeq = 1;

    INSERT INTO RollsMary.dbo.eIOUNewCreditDayUpdateHistory (   wCompNo,
										    wCageCodeIn,
										    wDate,
										    wCustomerRid,
										    wCustomerCName,
										    wCustomerIDNo,
										    wCustomerIDType,
										    wRollTranNo,
										    wOutDateTime,
										    wIOURefNo,
										    wIOURefTable,
										    wIOURefRid,
										    wPendingAmount,
										    wOrgCreditDay,
										    wNewCreditDay,
										    wIsUpdate,
										    wIsCertification
										)
    SELECT
	   sdsl.wCompNo,
	   sdsl.wCageCodeIn,
	   @pDate AS wDate,
	   sdsl.wCustomerRid,
	   ISNULL(sdsl.wCustomerCName, '') AS wCustomerCName,
	   ISNULL(sdsl.wCustomerIDNo, '') AS wCustomerIDNo,
	   ISNULL(sdsl.wCustomerIDType, '') AS wCustomerIDType,
	   sdsl.wTranNo AS wRollTranNo,
	   sdsl.wOutDateTime,
	   sdsl.wIOURefNo,
	   sdsl.wIOURefTable,
	   sdsl.wIOURefRid,
	   sdsl.wPendingAmount,
	   sdsl.wOrgCreditDay,
	   sdsl.wNewCreditDay,
	   sdsl.wIsUpdate,
	   sdsl.wIsCertification
    FROM #sToDoLst AS sdsl;

    IF (@pIsUpdate = 'Y')
    BEGIN
	   SELECT
		  ROW_NUMBER() OVER (ORDER BY wOutDateTime, wIOURefNo) AS RowNum,
		  stdl.wIOURefRid,
		  stdl.wIOURefTable,
		  stdl.wNewCreditDay
	   INTO #sDataSetLst
	   FROM #sToDoLst AS stdl
	   WHERE stdl.wIsUpdate = 'Y';

	   --SELECT * FROM #sDataSetLst AS sdsl;

	   DECLARE
		  @pRtnRowID BIGINT,
		  @pErrCode  INT,
		  @pErrMsg   NVARCHAR(200),
		  @pXML	   XML;

	   SELECT @sRecCount = COUNT(1)FROM #sDataSetLst AS sdsl;

	   WHILE (@sLoopStart <= @sRecCount)
	   BEGIN

		  SET @pXML = (   SELECT
						  eit.RowID,
						  eit.wCompNo,
						  eit.wCageCodeIn,
						  eit.wDate,
						  eit.wCurDateTime,
						  eit.wShift,
						  eit.wCounter,
						  eit.wTranType,
						  eit.wIOUType,
						  eit.wAgentCodeIn,
						  eit.wAgentCodeInRoll,
						  eit.wAgentStaff,
						  eit.wBorrower,
						  eit.wOrgDate,
						  eit.wRefNo,
						  eit.wCurrCode,
						  eit.wAmount,
						  eit.wAmount_ToNew,
						  sdsl.wNewCreditDay AS wCreditDay,
						  eit.wPenaltyRate,
						  eit.wRemark,
						  eit.wGuarantorCodeIn,
						  eit.wChqCodeIn,
						  eit.wStatus,
						  eit.wLastSettleDate,
						  eit.wTotSetAmt,
						  eit.wReferRID,
						  eit.wLinkRefNo,
						  eit.wPeriodCodeIn,
						  1000000000 AS wUpdBy,
						  @sNow AS wUpdDt,
						  eit.wReturnType,
						  eit.wAuthBy,
						  eit.wConditionType,
						  eit.wIsMthInterestIOU,
						  eit.wAgentCodeInFroze,
						  eit.wFrozeDt,
						  eit.wPenaltyRtnAmount,
						  eit.wPenaltyRtnRid,
						  eit.wCustomerRid,
						  eit.wVoidRid,
						  eit.wIsVoid,
						  eit.wCageTotal,
						  eit.wGroupTotal,
						  eit.wGroupAllTotal,
						  eit.wEliteCodeIn,
						  eit.wSettleCompNo,
						  eit.wSPIOURefNo,
						  eit.wBadDebt,
						  eit.wFxRate,
						  eit.wAmountHKD,
						  eit.wAmount_ToNewHKD,
						  eit.wTotSetAmtHKD,
						  eit.wPenaltyRtnAmountHKD,
						  eit.wToken,
						  eit.wIOUContractNo,
						  eit.wIOUContractNoAgentCodeIn,
						  eit.wCashIOUContractNo,
						  eit.wSettleInstantTranNo,
						  eit.wCheckOutDateTime,
						  eit.wBPlayRefNo,
						  eit.wFBPlayRefNo,
						  eit.wTelbSessionID,
						  eit.wSysRemark,
						  eit.wGuid,
						  eit.wRollSource,
						  eit.wRateType,
						  eit.wTelebetRid,
						  eit.wTelebetSessionID,
						  eit.wHoldStoreRate,
						  eit.wMaxIOUHoldAmt,
						  eit.wCreditAgentCodeIn,
						  eit.wRoveRefNo,
						  eit.wRoveUpdBy,
						  eit.wRoveUpdDt
					   FROM RollsMary.dbo.eIOUTran AS eit
					   INNER JOIN #sDataSetLst AS sdsl ON eit.RowID = sdsl.wIOURefRid
												   AND sdsl.wIOURefTable = 'eIOUTran'
					   WHERE sdsl.RowNum = @sLoopStart
					   FOR XML RAW('Record'), ROOT('DataSet')
				    );

		  IF @pXML IS NOT NULL
		  BEGIN
			 EXEC RollsMary.spa.SetIOUTran
				@pXML = @pXML,				   -- xml
				@pActionType = 'U',			   -- char(1)
				@pMainCompNo = 95,			   -- int
				@pMainCageCodeIn = '9500000001', -- varchar(14)
				@pMainCounter = '1',		   -- varchar(2)
				@pNonceToken = '',			   -- varchar(64)
				@pRtnTable = 'N',			   -- char(1)
				@pRtnRowID = @pRtnRowID OUTPUT,  -- bigint
				@pErrCode = @pErrCode OUTPUT,	   -- int
				@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)
		  END;

		  SET @pXML = (   SELECT
						  esit.RowID,
						  esit.wCompNo,
						  esit.wCageCodeIn,
						  esit.wDate,
						  esit.wLoanDateTime,
						  esit.wCurDateTime,
						  esit.wInputDateTime,
						  esit.wCheckOutDateTime,
						  esit.wShift,
						  esit.wCounter,
						  esit.wType,
						  esit.wTranType,
						  esit.wIOUType,
						  esit.wSite,
						  esit.wBetLocation,
						  esit.wAgentCodeIn,
						  esit.wAgentCodeInRoll,
						  esit.wAgentCodeInFroze,
						  esit.wAgentStaff,
						  esit.wGuarantorCodeIn,
						  esit.wCustomerRid,
						  esit.wOrgDate,
						  esit.wRefNo,
						  esit.wCurrCode,
						  esit.wFxRate,
						  esit.wAmountForeign,
						  esit.wAmount,
						  sdsl.wNewCreditDay AS wCreditDay,
						  esit.wPenaltyRate,
						  esit.wSysRemark,
						  esit.wRemark,
						  esit.wChqCodeIn,
						  esit.wStatus,
						  esit.wLastSettleDate,
						  esit.wTotSetAmt,
						  esit.wReferRID,
						  esit.wLinkRefNo,
						  esit.wPeriodCodeIn,
						  esit.wReturnType,
						  esit.wConditionType,
						  esit.wIsMthInterestIOU,
						  esit.wPenaltyRtnAmount,
						  esit.wPenaltyRtnRid,
						  1000000000 AS wUpdBy,
						  @sNow AS wUpdDt,
						  esit.wFrozeDt,
						  esit.wAuthBy,
						  esit.wGroupTotal,
						  esit.wGroupAllTotal,
						  esit.wIsVoid,
						  esit.wVoidRid,
						  esit.wSettleCompNo,
						  esit.wBadDebt,
						  esit.wOperateRefNo,
						  esit.wForeignRefNo,
						  esit.wForeignTourNo,
						  esit.wSettleCurrCode,
						  esit.wFxRateHKD,
						  esit.wAmountHKD,
						  esit.wTotSetAmtHKD,
						  esit.wToken,
						  esit.wGuid,
						  esit.wRollSource,
						  esit.wRateType,
						  esit.wHoldStoreRate,
						  esit.wMaxIOUHoldAmt,
						  esit.wCreditAgentCodeIn
					   FROM RollsMary.dbo.eSpecialIOUTran AS esit
					   INNER JOIN #sDataSetLst AS sdsl ON esit.RowID = sdsl.wIOURefRid
												   AND sdsl.wIOURefTable = 'eSpecialIOUTran'
					   WHERE sdsl.RowNum = @sLoopStart
					   FOR XML RAW('Record'), ROOT('DataSet')
				    );

		  IF @pXML IS NOT NULL
		  BEGIN
			 EXEC RollsMary.spa.SetSpecialIOUTran
				@pXML = @pXML,				   -- xml
				@pActionType = 'U',			   -- char(1)
				@pMainCompNo = 95,			   -- int
				@pMainCageCodeIn = '9500000001', -- varchar(14)
				@pMainCounter = '1',		   -- varchar(2)
				@pNonceToken = '',			   -- varchar(64)
				@pRtnTable = 'N',			   -- char(1)
				@pRtnRowID = @pRtnRowID OUTPUT,  -- bigint
				@pErrCode = @pErrCode OUTPUT,	   -- int
				@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

		  END;

		  SET @sLoopStart = @sLoopStart + 1;
	   END;

    END;

    IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
	   DROP TABLE #sAgentLst;
    IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
	   DROP TABLE #sCurrList;
    IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
	   DROP TABLE #sToDoLst;
    IF OBJECT_ID('tempdb..#sFirstIOURoll') IS NOT NULL
	   DROP TABLE #sFirstIOURoll;
    IF OBJECT_ID('tempdb..#sDataSetLst') IS NOT NULL
	   DROP TABLE #sDataSetLst;
    IF OBJECT_ID('tempdb..#sIOURoll') IS NOT NULL
	   DROP TABLE #sIOURoll;

END;







GO
