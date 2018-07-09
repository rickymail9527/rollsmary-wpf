SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    下數禮遇功能
*/
CREATE PROCEDURE [spq].[GetSuggestCompAmount] (
    @pAgentCodeIn VARCHAR(14),
    @pYearMth	   VARCHAR(6),
    @pCompAmount  NUMERIC(18, 4) OUTPUT,
	@pThisMthCompAmount  NUMERIC(18, 4) OUTPUT		 -- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
)
AS
BEGIN
    CREATE TABLE #sCommRate (
	   [wCompNo]		 INT,
	   [wCageCodeIn]	 VARCHAR(14),
	   [wRollTypeCode]	 VARCHAR(10),
	   [wPlayType]		 VARCHAR(5),
	   [wChipCode]		 VARCHAR(10),
	   [wCurrCode]		 VARCHAR(3),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wCommRate]		 DECIMAL(18, 6),
	   [wDrinkRate]	 DECIMAL(18, 6),
	   [wIsRewards] VARCHAR(1)
    );

    INSERT INTO #sCommRate EXEC [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'N'

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    ;WITH cteCurrCodeLst AS
    (
	   SELECT * FROM dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
    ),
	    cteAgentFilterData AS
    (
	   SELECT ma.wAgentCodeIn FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
    ), cteAllRollTran AS
	(
		SELECT RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime,wStatus, wShowType, wCardCode FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime,wStatus, wShowType, wCardCode FROM dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wSettleInstantTranNo, wRolling, wCurrCode, wFxRate, 
		wYear, wMonth, wSetType, wTelbSessionID
		FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArch = 'Y'
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wSettleInstantTranNo, wRolling, wCurrCode, wFxRate, 
		wYear, wMonth, wSetType, wTelbSessionID 
		FROM dbo.eRollTranDtl WITH (NOLOCK)
	),cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArch = 'Y'
	),cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wCommRate, wFxRate, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wTelbSessionID, wCardCode,
		wShowType, wTranType, wRolling, wRollType
		FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCommRate, wFxRate, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wTelbSessionID, wCardCode,
		wShowType, wTranType, wRolling, wRollType 
		FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (NOLOCK)
	)
	-- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
	, cteCurrRollFilterData AS
    (
	   SELECT
		  ert.wTranNo,
		  ert.wAgentCodeIn
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
	   WHERE ert.wStatus = 'C'
		    AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
		    AND ertdr.wRollTypeCode = 'C'
		    AND ertd.wSetType = 'KEY'
		    AND DATEDIFF(MINUTE, ert.wInDateTime, ert.wOutDateTime) >= 180
		    AND ertd.wYear = @sYear
			AND ertd.wMonth = @sMonth
	   GROUP BY ert.wTranNo,
			  ert.wAgentCodeIn
	   HAVING SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, ertd.wFxRate)) >= 300000
    ), cteCurrRollingAComm AS
    (
	   SELECT ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, 0) * ISNULL(scr.wCommRate, 0)), 0) AS wCashComm
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteCurrRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
	   LEFT JOIN #sCommRate AS scr ON scr.wCompNo = ertd.wCompNo
							    AND scr.wCageCodeIn = ertd.wCageCodeIn
							    AND scr.wAgentCodeIn = ertd.wAgentCodeIn
	   WHERE
		  --ertdr.wRollTypeCode = 'C'
		  ISNULL(ertd.wSettleInstantTranNo, '') = ''
		  --AND ISNULL(ert.wShowType, '') IN ( '', 'BX' )
		  --AND ert.wAgentCodeIn = @pAgentCodeIn
		  --AND ertd.wYear + ertd.wMonth = @pYearMth
		  AND scr.wRollTypeCode = 'C'
    --  GROUP BY
    --ertd.wAgentCodeIn

    ), cteCurrInstantComm AS
    (
	   SELECT ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(estids.wCommRate, 0) * ISNULL(estids.wFxRate, cteCurrCodeLst.wFxRate)), 0) AS wInstantComm
	   FROM cteAllSettleTranInstantDtlSum AS [estids]
	   INNER JOIN cteAllRollTranDtl AS ertd ON ertd.wSettleInstantTranNo = estids.wSettleTranNo
									  AND estids.wSettleCompNo = ertd.wCompNo
									  AND (	estids.wSettleCageCodeIn = ertd.wCageCodeIn
											OR (ISNULL(estids.wSettleCageCodeIn, '') = '')
										 )
									  AND ertd.wCurrCode = estids.wCurrCode
									  AND ISNULL(ertd.wTelbSessionID, '') = ISNULL(CAST(estids.wTelbSessionID AS VARCHAR(35)), '')
	   INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN cteCurrRollFilterData ON cteCurrRollFilterData.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
										   AND ertdr.wRollTypeCode = 'C'
	   INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
								   AND ert.wCardCode = estids.wCardCode
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = estids.wCurrCode
	   WHERE estids.wShowType IN ('A', 'BX', 'E')
		    AND estids.wTranType = 'D'
		    AND estids.wRollType = 'C'
		    AND estids.wRolling > 0
		    AND estids.wCommRate > 0
		    AND ertd.wRolling > 0
		    AND ertdr.wRollRatio > 0
		    --AND ertd.wAgentCodeIn = @pAgentCodeIn
		    AND ertd.wYear = @sYear
			AND ertd.wMonth = @sMonth
    --  GROUP BY
    --ertd.wAgentCodeIn

    ),cteCurrCashCaptialRatio AS
    (
	   SELECT
		  SUM(ISNULL(ertd.wRolling, 0) * cteCurrCodeLst.wFxRate) AS wCapital,
		  SUM(ISNULL(ertdr.wRollRatio, 0) * cteCurrCodeLst.wFxRate) AS wCashRoll,
		  CASE
			  WHEN SUM(ertd.wRolling * cteCurrCodeLst.wFxRate) <> 0 THEN (SUM(ertdr.wRollRatio * cteCurrCodeLst.wFxRate) / SUM(ertd.wRolling * cteCurrCodeLst.wFxRate))
			  ELSE 0
		  END AS wCashCaptialRatio
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteCurrRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
	   LEFT JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
    --WHERE
    --ertd.wSetType = 'KEY'
    --AND ertdr.wRollTypeCode = 'C'
    --AND ISNULL(ert.wShowType, '') IN ( '', 'BX' )
    --AND ert.wAgentCodeIn = @pAgentCodeIn
    --AND ertd.wYear + ertd.wMonth = @pYearMth
    --  GROUP BY
    --ertd.wAgentCodeIn

    ), cteAllCustWinLossTran AS 
	(
		SELECT RowID, wWinLoss, wRollTranNo, wCompNo, wCageCodeIn, wDate, wEndTime, wCurrCode 
		FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wWinLoss, wRollTranNo, wCompNo, wCageCodeIn, wDate, wEndTime, wCurrCode  
		FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK) WHERE @sUseArch = 'Y'
	), cteCurrLossTran AS
    (
	   SELECT SUM(ISNULL(ecwlt.wWinLoss, 0) * cteCurrCodeLst.wFxRate) AS wWinLoss
	   FROM cteAllCustWinLossTran AS ecwlt
	   INNER JOIN cteCurrRollFilterData AS ert ON ecwlt.wRollTranNo = ert.wTranNo
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wCompNo = ecwlt.wCompNo
									  AND msp.wCageCodeIn = ecwlt.wCageCodeIn
									  AND ecwlt.wDate
									  BETWEEN msp.wStartDate AND ecwlt.wEndTime
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ecwlt.wCurrCode
	   WHERE ecwlt.wWinLoss < 0
		    --AND ert.wAgentCodeIn = @pAgentCodeIn
		    AND msp.wYear = @sYear
			AND msp.wMonth = @sMonth
    --  GROUP BY
    --ert.wAgentCodeIn

    ),cteCurCashLoss AS
    (
	   SELECT
		  cteCurrCashCaptialRatio.wCapital,
		  cteCurrCashCaptialRatio.wCashRoll,
		  cteCurrCashCaptialRatio.wCashCaptialRatio,
		  cteCurrLossTran.wWinLoss,
		  (cteCurrLossTran.wWinLoss * cteCurrCashCaptialRatio.wCashCaptialRatio) * -1 AS wCashLoss
	   FROM cteCurrCashCaptialRatio,
		   cteCurrLossTran
    ),cteRollFilterData AS
    (
	   SELECT
		  ert.wTranNo,
		  ert.wAgentCodeIn
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
	   WHERE ert.wStatus = 'C'
		    AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
		    AND ertdr.wRollTypeCode = 'C'
		    AND ertd.wSetType = 'KEY'
		    AND DATEDIFF(MINUTE, ert.wInDateTime, ert.wOutDateTime) >= 180
		    -- AND ertd.wYear = @sYear
			-- AND ertd.wMonth = @sMonth
	   GROUP BY ert.wTranNo,
			  ert.wAgentCodeIn
	   HAVING SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, ertd.wFxRate)) >= 300000
    ), cteRollingAComm AS
    (
	   SELECT ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, 0) * ISNULL(scr.wCommRate, 0)), 0) AS wCashComm
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
	   LEFT JOIN #sCommRate AS scr ON scr.wCompNo = ertd.wCompNo
							    AND scr.wCageCodeIn = ertd.wCageCodeIn
							    AND scr.wAgentCodeIn = ertd.wAgentCodeIn
	   WHERE
		  --ertdr.wRollTypeCode = 'C'
		  ISNULL(ertd.wSettleInstantTranNo, '') = ''
		  --AND ISNULL(ert.wShowType, '') IN ( '', 'BX' )
		  --AND ert.wAgentCodeIn = @pAgentCodeIn
		  --AND ertd.wYear + ertd.wMonth = @pYearMth
		  AND scr.wRollTypeCode = 'C'
    --  GROUP BY
    --ertd.wAgentCodeIn

    ),cteInstantComm AS
    (
	   SELECT ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(estids.wCommRate, 0) * ISNULL(estids.wFxRate, cteCurrCodeLst.wFxRate)), 0) AS wInstantComm
	   FROM cteAllSettleTranInstantDtlSum AS [estids]
	   INNER JOIN cteAllRollTranDtl AS ertd ON ertd.wSettleInstantTranNo = estids.wSettleTranNo
									  AND estids.wSettleCompNo = ertd.wCompNo
									  AND (	estids.wSettleCageCodeIn = ertd.wCageCodeIn
											OR (ISNULL(estids.wSettleCageCodeIn, '') = '')
										 )
									  AND ertd.wCurrCode = estids.wCurrCode
									  AND ISNULL(ertd.wTelbSessionID, '') = ISNULL(CAST(estids.wTelbSessionID AS VARCHAR(35)), '')
	   INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN cteRollFilterData ON cteRollFilterData.wTranNo = ertd.wTranNo
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
										   AND ertdr.wRollTypeCode = 'C'
	   INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
								   AND ert.wCardCode = estids.wCardCode
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = estids.wCurrCode
	   WHERE estids.wShowType IN ('A', 'BX', 'E')
		    AND estids.wTranType = 'D'
		    AND estids.wRollType = 'C'
		    AND estids.wRolling > 0
		    AND estids.wCommRate > 0
		    AND ertd.wRolling > 0
		    AND ertdr.wRollRatio > 0
		    --AND ertd.wAgentCodeIn = @pAgentCodeIn
		    -- AND ertd.wYear = @sYear
			-- AND ertd.wMonth = @sMonth
    --  GROUP BY
    --ertd.wAgentCodeIn

    ),cteCashCaptialRatio AS
    (
	   SELECT
		  SUM(ISNULL(ertd.wRolling, 0) * cteCurrCodeLst.wFxRate) AS wCapital,
		  SUM(ISNULL(ertdr.wRollRatio, 0) * cteCurrCodeLst.wFxRate) AS wCashRoll,
		  CASE
			  WHEN SUM(ertd.wRolling * cteCurrCodeLst.wFxRate) <> 0 THEN (SUM(ertdr.wRollRatio * cteCurrCodeLst.wFxRate) / SUM(ertd.wRolling * cteCurrCodeLst.wFxRate))
			  ELSE 0
		  END AS wCashCaptialRatio
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN cteRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
	   LEFT JOIN cteAllRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
    --WHERE
    --ertd.wSetType = 'KEY'
    --AND ertdr.wRollTypeCode = 'C'
    --AND ISNULL(ert.wShowType, '') IN ( '', 'BX' )
    --AND ert.wAgentCodeIn = @pAgentCodeIn
    --AND ertd.wYear + ertd.wMonth = @pYearMth
    --  GROUP BY
    --ertd.wAgentCodeIn

    ),
	    cteLossTran AS
    (
	   SELECT SUM(ISNULL(ecwlt.wWinLoss, 0) * cteCurrCodeLst.wFxRate) AS wWinLoss
	   FROM cteAllCustWinLossTran AS ecwlt
	   INNER JOIN cteRollFilterData AS ert ON ecwlt.wRollTranNo = ert.wTranNo
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wCompNo = ecwlt.wCompNo
									  AND msp.wCageCodeIn = ecwlt.wCageCodeIn
									  AND ecwlt.wDate
									  BETWEEN msp.wStartDate AND ecwlt.wEndTime
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ecwlt.wCurrCode
	   WHERE ecwlt.wWinLoss < 0
		    --AND ert.wAgentCodeIn = @pAgentCodeIn
		    -- AND msp.wYear = @sYear
			-- AND msp.wMonth = @sMonth
    --  GROUP BY
    --ert.wAgentCodeIn

    ),cteCashLoss AS
    (
	   SELECT
		  cteCashCaptialRatio.wCapital,
		  cteCashCaptialRatio.wCashRoll,
		  cteCashCaptialRatio.wCashCaptialRatio,
		  cteLossTran.wWinLoss,
		  (cteLossTran.wWinLoss * cteCashCaptialRatio.wCashCaptialRatio) * -1 AS wCashLoss
	   FROM cteCashCaptialRatio,
		   cteLossTran
    ),cteCurrCompAmount AS (
		SELECT
		   --@pAgentCodeIn AS wAgentCodeIn,
		   --@pYearMth AS wYearMth,
		   --ISNULL(cteCurCashLoss.wCapital, 0) AS wCapital,
		   --ISNULL(cteCurCashLoss.wCashRoll, 0) AS wCashRoll,
		   --ISNULL(cteCurCashLoss.wCashCaptialRatio, 0) AS wCashCaptialRatio,
		   --ISNULL(cteCurCashLoss.wWinLoss, 0) AS wWinLoss,
		   --ISNULL(cteCurCashLoss.wCashLoss, 0) AS wCashLoss,
		   --ISNULL(cteCurrRollingAComm.wCashComm, 0) AS wCashComm,
		   --ISNULL(cteCurrInstantComm.wInstantComm, 0) AS wInstantComm,
		   ISNULL((ISNULL(cteCurCashLoss.wCashLoss, 0) - (ISNULL(cteCurrRollingAComm.wCashComm, 0) + ISNULL(cteCurrInstantComm.wInstantComm, 0))) * 0.001, 0) AS wCurrCompAmount /*AS wCompAmount*/
		FROM cteCurCashLoss,
			cteCurrRollingAComm,
			cteCurrInstantComm
		
	)
    --SELECT * FROM cteCurrCashCaptialRatio; DROP TABLE #sCommRate; RETURN
     SELECT
			   --@pAgentCodeIn AS wAgentCodeIn,
			   --@pYearMth AS wYearMth,
			   --ISNULL(cteCashLoss.wCapital, 0) AS wCapital,
			   --ISNULL(cteCashLoss.wCashRoll, 0) AS wCashRoll,
			   --ISNULL(cteCashLoss.wCashCaptialRatio, 0) AS wCashCaptialRatio,
			   --ISNULL(cteCashLoss.wWinLoss, 0) AS wWinLoss,
			   --ISNULL(cteCashLoss.wCashLoss, 0) AS wCashLoss,
			   --ISNULL(cteRollingAComm.wCashComm, 0) AS wCashComm,
			   --ISNULL(cteInstantComm.wInstantComm, 0) AS wInstantComm,
			   @pCompAmount = ISNULL((ISNULL(cteCashLoss.wCashLoss, 0) - (ISNULL(cteRollingAComm.wCashComm, 0) + ISNULL(cteInstantComm.wInstantComm, 0))) * 0.001, 0), /*AS wCompAmount*/
			   @pThisMthCompAmount = cteCurrCompAmount.wCurrCompAmount					-- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
			FROM cteCashLoss,
				cteRollingAComm,
				cteInstantComm,
				cteCurrCompAmount;

    DROP TABLE #sCommRate;
END;





GO
