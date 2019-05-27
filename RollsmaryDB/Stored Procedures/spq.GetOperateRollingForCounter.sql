SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateRollingForCounter]
	/*
	版面:	轉碼-->櫃數表-->月息存/取單總數，轉碼-->營運櫃數表-->轉碼總數
	Remark: 這個sp有涉及到Operate分db,
			相關sp: RollsMary-->OP_GetValue_GetOperateRollingForCounter
				    RollsMary_Operate-->OPDB_GetOperateRollingForCounter,OPDB_GetValue_GetOperateRollingForCounter
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS Varchar(14), -- --2017-4-28 加上wCageCodeIn
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10), ----2017-4-28  R#30371 加上wLineGrp處理
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS varchar(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @sLineGrpLst TABLE --2017-4-26  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	DECLARE @sYearMth	AS VARCHAR(6)= CONVERT(varchar(6),@pDate,112 ),
			@sCounterExcludeLineGrp		AS NVARCHAR(10),
			@sInclude AS SMALLINT

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);
	
	SET @pMsg = 'OK';

	SELECT  TOP 1 @sYearMth = CONCAT(MS.wYear,MS.wMonth) 
		FROM dbo.mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND
		@pCageCodeIn = MS.wCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp --2017-4-28  R#30371 加上wLineGrp處理
		FROM dbo.mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND
		MC.wCageCodeIn = @pCageCodeIn AND
		(MC.wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth  ) AND
		MC.wLineGrp = '' --2017-4-28  R#30371 加上wLineGrp處理
	ORDER BY MC.wEffectYearMth; --2017-4-28 舊版有加上

	IF (@pLineGrp = '') --2017-4-28  R#30371 加上wLineGrp處理
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',') Where item!='';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	

	;WITH cteAllOperateTran AS (
		  SELECT eot.wIsMainIntroduce, eot.wCustomerRID, eot.wRollingHKD, eot.wWinLossHKD, eot.wCapitalHKD, eot.wRefNo, eot.wRefNoOutside, eot.wMultiplyOutside, eot.wSPIOURefNo,
		  eot.RowID, eot.wCompCommRate, eot.wEndDate, eot.wIsAllowSubmitRatio, eot.wOccupiedPercentage, eot.wCompGroup, eot.wCustCName, eot.wIsBPlayCutOff, eot.wAgentCodeIn 
		  FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wIsMainIntroduce, vot.wCustomerRID, vot.wRollingHKD, vot.wWinLossHKD, vot.wCapitalHKD, vot.wRefNo, vot.wRefNoOutside, vot.wMultiplyOutside, vot.wSPIOURefNo,
		--   vot.RowID, vot.wCompCommRate, vot.wEndDate, vot.wIsAllowSubmitRatio, vot.wOccupiedPercentage, vot.wCompGroup, vot.wCustCName, vot.wIsBPlayCutOff, vot.wAgentCodeIn 
		--   FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranDtl AS (
			 SELECT eotd.RowID, eotd.wOperateTranRID, eotd.wSeqNo, eotd.wCompNo, eotd.wCageCodeIn, eotd.wCurDateTime, 
				   eotd.wDate, eotd.wShift, eotd.wGunterID, eotd.wPeriodCodeIn, eotd.wGameSite, eotd.wGameSiteTax, 
				   eotd.wAgentCodeIn, eotd.wIntroducer, eotd.wRollTranNo, eotd.wMutiplyPercentage, eotd.wCommType, 
				   eotd.wCommRate, eotd.wTableName, eotd.wPlayType, eotd.wRemark, eotd.wStatusPlace, 
				   eotd.wStatusOperate, eotd.wStatusSMS, eotd.wCapital, eotd.wCapitalTemp, eotd.wCapitalTempSMS,
				   eotd.wCapitalCurrCode, eotd.wCapitalFxRate, 
				   eotd.wCustAmount, eotd.wCustCurrCode, eotd.wCustFxRate, eotd.wAmount, eotd.wRolling, 
				   eotd.wWinLoss, eotd.wUpdBy, eotd.wUpdDt, 
				   eotd.wStartBy, eotd.wEndBy, eotd.wSendAgentSMS, eotd.wOpenBalance, eotd.wOpenBalanceRemark, 
				   eotd.wMainDailySeqNo, eotd.wInDateTime, eotd.wOutDateTime,        
				   eotd.wGunterLogin, eotd.wGunterPassword, eotd.wExternalAgentCodeName,
				   eotd.wFollowStaff, eotd.wCapitalFxRateDiv, eotd.wCustFxRateDiv, eotd.wCapitalTempRemark,
				   eotd.wCustToCompFxRate, eotd.wCustToCompFxRateDiv,
				   eotd.wCapitalToCompFxRate, eotd.wCapitalToCompFxRateDiv,
				   eotd.wOnTableCapitalAmt, eotd.wCustBetRemark,
				   eotd.wCapitalTempSMSStr, eotd.wAuthBy 
			 FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT votd.RowID, votd.wOperateTranRID, votd.wSeqNo, votd.wCompNo, votd.wCageCodeIn, votd.wCurDateTime, 
			-- 	   votd.wDate, votd.wShift, votd.wGunterID, votd.wPeriodCodeIn, votd.wGameSite, votd.wGameSiteTax, 
			-- 	   votd.wAgentCodeIn, votd.wIntroducer, votd.wRollTranNo, votd.wMutiplyPercentage, votd.wCommType, 
			-- 	   votd.wCommRate, votd.wTableName, votd.wPlayType, votd.wRemark, votd.wStatusPlace, 
			-- 	   votd.wStatusOperate, votd.wStatusSMS, votd.wCapital, votd.wCapitalTemp, votd.wCapitalTempSMS,
			-- 	   votd.wCapitalCurrCode, votd.wCapitalFxRate, 
			-- 	   votd.wCustAmount, votd.wCustCurrCode, votd.wCustFxRate, votd.wAmount, votd.wRolling, 
			-- 	   votd.wWinLoss, votd.wUpdBy, votd.wUpdDt, 
			-- 	   votd.wStartBy, votd.wEndBy, votd.wSendAgentSMS, votd.wOpenBalance, votd.wOpenBalanceRemark, 
			-- 	   votd.wMainDailySeqNo, votd.wInDateTime, votd.wOutDateTime,        
			-- 	   votd.wGunterLogin, votd.wGunterPassword, votd.wExternalAgentCodeName,
			-- 	   votd.wFollowStaff, votd.wCapitalFxRateDiv, votd.wCustFxRateDiv, votd.wCapitalTempRemark,
			-- 	   votd.wCustToCompFxRate, votd.wCustToCompFxRateDiv,
			-- 	   votd.wCapitalToCompFxRate, votd.wCapitalToCompFxRateDiv,
			-- 	   votd.wOnTableCapitalAmt, votd.wCustBetRemark,
			-- 	   votd.wCapitalTempSMSStr, votd.wAuthBy 
			--  FROM arch.vwOperateTranDtl AS votd
	),
	cteOperateTranSeqNo AS (
		SELECT
    		otd.wOperateTranRID,
			wLastSeqNo = MAX(otd.wSeqNo),
			wRolling = SUM(otd.wRolling),
			wWinLoss = SUM(otd.wWinLoss)
		FROM
    		cteAllOperateTranDtl otd
		WHERE
    		otd.wStatusOperate != '9'
		GROUP BY
    		otd.wOperateTranRID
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
        
		    ma.wLineGrp, ma.wViewGrp, --2017-4-28  R#30371 加上wLineGrp處理
			wAgentCode =ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName),
			wAgentCode_Display = ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName),
			wAgentCName = ISNULL(ma.wCName, otd.wExternalAgentCodeName),
			mab.wAgentCode_Display as wIntroducerAgentCode_Display,
			p.wCName as wUpdCName, p.wName as wUpdEName,
			pS.wCName as wStartByCName,
			pE.wCName AS wEndByCName,
        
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
			wLastSeqCustCurrencyCName = curCust.wCName,
			wLastSeqCapitalCurrencyCName = curCap.wCName,
			ot.wRefNo, ot.wRefNoOutside, ot.wMultiplyOutside,
			ot.wSPIOURefNo,
			ot.RowID as wHRowID,
			ot.wCompCommRate,
			ot.wEndDate,
			ot.wIsAllowSubmitRatio,
			ot.wOccupiedPercentage,
			ot.wCompGroup,
			wCustCName = ISNULL(c.wCustCName, ot.wCustCName),
			seq.wLastSeqNo,
			wGameSiteName = lu.wTitle,
			wIntroducerAgentCName = mab.wCName,
			wNewGameSite = CAST('' AS NVARCHAR(50)),
			wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0),
			wIsAdminMode = 'N',
			ot.wIsBPlayCutOff,
			otd.wAuthBy
		From 
			cteAllOperateTran ot
		Inner Join
			cteAllOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		LEFT JOIN
    		cteAllOperateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
		LEFT Join 
			dbo.mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn
		LEFT Join 
			dbo.mAgent as mab on otd.wIntroducer=mab.wAgentCodeIn
		Left Join 
    		dbo.mUsr p on p.RowID = otd.wUpdBy
		Left Join 
    		dbo.mUsr pS on pS.RowID = otd.wStartBy
		Left Join 
    		dbo.mUsr pE on pE.RowID = otd.wEndBy
		LEFT JOIN
    		dbo.mCustomer c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A'
		LEFT JOIN
    		dbo.mLookUp lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		LEFT JOIN
    		dbo.mCurrency curCust ON curCust.wCurrCode = otdLast.wCustCurrCode
		LEFT JOIN
    		dbo.mCurrency curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode
		LEFT JOIN
    		dbo.mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
		),cteData 
		AS
		(
			SELECT  ROW_NUMBER() OVER (ORDER BY cv.wAgentCode ASC, cv.wCurDateTime DESC) AS wRowNum,cv.RowID,cv.wCurDateTime,cv.wGameSiteName,cv.wSeqNo,cv.wAgentCode_Display,cv.wIntroducerAgentCName,
				cv.wAgentCName,cv.wRefNo,cv.wMutiplyPercentage,cv.wCapital,cv.wRolling,cv.wWinLoss,cv.wStatusOperate,cv.wStatusPlace,cv.wEndDate,cv.wUpdCName,cv.wDate,cv.wCompNo,cv.wAgentCodeIn,
				cv.wUpdDt,(CASE WHEN ((cv.wStatusOperate = '2' AND cv.wStatusPlace = '2') OR
							cv.wStatusOperate = '3' OR cv.wStatusOperate = '5' OR
						((cv.wStatusOperate = '4' OR cv.wStatusOperate = '6') AND cv.wStatusPlace = '1'))
						THEN '1'
						WHEN ((cv.wStatusOperate = '4' AND cv.wStatusPlace = '2') OR (cv.wStatusOperate = '9'))
							THEN '3'
               
						WHEN((cv.wStatusOperate = '6' AND cv.wStatusPlace = '2') OR cv.wStatusOperate = '10')
							THEN '4'
						WHEN (cv.wStatusOperate = '11') 
							THEN '5'
               
						ELSE '2' END) 
					AS wGameStatus 
			FROM cteView cv
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			WHERE (@pCompNo = 0 OR cv.wCompNo = @pCompNo) AND
				  (@pCageCodeIn = '' OR cv.wCageCodeIn = @pCageCodeIn) AND --2017-4-28 加上wCageCodeIn
				  (@pDate IS NULL OR cv.wDate = @pDate) AND
				  ((@sInclude = 0 And g.wLineGrp is null) or (@sInclude = 1 And g.wLineGrp is not null)) --2017-4-28  R#30371 加上wLineGrp處理
			),cteCnt 
			AS(
			SELECT COUNT(cteData.RowID) AS  wCnt
			FROM cteData
			)
		SELECT *
		FROM cteData,cteCnt
		ORDER BY cteData.wRowNum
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
GO
