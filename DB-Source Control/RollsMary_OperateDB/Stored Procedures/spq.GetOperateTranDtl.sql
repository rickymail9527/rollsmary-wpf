SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetOperateTranDtl]
/*
	版面:	運營管理Dtl
	Remark:  用於初始化數據		@LoadOperateTranDtl,@LoadOperateTranSite,@LoadData   function

	EXEC  [spq].[GetOperateTranDtl] NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,20,''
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
	@pSectionNo       AS INT = 0, -- 如果沒傳的話,就獲取最後一局的

	@pPageNum		  AS INT,
	@pPageSize		  AS INT,
	@pSort			  AS VARCHAR(200) ='|wUpdDt_DESC|'
)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0 
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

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
  ),cteOperateTranDtlCapitalMaxStep AS(
    SELECT otdc.wOperateTranDtlRID,otdc.wSectionNo,MAX(otdc.wStep) AS wStep
	FROM dbo.eOperateTranDtlCapital otdc
	WHERE (otdc.wOperateTranDtlRID = @pRowID OR ISNULL(@pRowID, -1) = -1) AND
	      (otdc.wSectionNo = @pSectionNo OR ISNULL(@pSectionNo, -1) = -1)
	GROUP BY otdc.wOperateTranDtlRID,otdc.wSectionNo
  ),cteOperateTranDtlRealCapital AS(
    SELECT otdc.wOperateTranDtlRID,otdc.wSectionNo,otdc.wCurCapital AS wRealCapital
	FROM dbo.eOperateTranDtlCapital otdc
	INNER JOIN cteOperateTranDtlCapitalMaxStep otdcmax ON otdcmax.wOperateTranDtlRID = otdc.wOperateTranDtlRID AND otdcmax.wSectionNo = otdc.wSectionNo AND otdcmax.wStep = otdc.wStep
	WHERE (otdc.wOperateTranDtlRID = @pRowID OR ISNULL(@pRowID, -1) = -1) AND
	      (otdc.wSectionNo = @pSectionNo OR ISNULL(@pSectionNo, -1) = -1)
  ),
  cteData
	AS(
		SELECT	DISTINCT -- 去除重複
		otd.RowID, otd.wOperateTranRID, otd.wSeqNo, otd.wLastSectionNo,otd.wLastSectionRolling, otd.wLastSectionWinLoss, otd.wLastRolling, otd.wLastWinLoss, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, 
        otd.wDate, otd.wShift, otd.wGunterID, otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, 
        otd.wAgentCodeIn, otd.wIntroducer, otd.wRollTranNo, otd.wMutiplyPercentage, otd.wCommType,otd.wCommDay,
        otd.wCommRate, otd.wTableName, otd.wPlayType, otd.wRemark,otd.wExtRemark, otd.wStatusPlace, 
        (CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN (CASE WHEN otd.wStatusOperate = '11' THEN '11' ELSE '10' END) ELSE otd.wStatusOperate END) AS wStatusOperate, --如果單沒結算，以前局顯示已經離場，否則為已結算 --2017-04-14 excel營運系統20170405
		otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS,
        otd.wCapitalCurrCode, otd.wCapitalFxRate, 
        otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otds.wAmount, otd.wRolling, -- #35269 2017-07-20 (結算金額)otd.wAmount -->otds.wAmount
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

		otds.wOnTableCapitalAmt AS wLastSectionOnTableCapitalAmt,--當前局的開場本金
		otd.wWinLoss AS wTotalWinLoss, --當場的Total上下數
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
        wCustCName = ISNULL(c.wCustCName, ot.wCustCName),  --客人轉Db到RollsMary_Operate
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
		wFollower = CAST((SELECT  CAST( t.wFollowBy AS VARCHAR(200) ) + ',' FROM (SELECT wFollowBy  FROM eOperateTranStaff WHERE ( wStatus = 'O' OR wStatus = 'F') AND wOperateTranDtlRID = otd.RowID )
			 AS t FOR XML PATH('')) AS VARCHAR(200)) ,	
			CAST(NULL AS NVARCHAR) wFollowerCName,--分Db,RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
		--(SELECT TOP 1   flw.wFollowBy FROM dbo.eOperateTranStaff flw 
		--		 WHERE (flw.wStatus = 'P' OR flw.wStatus = 'E') AND flw.wOperateTranDtlRID = otd.RowID) AS wPendingFollower,
		
		wPendingFollower = CAST((SELECT  CAST( t.wFollowBy AS VARCHAR(200) ) + ',' FROM (SELECT wFollowBy  FROM eOperateTranStaff WHERE ( wStatus = 'P' OR wStatus = 'E') AND wOperateTranDtlRID = otd.RowID )
			AS t 	FOR XML PATH('')) AS VARCHAR(200))	,		
		CAST(NULL AS NVARCHAR) wPendingFollowerCName --分Db, RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
		,CAST(CASE WHEN ISNULL(@pRowID,0) > 0 THEN ( 
			CASE WHEN (SELECT COUNT(0) FROM dbo.eOperateTranDtlCapital AS otdc WHERE otdc.wOperateTranRID = ot.RowID AND otdc.wOperateTranDtlRID = otd.RowID AND otdc.wSectionNo = otd.wLastSectionNo AND otdc.wType = 'OPEN') > 0
			THEN 1 ELSE 0 END
		) ELSE 0 END AS BIT) AS wIsOpened,  --判斷是否開過場 20170327
		(CASE WHEN otdsl.RowID IS NULL THEN NULL ELSE otdsl.wCapital END) AS wLastSecondCapital, --上一局的本金，不算上下數 --2017-04-13 用來貨人本金
		(CASE WHEN otdsl.RowID IS NULL THEN NULL ELSE otdsl.wRolling END) AS wLastSecondRolling, --上一局的轉碼數
		(CASE WHEN otdsl.RowID IS NULL THEN NULL ELSE otdsl.wWinLoss END) AS wLastSecondWinLoss, --上一局的上下數
		otd.wIntroduceRemark, --來貨人備註
		otds.wSectionNo AS wSectionNo, --當前局
		otds.wCapital AS wCurSectionCapital, --當前局的本金 --2017-04-14
		otds.wRolling AS wCurSectionRolling, --當前局的轉碼數 --2017-04-14
		otds.wWinLoss AS wCurSectionWinLoss, --當前局的上下數 --2017-04-14
		otds.wRemark AS wCurSectionRemark, --當前局的備註 --2017-04-14
		otds.wOnTableCapitalAmt AS wCurSectionOnTableCapitalAmt, --當前局的出碼本金 --2017-04-14
		(CASE WHEN otd.wSeqNo = 1 THEN '' ELSE (CASE WHEN ISNULL(otds.wOpenAmountStr,'') = '' THEN dbo.fnGetOpSMSOpenAmountStr(otds.wOperateTranDtlRID,otds.wSectionNo) ELSE otds.wOpenAmountStr END) END) AS wOpenAmountStr, --開工金額 R#31279 2017-05-08
		otds.wOrgCapital AS wCurSectionOrgCapital, --當前局的本金（不算上下數） --2017-07-14
		otds.wCompCapital AS wCurSectionCompCapital, --當前局的本金（這個本金有點特殊,如果有修改佔成的話,需要拿eOperateTranDtlCapital裡面最後一局離場的wCurCapital加修改佔成的加彩） --2017-07-14
		otdc.wRealCapital AS wCurSectionRealCapital ,--2017-07-16 當前局表eOperateTranDtlCapital中的wCurCapital,這個數是所有的加彩，加本金，上下數都會影響到的
		ot.wFaceGroupGuid,		-- Task #35270  OP#4531營運相片FILTER  增加刪除功能 20170809
		c.wNickName as wCustNickName,
		otd.[wSeatID]    --OP#23439, OPSMAN 的場面訊息, 增加一個"座位" 的數據
	FROM 
		eOperateTran ot
	INNER JOIN
		eOperateTranDtl otd ON ot.RowID=otd.wOperateTranRID
    LEFT JOIN
    	cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
    LEFT JOIN
    	eOperateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo AND otdlast.wStatusOperate != '9'-- 獲取最後一場非取消單號的本金
	LEFT JOIN 
	    [dbo].[eOperateTranDtlSection] otds ON otds.wOperateTranDtlRID = otd.RowID AND ((ISNULL(@pSectionNo,0) <= 0 AND otds.wSectionNo = otd.wLastSectionNo) OR (ISNULL(@pSectionNo,0) > 0 AND otds.wSectionNo = ISNULL(@pSectionNo,0)))
	LEFT JOIN
		dbo.eOperateTranDtlSection otdsl ON otdsl.wOperateTranDtlRID = otd.RowID AND otdsl.wSectionNo = otd.wLastSectionNo - 1 --為了取上一局的本金，轉碼數，上下數
	LEFT JOIN 
	    cteOperateTranDtlRealCapital otdc ON otdc.wOperateTranDtlRID = otd.RowID AND ((ISNULL(@pSectionNo,0) <= 0 AND otdc.wSectionNo = otd.wLastSectionNo) OR (ISNULL(@pSectionNo,0) > 0 AND otdc.wSectionNo = ISNULL(@pSectionNo,0)))
    LEFT JOIN 
		[dbo].[mCustomer]  c ON ot.wCustomerRID = c.RowID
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
		  FETCH NEXT @pPageSize ROWS ONLY
		  OPTION (RECOMPILE);    
END








GO
