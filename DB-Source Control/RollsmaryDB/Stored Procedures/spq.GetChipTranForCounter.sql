SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranForCounter]
	/*
		版面;轉碼-->櫃數表-->存卡總數popup等
		declare @pMsg VARCHAR(100)
		exec [spq].[GetChipTranForCounter] 24,'2400000001','2014-10-28 00:00:00',N'Q','B','CS','HKDA',1,20,@pMsg output
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS VARCHAR(14),
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10),
	@pType			AS VARCHAR(10),
	@pTranType		AS VARCHAR(10),
	@pCurrCode		AS VARCHAR(3),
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
	IF @pPageSize < 0
		SET @pPageSize = 0;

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
		(wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth) AND
		MC.wLineGrp = '' --2017-4-26  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth;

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
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = ISNULL(@pDate, '1900-01-01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;
	;WITH cteAllChipTran 
	AS (
		SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
		  ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
		  ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
		  ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
		  ,wIsTransfer,wLocGrpTotAmt_Cash FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
		  ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
		  ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
		  ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
		  ,wIsTransfer,wLocGrpTotAmt_Cash FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	), cteView
	AS
	(
		SELECT
			ct.RowID, m.wLocation as wCompLocation,m.wLocationGrp as wCompLocationGrp,ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
			isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, 
			ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, 
			ct.wPrtRow, ct.wLinkRefNo,ct.wMonthlyRowID, ct.wGuid, ct.wUpdBy, ct.wUpdDt, ct.wIsInternal,ct.wIsTransfer, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURefNo, 
			m.wCName AS wCompCName, cg.wCName AS wCageCName,
			ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wToken,
			(ct.wCashChip + ct.wNNChip) AS wTotalAmount,
			a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src,
			a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wTel,
			u.wCName AS wUserName,
			(ct.wCashChip - ct.wTotSetAmt_Cash) AS wCashPendingAmount,
			(ct.wNNChip - ct.wTotSetAmt_NN) AS wNNPendingAmount,
			a.wAgentCode_Display,
			--提單, 結存一定係零
			CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
				(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END AS wTotalPendingAmount,
			(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN) AS wTotalSetAmt,
			CAST(Isnull(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,
			CAST(NULL AS VARCHAR(10)) AS wNewRefNo,
			uu.wCName AS wAuthCName,
			-- For Silverlight Data Transfer
			ct.wCustomerRid AS wCustomerRowID
			--------------------------------
		FROM
			cteAllChipTran ct WITH (NOLOCK)
		LEFT JOIN
			mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
		LEFT JOIN
			mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
		LEFT JOIN
			mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
		LEFT JOIN
			(SELECT 
    			wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
			FROM 
    			mAgentBal mab WITH (NOLOCK)
			INNER JOIN 
				mCompany mc2 ON mab.wCompNo = mc2.wCompNo
			GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp
		LEFT JOIN 
			mCustomer mc on ct.wCustomerRid=mc.RowID
		LEFT JOIN
			mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
	),cteData
	AS(	
		SELECT ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC,RowID DESC) AS wRowNum,RowID,wDepositor,wTranType,wCashChip,wCompNo, wCageCodeIn, wType,wDate,
					wTotSetAmt_Cash,wRemark,wCurDateTime,wUserName,wRefNo,wNNChip,wTotalAmount,wTotalPendingAmount,cv.wLineGrp,wCurrCode 
		FROM cteView cv
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理
		WHERE	(wCompNo = @pCompNo) AND
				(wCageCodeIn = @pCageCodeIn) AND
				(wDate= @pDate) AND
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
		SELECT wRowNum,RowID,wDepositor,wTranType,wCashChip,wCompNo, wCageCodeIn, wType,wDate,wTotSetAmt_Cash,wRemark,
				wCurDateTime,wUserName,wRefNo,wNNChip,wTotalAmount,wTotalPendingAmount,wLineGrp,wCnt
			FROM cteData,cteCnt
		 ORDER BY wCurDateTime DESC,RowID DESC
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
