SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCapitalTranForCounter]
	/*
		版面;轉碼-->櫃數表-->月息存單總數popup等,帳房日結表
		declare @pMsg VARCHAR(100)
		exec [spq].[GetCapitalTranForCounter] 10,'1000000001','2015-10-28 00:00:00',N'Q','M','CS','HKD',1,20,@pMsg output
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS VARCHAR(14),
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10),
	@pType			AS VARCHAR(10),
	@pTranType		AS VARCHAR(10),
	@pCurrCode		AS CHAR(3),
	@pPageNum		AS INT=1,
	@pPageSize		AS INT=20,
	@pMsg			AS VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON

	DECLARE @sLineGrpLst TABLE --2017-4-26  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	DECLARE @sYearMth	AS VARCHAR(6)= CONVERT(varchar(6),@pDate,112 ),
			@sCounterExcludeLineGrp		AS NVARCHAR(10),
			@sInclude AS SMALLINT

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,0);
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pType = ISNULL(@pType,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);	
	SET @pMsg = 'OK';

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND @pCageCodeIn = MS.wCageCodeIn 
		AND @pDate > MS.wStartDate AND @pDate <= MS.wEndDate;


	SELECT TOP 1 @sCounterExcludeLineGrp = mc.wCounterExcludeLineGrp 
		FROM dbo.mCompanyLineGrp AS mc
	WHERE mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND
		(wExpireYearMth = '' OR mc.wExpireYearMth = @sYearMth) AND
		mc.wLineGrp = '' --2017-4-26  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth; --2017-4-26 舊版有加上

	IF (@pLineGrp = '') --2017-4-26  R#30371 加上wLineGrp處理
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
			@sUseArcheCapitalTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = CONCAT(@sYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT; 	

	;WITH cteAllCapitalTran AS (
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wRefNo,
			wChipCode,
			wCurrCode,
			wFxRate,
			wAmount,
			wAmount_ToNew,
			wTotSetAmt,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wType,
			wMType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wInterestYearMth,
			wIsInterest,
			wAuthBy,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wIsIncludeCredit,
			wRate,
			wIsVoid,
			wVoidRid,
			wOperateRefNo,
			wForeignTourNo,
			wBPlayRefNo,
			wToken,
			wDayIssueInterest,
			wCustomerRid,
			wFBPlayRefNo,
			wTelbSessionID
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wRefNo,
			wChipCode,
			wCurrCode,
			wFxRate,
			wAmount,
			wAmount_ToNew,
			wTotSetAmt,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wType,
			wMType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wInterestYearMth,
			wIsInterest,
			wAuthBy,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wIsIncludeCredit,
			wRate,
			wIsVoid,
			wVoidRid,
			wOperateRefNo,
			wForeignTourNo,
			wBPlayRefNo,
			wToken,
			wDayIssueInterest,
			wCustomerRid,
			wFBPlayRefNo,
			wTelbSessionID 
		FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
	),
	cteView AS
	(
		SELECT ct.RowID,
			m.wLocation AS wCompLocation,
			m.wLocationGrp AS wCompLocationGrp,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wDate,
			ct.wCurDateTime,
			ct.wShift,
			ct.wOrgDate,
			ct.wTranType,
			ct.wAgentCodeIn,
			ISNULL(mc.wCustCName, '') AS wDepositor,
			ct.wRefNo,
			ct.wChipCode,
			ct.wCurrCode,
			cu.wCName AS wCurrCName,
			ct.wFxRate,
			ct.wAmount,
			ct.wAmount_ToNew,
			ct.wTotSetAmt,
			ct.wAmount AS wCashPendingAmount,
			ct.wAmountHKD,
			ct.wAmount_ToNewHKD,
			ct.wTotSetAmtHKD,
			ct.wAmount AS wCashPendingAmountHKD,
			ct.wType,
			ct.wMType,
			ct.wRemark,
			ct.wStatus,
			ct.wLastSettleDate,
			ct.wGrpTotAmt,
			ct.wPeriodCodeIn,
			ct.wPrtPage,
			ct.wPrtRow,
			ct.wLinkRefNo,
			ct.wGuid,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wIsInternal,
			ct.wInterestYearMth,
			ct.wIsInterest,
			ct.wAuthBy,
			ct.wIOURid,
			ct.wIOUType,
			ct.wIOURefNo,
			m.wCName AS wCompCName,
			cg.wCName AS wCageCName,
			a.wAgentCode,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wUpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wViewGrp,
			a.wTel,
			a.wAgentCode_Old,
			a.wAgentCode_Src,
			ct.wIsIncludeCredit,
			ct.wRate,
			ct.wIsVoid,
			ct.wVoidRid,
			ct.wOperateRefNo,
			ct.wForeignTourNo,
			ct.wBPlayRefNo,
			ct.wToken,
			u.wCName AS wUserName,
			ct.wDayIssueInterest,
			a.wAgentCode_Display,
			(CASE WHEN ct.wType = 'M' THEN CAST(ctAmt.wMthInterestAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wMthInterestAmt,
			(CASE WHEN ct.wType = 'M' THEN CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wMthInterestAmtGroup,
			(CASE WHEN ct.wType = 'S' THEN CAST(ctAmt.wCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmt,
			(CASE WHEN ct.wType = 'S' THEN CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmtGroup,
			(CASE WHEN ct.wType = 'C' THEN CAST(ctAmt.wForeignCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wForeignCapitalAmt,
			(CASE WHEN ct.wType = 'C' THEN CAST(ctAmtGroup.wForeignCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wForeignCapitalAmtGroup,
			(CASE WHEN ct.wType = 'F' THEN CAST(ctAmt.wFreezeAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmt,
			(CASE WHEN ct.wType = 'F' THEN CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmtGroup,
			(CASE WHEN ct.wType = 'Y' THEN CAST(ctAmt.wYellowAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmt,
			(CASE WHEN ct.wType = 'Y' THEN CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmtGroup,
			(CASE WHEN ct.wType = 'H' THEN CAST(ctAmt.wHoldChipAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmt,
			(CASE WHEN ct.wType = 'H' THEN CAST(ctAmtGroup.wHoldChipAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmtGroup,
			(CASE WHEN ct.wType = 'O' THEN CAST(ctAmt.wOperateAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmt,
			(CASE WHEN ct.wType = 'O' THEN CAST(ctAmtGroup.wOperateAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmtGroup,
			CASE WHEN (
						ct.wType = 'M'
						OR ct.wType = 'H'
						)
					AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wAmount_ToNew - ct.wTotSetAmt) END AS wTotalPendingAmount,
			CAST(NULL AS VARCHAR(10)) AS wNewRefNo,
			uu.wCName AS wAuthCName,
			ct.wCustomerRid AS wCustomerRowID,
			ct.wFBPlayRefNo
			,
			ct.wTelbSessionID
		FROM cteAllCapitalTran AS ct WITH (NOLOCK)
		LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = ct.wCompNo
		LEFT OUTER JOIN dbo.mCage AS cg WITH (NOLOCK)
			ON cg.wCageCodeIn = ct.wCageCodeIn
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN (
			SELECT wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				SUM(wMthInterestAmt) AS wMthInterestAmt,
				SUM(wCapitalAmt) AS wCapitalAmt,
				SUM(wForeignCapitalAmt) AS wForeignCapitalAmt,
				SUM(wFreezeAmt) AS wFreezeAmt,
				SUM(wYellowAmt) AS wYellowAmt,
				SUM(wHoldChipAmt) AS wHoldChipAmt,
				SUM(wOperateAmt) AS wOperateAmt
			FROM dbo.mAgentBal
			GROUP BY wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode
			) AS ctAmt
			ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn
				AND ct.wCompNo = ctAmt.wCompNo
				AND ct.wCageCodeIn = ctAmt.wCageCodeIn
				AND ct.wCurrCode = ctAmt.wCurrCode
		LEFT OUTER JOIN (
			SELECT mAgentBal_1.wAgentCodeIn,
				mc.wLocationGrp,
				SUM(mAgentBal_1.wMthInterestAmt) AS wMthInterestAmtGroup,
				SUM(mAgentBal_1.wCapitalAmt) AS wCapitalAmtGroup,
				SUM(mAgentBal_1.wForeignCapitalAmt) AS wForeignCapitalAmtGroup,
				SUM(mAgentBal_1.wFreezeAmt) AS wFreezeAmtGroup,
				SUM(mAgentBal_1.wYellowAmt) AS wYellowAmtGroup,
				SUM(mAgentBal_1.wHoldChipAmt) AS wHoldChipAmtGroup,
				SUM(mAgentBal_1.wOperateAmt) AS wOperateAmtGroup
			FROM dbo.mAgentBal AS mAgentBal_1
			INNER JOIN dbo.mCompany AS mc
				ON mAgentBal_1.wCompNo = mc.wCompNo
			INNER JOIN dbo.mCage AS cg
				ON mAgentBal_1.wCageCodeIn = cg.wCageCodeIn
			GROUP BY mAgentBal_1.wAgentCodeIn,
				mc.wLocationGrp
			) AS ctAmtGroup
			ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn
				AND ctAmtGroup.wLocationGrp = m.wLocationGrp
		LEFT OUTER JOIN dbo.mUsr AS uA WITH (NOLOCK)
			ON uA.RowID = ct.wAuthBy
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
	),cteData
	AS(
		SELECT ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC,RowID DESC) AS wRowNum,RowID,wDepositor,wTranType,wAmount,wAmount_ToNew,
			wRemark,wCurDateTime,wUserName,wCompNo, wCageCodeIn, wDate,wType,cv.wLineGrp,wGrpTotAmt,wRefNo,wCompCName, wCageCName, wAgentCode,wAgentCName,wAgentCodeIn,wAgentCode_Display
		FROM cteView cv
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理
		WHERE (wCompNo = @pCompNo)	AND
				(wCageCodeIn = @pCageCodeIn) AND
				(wDate = @pDate) AND
				(wType = @pType) AND
				(wTranType = @pTranType) AND
				(@pCurrCode = '' OR wCurrCode = @pCurrCode) AND
				--(wLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')))
				((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null)) --2017-4-26  R#30371 加上wLineGrp處理
		),cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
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

GO
