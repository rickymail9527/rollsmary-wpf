SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlForCounter]
/*
	版面：轉碼-->營運櫃數表-->轉碼總數等,帳房日結表
	exec [spq].[GetRollTranDtlForCounter] 10,'1000000001','20151005','','',1,20,''
*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS varchar(14),
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10),
	@pCurrCode		AS VARCHAR(3),
	@pPageNum		AS INT=1,
	@pPageSize		AS INT=20,
	@pMsg			AS VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON

	DECLARE @sLineGrpLst TABLE --2017-4-27  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	DECLARE @sYearMth	AS VARCHAR(6)= CONVERT(varchar(6),@pDate,112 ),
			@sCounterExcludeLineGrp		AS NVARCHAR(10),
			@sInclude AS SMALLINT

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,0);
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);

	SET @pMsg = 'OK';

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND
		@pCageCodeIn = MS.wCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp 
		FROM mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND
		MC.wCageCodeIn = @pCageCodeIn AND
		(wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth  ) AND
		MC.wLineGrp = '' --2017-4-27  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth; --2017-4-27 舊版有加上

	IF (@pLineGrp = '') --2017-4-27  R#30371 加上wLineGrp處理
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;;With cteAllRollTran AS
	(
		Select RowID, wCounter, wAgentStaffName, wIsGrpFirst, wIsCageFirst, wInDateTime, wOutDateTime, wCustWinLoss, 
		wRefNoOperate, wRefNoForeign, wRefNoBPlay, wChipCode, wCardCode, wTelbSessionID, wCustType, wPlayType, wTranNo,
		wAgentCodeIn
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCounter, wAgentStaffName, wIsGrpFirst, wIsCageFirst, wInDateTime, wOutDateTime, wCustWinLoss, 
		wRefNoOperate, wRefNoForeign, wRefNoBPlay, wChipCode, wCardCode, wTelbSessionID, wCustType, wPlayType, wTranNo,
		wAgentCodeIn 
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
		wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, 
		wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsLocalCapital,
		wIsMthInterestRoll, wAuthBy, wFxRateChip, wRollingHKD
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
		wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, 
		wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsLocalCapital,
		wIsMthInterestRoll, wAuthBy, wFxRateChip, wRollingHKD 
		from dbo.eRollTranDtl WITH (NOLOCK)
	), 
	cteAllRollTranDtlWithIOURefNo AS
	(
	   Select rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate,rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
		rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtdi.wIOURefNo, 
		rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsLocalCapital,
		wIsMthInterestRoll, wAuthBy, wFxRateChip, wRollingHKD
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
      cteAllRollTranDtlWithIOURefNoV2 AS
	(
	     SELECT DISTINCT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate,rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
		rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
		wIOURefNo = STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, ''),
		rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsLocalCapital,
		wIsMthInterestRoll, wAuthBy, wFxRateChip, wRollingHKD
        FROM cteAllRollTranDtlWithIOURefNo AS rtd
	),	
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	), cteView
	AS(
		SELECT	rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
				rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
				rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, 
				rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, wRollTranRolling = rtd.wRollTranBal, 
				rtd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, 
				rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, wIsMthInterestRoll = ISNULL(rtd.wIsMthInterestRoll, 'N'), 
				wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'), ISNULL(rt.wCustType, 'N') AS wCustType, rt.wPlayType AS wPlayType, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD,

				rt.wCounter, rt.wAgentStaffName, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wInDateTime, 
				rt.wOutDateTime, rt.wCustWinLoss, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay,
				rt.wChipCode, rt.wCardCode,
				rt.wTelbSessionID,
				a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, 
				a.wLineGrp, a.wViewGrp, a.wSort1, a.wSort2, a.wSort3, 

				wCageCName = c.wCName, 

				rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput AS wMIOUAmt, 
				rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, rtdrMIO.wRollRatio AS wMIOURatioAmt, 
				rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIOURatio, u.wCName AS wUpdCName
		FROM    cteAllRollTranDtlWithIOURefNoV2 AS rtd LEFT OUTER JOIN
				dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
				cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
				dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
				dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
	),cteData
	AS(
		SELECT  ROW_NUMBER() OVER (ORDER BY wAgentCode ASC,wCardCode ASC,wTranNo DESC,wSeqNo DESC) AS wRowNum, RowID, wCageCName,wAgentCode,cv.wLineGrp,wDate,wCompNo, wCageCodeIn, wCardCode,wAgentCode_Display,			 
			 wCName,wRolling,wDailyBal,wMthBal,wRollDateTime,wCashRatioAmt,wCapitalRatioAmt,wIOURatioAmt,wCIOURatioAmt,wRemark,wTranNo,wSeqNo,wAgentCodeIn
		FROM cteView cv
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-27  R#30371 加上wLineGrp處理
		WHERE (wCompNo = @pCompNo) AND
			  (wCageCodeIn = @pCageCodeIn) AND
			  (wDate = @pDate) AND	
			  (@pCurrCode = '' OR wCurrCode = @pCurrCode) AND		 
			  --((CHARINDEX(wLineGrp,@sCounterExcludeLineGrp)-1) < 0)
			  --(wLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')))
			  ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null)) --2017-4-27  R#30371 加上wLineGrp處理
		),cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
			FROM cteData 
			)
	SELECT *
	FROM cteData,cteCnt
	ORDER BY wAgentCode ASC,wCardCode ASC,wTranNo DESC,wSeqNo DESC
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
