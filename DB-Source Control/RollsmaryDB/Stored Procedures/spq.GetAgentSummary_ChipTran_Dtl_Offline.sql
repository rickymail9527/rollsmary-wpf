SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ChipTran_Dtl_Offline]
/*
	版面：查數易-->集團概況-->存卡popup

	exec [spq].[GetAgentSummary_ChipTran_Dtl] '1000010180',null,'','',null,0,'','HKD',null,null,'B',null,null,'N',null,1,20
*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pLineGrp VARCHAR(50),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14), -- mod by Ivan Tsang	2017/02/21
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pType CHAR(1),
	@pTranType VARCHAR(2),
	@pStatus CHAR(1),
	@pIsInternal CHAR(1),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT,
	@pIsSysTran VARCHAR(5)----'Y'/'N', N＝顯示非系統操作　Y＝顯示全部
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pFmDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = @pFmDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;	
							
	DECLARE @dFirstRow AS INT,
		@dLastRow AS INT;

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pLocationGrp = ISNULL(@pLocationGrp, '')
	SET @pLineGrp = ISNULL(@pLineGrp, '')
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')
	SET @pAgentCName = ISNULL(@pAgentCName, '')
	SET @pCurrCode = ISNULL(@pCurrCode, '')
	SET @pStatus = ISNULL(@pStatus, '')
	SET @pTranType = ISNULL(@pTranType, '')
	SET @pIsSysTran = ISNULL(@pIsSysTran, 'N')
	--SET @pFmDate = ISNULL(@pFmDate, '1900-01-01')
	--SET @pToDate = ISNULL(@pToDate, '2099-12-31')

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		@dLastRow = @pPageNum * @pPageSize;

	WITH cteComp
	AS (
		SELECT wCompNo,
			wLocation,
			wLocationGrp,
			wCName
		FROM RollsMary.dbo.mCompany(NOLOCK)
		WHERE wStatus = 'A'
			AND (
				ISNULL(@pLocationGrp, '') = ''
				OR wLocationGrp = @pLocationGrp
				)
			AND (
				@pCompNo = 0
				OR wCompNo = @pCompNo
				)
			AND (
				wLocation = @pLocation
				OR ISNULL(@pLocation, '') = ''
				)
		),
	cteAgent
	AS (
		SELECT wAgentCodeIn,
			wAgentCode,
			wAgentCode_Old,
			wAgentCode_Src,
			wAgentCode_Display,
			wCName,
			wEName,
			wUpLvlAgentCodeIn,
			wAllLevelAgentCodeIn,
			wLineGrp,
			wViewGrp,
			wTel
		FROM RollsMary.dbo.mAgent(NOLOCK)
		WHERE (
				@pLineGrp = ''
				OR wLineGrp = @pLineGrp
				OR wViewGrp = @pLineGrp   --2017-4-25  R#30398 加上wLineGrp處理
				)
			AND (
				@pAgentCodeIn = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pAgentCName = ''
				OR wCName LIKE @pAgentCName + '%'
				)
		),  
	cteAllWriteChipTran 
	AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo
		FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo 
		FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	),  
	cteAllReadChipTran 
	AS (
		SELECT ect.RowID, ect.wCompNo, ect.wAgentCodeIn, ect.wAuthBy,ect.wCustomerRid, ect.wCurrCode, ect.wCageCodeIn, ect.wDate, ect.wCurDateTime,
		ect.wShift, ect.wIsInternal, ect.wIsTransfer, ect.wOrgDate, ect.wCounter, ect.wTranType, ect.wRefNo, ect.wChipCode, ect.wCashChip, ect.wNNChip,
		ect.wCashChip_ToNew, ect.wNNChip_ToNew, ect.wStoreType, ect.wType, ect.wRemark, ect.wStatus, ect.wLastSettleDate, ect.wTotSetAmt_Cash,
		ect.wTotSetAmt_NN, ect.wGrpTotAmt_Cash, ect.wLocGrpTotAmt_Cash, ect.wPeriodCodeIn, ect.wPrtPage, ect.wPrtRow, ect.wLinkRefNo,
		ect.wMonthlyRowID, ect.wGuid, ect.wUpdBy, ect.wUpdDt, ect.wInterestYearMth, ect.wIsInterest, ect.wFxRate, ect.wToken, ect.wSysRemark, ect.wIOURefNo 
		FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
    LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
    WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wAgentCodeIn, vct.wAuthBy,vct.wCustomerRid, vct.wCurrCode, vct.wCageCodeIn, vct.wDate, vct.wCurDateTime,
		vct.wShift, vct.wIsInternal, vct.wIsTransfer, vct.wOrgDate, vct.wCounter, vct.wTranType, vct.wRefNo, vct.wChipCode, vct.wCashChip, vct.wNNChip,
		vct.wCashChip_ToNew, vct.wNNChip_ToNew, vct.wStoreType, vct.wType, vct.wRemark, vct.wStatus, vct.wLastSettleDate, vct.wTotSetAmt_Cash,
		vct.wTotSetAmt_NN, vct.wGrpTotAmt_Cash, vct.wLocGrpTotAmt_Cash, vct.wPeriodCodeIn, vct.wPrtPage, vct.wPrtRow, vct.wLinkRefNo,
		vct.wMonthlyRowID, vct.wGuid, vct.wUpdBy, vct.wUpdDt, vct.wInterestYearMth, vct.wIsInterest, vct.wFxRate, vct.wToken, vct.wSysRemark, vct.wIOURefNo 
		FROM RollsMary.arch.vwChipTran AS vct WITH (nolock)
    LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
    WHERE wct.RowID IS NULL
    AND @sUseArcheChipTran = 'Y'
	),  
	cteAllChipTran 
	AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo, wIsSysTran = CASE WHEN (CHARINDEX('STC', wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', wGuid) > 0) THEN 'N' ELSE 'Y' END 
		FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo, wIsSysTran = CASE WHEN (CHARINDEX('STC', wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', wGuid) > 0) THEN 'N' ELSE 'Y' END
		FROM cteAllReadChipTran
	),
	cteChipTran
	AS (
		SELECT ct.RowID,
			ct.wCompNo,
			ct.wAgentCodeIn,
			ct.wAuthBy,
			ct.wCustomerRid,
			ct.wCurrCode,
			ct.wCageCodeIn,
			ct.wDate,
			ct.wCurDateTime,
			ct.wShift,
			ct.wIsInternal,
			ct.wIsTransfer,
			ct.wOrgDate,
			ct.wCounter,
			ct.wTranType,
			ct.wRefNo,
			ct.wChipCode,
			ct.wCashChip,
			ct.wNNChip,
			ct.wCashChip_ToNew,
			ct.wNNChip_ToNew,
			ct.wStoreType,
			ct.wType,
			ct.wRemark,
			ct.wSysRemark,
			ct.wStatus,
			ct.wLastSettleDate,
			ct.wTotSetAmt_Cash,
			ct.wTotSetAmt_NN,
			ct.wGrpTotAmt_Cash,
			ct.wLocGrpTotAmt_Cash,
			ct.wPeriodCodeIn,
			ct.wPrtPage,
			ct.wPrtRow,
			ct.wLinkRefNo,
			ct.wMonthlyRowID,
			ct.wGuid,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wInterestYearMth,
			ct.wIsInterest,
			ct.wFxRate,
			ct.wToken,
			ct.wIOURefNo,
			c.wLocation AS wCompLocation,
			c.wLocationGrp AS wCompLocationGrp,
			c.wCName AS wCompCName,
			cg.wCName AS wCageCName,
			ct.wIsSysTran
		FROM cteAllChipTran ct(NOLOCK)
		INNER JOIN cteComp c
			ON ct.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mCage cg
			ON cg.wCageCodeIn = ct.wCageCodeIn
		WHERE (
				@pCurrCode = ''
				OR ct.wCurrCode = @pCurrCode
				)
			AND (
				(@pFmDate IS NULL AND @pToDate IS NULL)
				OR ct.wCurDateTime BETWEEN @pFmDate AND @pToDate
				)
			AND (
				@pAgentCodeIn = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pStatus = ''
				OR ct.wStatus = @pStatus
				)
			AND (
				@pTranType = ''
				OR ct.wTranType = @pTranType
				)
			AND ct.wType = @pType
			AND (@pIsInternal = 'Y' OR ct.wIsInternal = @pIsInternal)
			AND  (@pCageCodeIn='' OR ct.wCageCodeIn = @pCageCodeIn)
		),
	cteData
	AS (
		SELECT ct.RowID,
			ct.wCompLocation,
			ct.wCompLocationGrp,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wDate,
			ct.wCurDateTime,
			ct.wShift,
			ct.wOrgDate,
			ct.wCounter,
			ct.wTranType,
			ct.wAgentCodeIn,
			ISNULL(mc.wCustCName, N'') AS wDepositor,
			ct.wRefNo,
			ct.wChipCode,
			ct.wCashChip,
			ct.wNNChip,
			ct.wCashChip_ToNew,
			ct.wNNChip_ToNew,
			ct.wStoreType,
			ct.wType,
			ct.wRemark,
			ct.wSysRemark,
			ct.wStatus,
			ct.wLastSettleDate,
			ct.wTotSetAmt_Cash,
			ct.wTotSetAmt_NN,
			ct.wGrpTotAmt_Cash,
			ct.wLocGrpTotAmt_Cash,
			ct.wPeriodCodeIn,
			ct.wPrtPage,
			ct.wPrtRow,
			ct.wLinkRefNo,
			ct.wMonthlyRowID,
			ct.wGuid,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wIsInternal,
			ct.wIsTransfer,
			ct.wInterestYearMth,
			ct.wIsInterest,
			ct.wAuthBy,
			ct.wCompCName,
			ct.wCurrCode,
			cu.wCName AS wCurrCName,
			ct.wFxRate,
			ct.wToken,
			ct.wIOURefNo,
			ct.wCashChip + ct.wNNChip AS wTotalAmount,
			a.wAgentCode,
			a.wAgentCode_Old,
			a.wAgentCode_Src,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wUpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wViewGrp,
			a.wTel,
			u.wCName AS wUpdByCName,
			ct.wCashChip - ct.wTotSetAmt_Cash AS wCashPendingAmount,
			ct.wNNChip - ct.wTotSetAmt_NN AS wNNPendingAmount,
			a.wAgentCode_Display,
			CASE WHEN ct.wType = 'I'
					AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash
						) END AS wTotalPendingAmount,
			ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN AS wTotalSetAmt,
			CAST(NULL AS VARCHAR(10)) AS wNewRefNo,
			uu.wCName AS wAuthCName,
			ct.wCustomerRid AS wCustomerRowID,
			ct.wCageCName,
			ct.wIsSysTran
		FROM cteChipTran ct
		INNER JOIN cteAgent a(NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN RollsMary.dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
		WHERE　@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	
	ORDER BY cd.wCurDateTime DESC,
		wShift DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION (RECOMPILE)
END
GO
