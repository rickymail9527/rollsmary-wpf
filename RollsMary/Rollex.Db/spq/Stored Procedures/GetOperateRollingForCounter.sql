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

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND
		@pCageCodeIn = MS.wCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp --2017-4-28  R#30371 加上wLineGrp處理
		FROM mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND
		MC.wCageCodeIn = @pCageCodeIn AND
		(wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth  ) AND
		MC.wLineGrp = '' --2017-4-28  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth; --2017-4-28 舊版有加上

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

	;WITH cteOperateTranSeqNo AS (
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
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		LEFT JOIN
    		eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
		LEFT Join 
			mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn
		LEFT Join 
			mAgent as mab on otd.wIntroducer=mab.wAgentCodeIn
		Left Join 
    		mUsr p on p.RowId = otd.wUpdBy
		Left Join 
    		mUsr pS on pS.RowId = otd.wStartBy
		Left Join 
    		mUsr pE on pE.RowId = otd.wEndBy
		LEFT JOIN
    		mCustomer c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A'
		LEFT JOIN
    		mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		LEFT JOIN
    		mCurrency curCust ON curCust.wCurrCode = otdLast.wCustCurrCode
		LEFT JOIN
    		mCurrency curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode
		LEFT JOIN
    		mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
		),cteData 
		AS
		(
			SELECT  ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCurDateTime DESC) AS wRowNum,RowID,wCurDateTime,wGameSiteName,wSeqNo,wAgentCode_Display,wIntroducerAgentCName,
				wAgentCName,wRefNo,wMutiplyPercentage,wCapital,wRolling,wWinLoss,wStatusOperate,wStatusPlace,wEndDate,wUpdCName,wDate,wCompNo,wAgentCodeIn,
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
			FROM cteView cv
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			WHERE (@pCompNo = 0 OR wCompNo = @pCompNo) AND
				  (@pCageCodeIn = '' OR wCageCodeIn = @pCageCodeIn) AND --2017-4-28 加上wCageCodeIn
				  (@pDate IS NULL OR wDate = @pDate) AND
				  ((@sInclude = 0 And g.wLineGrp is null) or (@sInclude = 1 And g.wLineGrp is not null)) --2017-4-28  R#30371 加上wLineGrp處理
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