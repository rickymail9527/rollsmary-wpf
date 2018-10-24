CREATE PROCEDURE [spq].[OPDB_GetOperateRollingForCounter]
/*
 版面：轉碼->柜數表->詳情

*/
	@pCompNo		AS INT,
	@pDate			AS DATETIME,
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS varchar(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);
	
	SET @pMsg = 'OK';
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
	),cteView
	AS(
		select	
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
        
			wAgentCode = otd.wExternalAgentCodeName,--ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName)
			wAgentCode_Display = otd.wExternalAgentCodeName,--ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName)
			wAgentCName = otd.wExternalAgentCodeName,--ISNULL(ma.wCName, otd.wExternalAgentCodeName)
			CONVERT(NVARCHAR(30),'') as wIntroducerAgentCode_Display,--mab.wAgentCode_Display
			CONVERT(NVARCHAR(30),'') as wUpdCName, --p.wCName
			CONVERT(NVARCHAR(40),'') as wUpdEName,--p.wName
			CONVERT(NVARCHAR(30),'') as wStartByCName,--pS.wCName
			CONVERT(NVARCHAR(30),'') AS wEndByCName,--pE.wCName
        
			ot.wIsMainIntroduce,
			ot.wCustomerRID,
			ot.wRollingHKD as wttlRolling,
			ot.wWinLossHKD as wttlWinLose,
			ot.wCapitalHKD as wttlCapital,
			wTotalCurRolling = ISNULL(seq.wRolling, 0),
			wTotalCurWinLoss = ISNULL(seq.wWinLoss, 0),
			wLastSeqCapital = otdLast.wCapital,
			wLastSeqCustCurrency = otdLast.wCustCurrCode,
			wLastSeqCapitalCurrency = otdLast.wCapitalCurrCode,
			wLastSeqCustFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv),
			wLastSeqCapitalFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv),
			wLastSeqCommRate = otdLast.wCommRate,
			wLastSeqCustCurrencyCName = CONVERT(NVARCHAR(20),''),--curCust.wCName
			wLastSeqCapitalCurrencyCName = CONVERT(NVARCHAR(20),''),--curCap.wCName
			ot.wRefNo, ot.wRefNoOutside, ot.wMultiplyOutside,
			ot.wSPIOURefNo,
			ot.RowID as wHRowID,
			ot.wCompCommRate,
			ot.wEndDate,
			ot.wIsAllowSubmitRatio,
			ot.wOccupiedPercentage,
			ot.wCompGroup,
			wCustCName = ot.wCustCName,--ISNULL(c.wCustCName, ot.wCustCName)
			seq.wLastSeqNo,
			wGameSiteName = lu.wTitle,
			wIntroducerAgentCName = CONVERT(NVARCHAR(30),''),--mab.wCName
			wNewGameSite = CAST('' AS NVARCHAR(50)),
			wHaveStaff = CONVERT(smallint, 0),--ISNULL(comp.wHavePlaceStaff, 0)
			wIsAdminMode = 'N',
			ot.wIsBPlayCutOff,
			otd.wAuthBy
		From 
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		LEFT JOIN
    		eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
		--LEFT Join 
		--	mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn
		--LEFT Join 
		--	mAgent as mab on otd.wIntroducer=mab.wAgentCodeIn
		--Left Join 
  --  		mUsr p on p.RowId = otd.wUpdBy
		--Left Join 
  --  		mUsr pS on pS.RowId = otd.wStartBy
		--Left Join 
  --  		mUsr pE on pE.RowId = otd.wEndBy
		--LEFT JOIN
  --  		mCustomer c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A'
		LEFT JOIN
    		mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		--LEFT JOIN
  --  		mCurrency curCust ON curCust.wCurrCode = otdLast.wCustCurrCode
		--LEFT JOIN
  --  		mCurrency curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode
		--LEFT JOIN
  --  		mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
		),cteData 
		AS
		(
			SELECT  ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCurDateTime DESC) AS wRowNum,RowID,wCurDateTime,wSeqNo,wGameSiteName,
			wAgentCode_Display,wAgentCName,--ma.wAgentCodeIn
			wIntroducerAgentCName,--mab.wIntroducer
				wRefNo,wMutiplyPercentage,wCapital,wRolling,wWinLoss,wStatusOperate,wStatusPlace,wEndDate,wDate,wCompNo,
				wUpdCName,--otd.wUpdBy
				wAgentCodeIn,wIntroducer,wUpdBy,--key
				wUpdDt,(CASE WHEN ((wStatusOperate = '2' AND wStatusPlace = '2') OR
							wStatusOperate = '3' OR wStatusOperate = '5' OR
						((wStatusOperate = '4' OR wStatusOperate = '6') AND wStatusPlace = '1'))
						THEN '1'
						WHEN ((wStatusOperate = '4' AND wStatusPlace = '2') OR (wStatusOperate = '9'))
							THEN '3'
               
						WHEN((wStatusOperate = '6' AND wStatusPlace = '2') OR wStatusOperate = '10')
							THEN '4'
						WHEN (wStatusOperate = '11') 
							THEN '5'
               
						ELSE '2' END) 
					AS wGameStatus 
			FROM cteView  
			WHERE (@pCompNo = 0 OR wCompNo = @pCompNo) AND
				 (@pDate IS NULL OR wDate = @pDate)
			),cteCnt 
			AS(
			SELECT COUNT(RowID) AS  wCnt
			FROM cteData
			)
		SELECT *
		FROM cteData,cteCnt
		ORDER BY wRowNum
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY;
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH