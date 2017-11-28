CREATE PROCEDURE [spq].[GetOperateTranDtl]
/*
	版面:	運營管理Dtl
	Remark:  用於初始化數據		@LoadOperateTranDtl,@LoadOperateTranSite,@LoadData   function

	EXEC  [spq].[GetOperateTranDtl] NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,20,''
*/
(
	@pRowID           AS BIGINT = -1,
	@pOperateTranRID  AS BIGINT = -1,
	@pAgentCodeIn	  AS VARCHAR(14) = NULL,	
	@pIntroducer	  AS VARCHAR(14) = NULL,	
	@pRefNo           AS VARCHAR(20) = NULL,
	@pEndDate         AS DATETIME2 = NULL,
	@pStatusOperate   AS VARCHAR(5) = NULL,
	@pStatusPlace     AS VARCHAR(5) = NULL,
	@pFromDateTime	  AS DATETIME2 = NULL,
	@pToDateTime	  AS DATETIME2 = NULL,
	@pHRowID          AS BIGINT = -1,

	@pPageNum		  AS INT,
	@pPageSize		  AS INT,
	@pSort			  AS VARCHAR(200) ='|wUpdDt_DESC|'
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wUpdDt_DESC|' ELSE @pSort END;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	WITH cteOperateTranSeqNo AS (
	SELECT
    	wOperateTranRID,
        wLastSeqNo = MAX(wSeqNo),
        wRolling = SUM(wRolling),
        wWinLoss = SUM(wWinLoss)
    FROM
    	eOperateTranDtl
    WHERE
    	wStatusOperate != '9'
    GROUP BY
    	wOperateTranRID
  ),
  cteData
	AS(
		SELECT	DISTINCT -- 去除重複
		otd.RowID, otd.wOperateTranRID, otd.wSeqNo, otd.wLastSectionNo,otd.wLastSectionRolling, otd.wLastSectionWinLoss, otd.wLastRolling, otd.wLastWinLoss, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, 
        otd.wDate, otd.wShift, otd.wGunterID, otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, 
        otd.wAgentCodeIn, otd.wIntroducer, otd.wRollTranNo, otd.wMutiplyPercentage, otd.wCommType, 
        otd.wCommRate, otd.wTableName, otd.wPlayType, otd.wRemark,otd.wExtRemark, otd.wStatusPlace, 
        otd.wStatusOperate, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS,
        otd.wCapitalCurrCode, otd.wCapitalFxRate, 
        otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wAmount, otd.wRolling, 
        otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, 
        otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, 
        otd.wMainDailySeqNo, otd.wInDateTime, otd.wOutDateTime,

        otd.wGunterLogin, otd.wGunterPassword, otd.wExternalAgentCodeName,
        otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv, otd.wCapitalTempRemark,
        otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv,
        otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv,
        otd.wOnTableCapitalAmt, otd.wCustBetRemark,
        otd.wCapitalTempSMSStr,

        --wAgentCode =ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName),
		--wAgentCode_Display = ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName),
		--wAgentCName = ISNULL(ma.wCName, otd.wExternalAgentCodeName),
		--mab.wAgentCode_Display AS wIntroducerAgentCode_Display,
		--p.wCName AS wUpdCName, 
		--p.wName AS wUpdEName,
        --pS.wCName AS wStartByCName,
        --pE.wCName AS wEndByCName,

        ot.wIsMainIntroduce,
		ot.wCustomerRID,
		ot.wRollingHKD AS wttlRolling,
		ot.wWinLossHKD AS wttlWinLose,
		ot.wCapitalHKD AS wttlCapital,
        wTotalCurRolling = ISNULL(seq.wRolling, 0),
        wTotalCurWinLoss = ISNULL(seq.wWinLoss, 0),
        wLastSeqCapital = otdLast.wCapital,
        wLastSeqCustCurrency = otdLast.wCustCurrCode,
        wLastSeqCapitalCurrency = otdLast.wCapitalCurrCode,
        wLastSeqCustFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv),
        wLastSeqCapitalFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv),
        wLastSeqCommRate = otdLast.wCommRate,
        --wLastSeqCustCurrencyCName = curCust.wCName,
        ----wLastSeqCapitalCurrencyCName = curCap.wCName,
		ot.wRefNo, ot.wRefNoOutside, ot.wMultiplyOutside,
        ot.wSPIOURefNo,
		ot.RowID AS wHRowID,
		ot.wCompCommRate,
        ot.wEndDate,
        ot.wIsAllowSubmitRatio,
        ot.wOccupiedPercentage,
		ot.wCompGroup,
        --wCustCName = ISNULL(c.wCustCName, ot.wCustCName),
        seq.wLastSeqNo,
        wGameSiteName = '',
        --wIntroducerAgentCName = mab.wCName,
		wNewGameSite = CAST('' AS NVARCHAR(50)),
		--wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0),
        wIsAdminMode = 'N',
		ot.wIsBPlayCutOff,
		otd.wAuthBy,
		otd.wSettleCurrCode,
		olm.wLocationGrpRid,
		(SELECT TOP 1 flw.wFollowBy
			FROM dbo.eOperateTranStaff flw 
			WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wOperateTranDtlRID = otd.RowID
			ORDER BY flw.wStartDt DESC) AS wFollower,
			CAST(NULL AS NVARCHAR) wFollowerCName,--分Db,RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
		(SELECT TOP 1   flw.wFollowBy FROM dbo.eOperateTranStaff flw 
				 WHERE (flw.wStatus = 'P' OR flw.wStatus = 'E') AND flw.wOperateTranDtlRID = otd.RowID) 
			AS wPendingFollower,
		CAST(NULL AS NVARCHAR) wPendingFollowerCName --分Db, RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]

	FROM 
		eOperateTran ot
	INNER JOIN
		eOperateTranDtl otd ON ot.RowID=otd.wOperateTranRID
    LEFT JOIN
    	cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
    LEFT JOIN
    	eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo AND otdlast.wStatusOperate != '9'-- 獲取最後一場非取消單號的本金
	-- #26556 移到Mary 的db
	--LEFT JOIN dbo.mLookUp lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite  
	LEFT JOIN [dbo].[mOperateLocationMapping] AS olm ON olm.wPlaceCode = otd.wGameSite
    WHERE (otd.RowID = @pRowID OR ISNULL(@pRowID, -1) = -1)
		AND(otd.wOperateTranRID = @pOperateTranRID OR ISNULL(@pOperateTranRID, -1) = -1)
		AND(otd.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
		AND (otd.wIntroducer = @pIntroducer OR ISNULL(@pIntroducer, '') = '')
		AND (ot.wRefNo = @pRefNo OR ISNULL(@pRefNo, '') = '')
		AND (ot.wEndDate = @pEndDate OR ISNULL(@pEndDate, '') = '')
		AND (otd.wStatusOperate = @pStatusOperate OR ISNULL(@pStatusOperate, '') = '')
		AND (otd.wStatusPlace = @pStatusPlace OR ISNULL(@pStatusPlace, '') = '')
		AND ((@pFromDateTime IS NULL OR otd.wCurDateTime >= @pFromDateTime) AND (@pToDateTime IS NULL OR otd.wCurDateTime <= @pToDateTime ))
		AND (ot.RowID = @pHRowID OR ISNULL(@pHRowID, -1) = -1)
	),
	cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
			 FROM cteData
		)
		SELECT cd.*,cc.wCnt FROM
			cteData cd,
			cteCnt cc
		--ORDER BY wUpdDt DESC  
		ORDER BY wUpdDt DESC,
		CASE WHEN CHARINDEX('|wCurDateTime_DESC|',@pSort) = 1
		  THEN wCurDateTime
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurDateTime|',@pSort)  = 1
		  THEN wCurDateTime
		  END,
		  CASE WHEN CHARINDEX('|wSeqNo_DESC|',@pSort)  = 1
		  THEN wSeqNo
		  END DESC,
		  CASE WHEN CHARINDEX('|wSeqNo|',@pSort)  = 1
		  THEN wSeqNo
		  END,
		  CASE WHEN CHARINDEX('|wRefNoOutside_DESC|',@pSort)  = 1
		  THEN wRefNoOutside
		  END DESC,
		  CASE WHEN CHARINDEX('|wRefNoOutside|',@pSort)  = 1
		  THEN wRefNoOutside
		  END,
		  CASE WHEN CHARINDEX('|wMutiplyPercentage_DESC|',@pSort)  = 1
		  THEN wMutiplyPercentage
		  END DESC,
		  CASE WHEN CHARINDEX('|wMutiplyPercentage|',@pSort)  = 1
		  THEN wMutiplyPercentage
		  END,
		  CASE WHEN CHARINDEX('|wOccupiedPercentage_DESC|',@pSort)  = 1
		  THEN wOccupiedPercentage
		  END DESC,
		  CASE WHEN CHARINDEX('|wOccupiedPercentage|',@pSort)  = 1
		  THEN wOccupiedPercentage
		  END,
		  CASE WHEN CHARINDEX('|wCapital_DESC|',@pSort)  = 1
		  THEN wCapital
		  END DESC,
		  CASE WHEN CHARINDEX('|wCapital|',@pSort)  = 1
		  THEN wCapital
		  END,
		  CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort)  = 1
		  THEN wRolling
		  END DESC,
		  CASE WHEN CHARINDEX('|wRolling|',@pSort)  = 1
		  THEN wRolling
		  END,
		  CASE WHEN CHARINDEX('|wWinLoss_DESC|',@pSort)  = 1
		  THEN wWinLoss
		  END DESC,
		  CASE WHEN CHARINDEX('|wWinLoss|',@pSort)  = 1
		  THEN wSeqNo
		  END,
		  CASE WHEN CHARINDEX('|wStatusOperate_DESC|',@pSort)  = 1
		  THEN wStatusOperate
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusOperate|',@pSort)  = 1
		  THEN wStatusOperate
		  END,
		  CASE WHEN CHARINDEX('|wStatusPlace_DESC|',@pSort)  = 1
		  THEN wStatusPlace
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusPlace|',@pSort)  = 1
		  THEN wStatusPlace
		  END,
		  CASE WHEN CHARINDEX('|wStatusSMS_DESC|',@pSort)  = 1
		  THEN wStatusSMS
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusSMS|',@pSort)  = 1
		  THEN wStatusSMS
		  END,
		  CASE WHEN CHARINDEX('|wEndDate_DESC|',@pSort)  = 1
		  THEN wEndDate
		  END DESC,
		  CASE WHEN CHARINDEX('|wEndDate|',@pSort)  = 1
		  THEN wEndDate
		  END,
		  CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  = 1
		  THEN wUpdDt
		  END DESC,
		  CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  = 1
		  THEN wStatusSMS
		  END,--More than one
		  CASE WHEN CHARINDEX('|wCurDateTime_DESC|',@pSort) > 1
		  THEN wCurDateTime
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurDateTime|',@pSort)  > 1
		  THEN wCurDateTime
		  END,
		  CASE WHEN CHARINDEX('|wSeqNo_DESC|',@pSort)  > 1
		  THEN wSeqNo
		  END DESC,
		  CASE WHEN CHARINDEX('|wSeqNo|',@pSort)  > 1
		  THEN wSeqNo
		  END,
		  CASE WHEN CHARINDEX('|wRefNoOutside_DESC|',@pSort)  > 1
		  THEN wRefNoOutside
		  END DESC,
		  CASE WHEN CHARINDEX('|wRefNoOutside|',@pSort)  > 1
		  THEN wRefNoOutside
		  END,
		  CASE WHEN CHARINDEX('|wMutiplyPercentage_DESC|',@pSort)  > 1
		  THEN wMutiplyPercentage
		  END DESC,
		  CASE WHEN CHARINDEX('|wMutiplyPercentage|',@pSort)  > 1
		  THEN wMutiplyPercentage
		  END,
		  CASE WHEN CHARINDEX('|wOccupiedPercentage_DESC|',@pSort)  > 1
		  THEN wOccupiedPercentage
		  END DESC,
		  CASE WHEN CHARINDEX('|wOccupiedPercentage|',@pSort)  > 1
		  THEN wOccupiedPercentage
		  END,
		  CASE WHEN CHARINDEX('|wCapital_DESC|',@pSort)  > 1
		  THEN wCapital
		  END DESC,
		  CASE WHEN CHARINDEX('|wCapital|',@pSort)  > 1
		  THEN wCapital
		  END,
		  CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort)  > 1
		  THEN wRolling
		  END DESC,
		  CASE WHEN CHARINDEX('|wRolling|',@pSort)  > 1
		  THEN wRolling
		  END,
		  CASE WHEN CHARINDEX('|wWinLoss_DESC|',@pSort)  > 1
		  THEN wWinLoss
		  END DESC,
		  CASE WHEN CHARINDEX('|wWinLoss|',@pSort)  > 1
		  THEN wSeqNo
		  END,
		  CASE WHEN CHARINDEX('|wStatusOperate_DESC|',@pSort)  > 1
		  THEN wStatusOperate
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusOperate|',@pSort)  > 1
		  THEN wStatusOperate
		  END,
		  CASE WHEN CHARINDEX('|wStatusPlace_DESC|',@pSort)  > 1
		  THEN wStatusPlace
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusPlace|',@pSort)  > 1
		  THEN wStatusPlace
		  END,
		  CASE WHEN CHARINDEX('|wStatusSMS_DESC|',@pSort)  > 1
		  THEN wStatusSMS
		  END DESC,
		  CASE WHEN CHARINDEX('|wStatusSMS|',@pSort)  > 1
		  THEN wStatusSMS
		  END,
		  CASE WHEN CHARINDEX('|wEndDate_DESC|',@pSort)  > 1
		  THEN wEndDate
		  END DESC,
		  CASE WHEN CHARINDEX('|wEndDate|',@pSort)  > 1
		  THEN wEndDate
		  END,
		  CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  > 1
		  THEN wUpdDt
		  END DESC,
		  CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  > 1
		  THEN wStatusSMS
		  END OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;     
END






GO


