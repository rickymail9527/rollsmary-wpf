SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranDtl_ByCustomerRID]
/*
	版面:	運營管理Dtl->相似客人營運記錄
	Remark:  

	EXEC  [spq].[GetOperateTranDtl_ByCustomerRID] 10000000010364,1,30,''
*/
(
  
	@pCustomerRID	  AS BIGINT,
	@pPageNum		  AS INT,
	@pPageSize		  AS INT,
	@pSort			  AS VARCHAR(200) =''
)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0 
		 SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

	SET @pSort = ISNULL(@pSort, '|wUpdDt_DESC|');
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
		SELECT	
		otd.RowID, otd.wOperateTranRID, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, 
        otd.wDate, otd.wShift, otd.wGunterID, otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, 
        otd.wAgentCodeIn, otd.wIntroducer, otd.wRollTranNo, otd.wMutiplyPercentage, otd.wCommType, 
        otd.wCommRate, otd.wTableName, otd.wPlayType, otd.wRemark, otd.wStatusPlace, 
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
        wCustCName = ISNULL(c.wCustCName, ot.wCustCName), --R#32099 轉mCustomer table到RollsMary_Operate @2017-5-24
		ISNULL(c.wNickName, '') AS wCustNickName,
        seq.wLastSeqNo,
        wGameSiteName = '',
        --wIntroducerAgentCName = mab.wCName,
		wNewGameSite = CAST('' AS NVARCHAR(50)),
		--wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0),
        wIsAdminMode = 'N',
		ot.wIsBPlayCutOff,
		otd.wAuthBy,
		otd.wSettleCurrCode,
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
		eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
    LEFT JOIN
    	cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
    LEFT JOIN
    	[dbo].[eOperateTranDtl] otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
	LEFT JOIN
		[dbo].[mCustomer] c ON ot.wCustomerRID = c.RowID --R#32099 轉mCustomer table到RollsMary_Operate @2017-5-24
	-- #26556 移到Mary 的db
	--LEFT JOIN dbo.mLookUp lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
    WHERE ot.wCustomerRID = @pCustomerRID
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
		ORDER BY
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
		  OPTION (RECOMPILE)
		  ;  
END




GO
