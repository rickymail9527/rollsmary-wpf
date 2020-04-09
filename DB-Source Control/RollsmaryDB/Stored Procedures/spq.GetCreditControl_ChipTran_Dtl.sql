SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_ChipTran_Dtl] 
	/*
		版面：信貸監控V2-->全球結存-->存卡popup

		exec [spq].[GetCreditControl_ChipTran_Dtl] '1000049272',null,'','',null,0,null,'HKD',null,null,'B',null,null,'N',null,1,20
	*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pLineGrp VARCHAR(50),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pType CHAR(1),
	@pTranType VARCHAR(2),
	@pStatus CHAR(1),
	@pIsInternal CHAR(1),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;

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
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '')
	
	--SET @pFmDate = ISNULL(@pFmDate, '1900-01-01')
	--SET @pToDate = ISNULL(@pToDate, '2099-12-31')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = ISNULL(@pFmDate, '1900-01-01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		@dLastRow = @pPageNum * @pPageSize;

	WITH cteComp
	AS (
		SELECT cm.wCompNo,
			wLocation,
			wLocationGrp,
			cm.wCName,
			wCageCodeIn,
			cg.wCName AS wCageCName
		FROM mCompany cm(NOLOCK)
		INNER JOIN mCage cg 
		ON cg.wCompNo = cg.wCompNo 
		WHERE cg.wStatus = 'A'
			AND (
				ISNULL(@pLocationGrp, '') = ''
				OR wLocationGrp = @pLocationGrp
				)
			AND (
				@pCompNo = 0
				OR cm.wCompNo = @pCompNo
				)
			AND (
				@pCageCodeIn = ''
				OR cg.wCageCodeIn = @pCageCodeIn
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
		FROM mAgent(NOLOCK)
		WHERE (
				@pLineGrp = ''
				OR wLineGrp = @pLineGrp
				OR wViewGrp = @pLineGrp --2017-05-18 R#30577 加上wViewGrp處理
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
	cteAllChipTran 
	AS (
		SELECT RowID,
			wCompNo,
			wAgentCodeIn,
			wAuthBy,
			wCustomerRid,
			wCurrCode,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wIsInternal,
			wIsTransfer,
			wOrgDate,
			wCounter,
			wTranType,
			wRefNo,
			wChipCode,
			wCashChip,
			wNNChip,
			wCashChip_ToNew,
			wNNChip_ToNew,
			wStoreType,
			wType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt_Cash,
			wTotSetAmt_NN,
			wGrpTotAmt_Cash,
			wLocGrpTotAmt_Cash,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wMonthlyRowID,
			wGuid,
			wUpdBy,
			wUpdDt,
			wInterestYearMth,
			wIsInterest,
			wFxRate,
			wToken,
			wIOURefNo 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,
			wCompNo,
			wAgentCodeIn,
			wAuthBy,
			wCustomerRid,
			wCurrCode,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wIsInternal,
			wIsTransfer,
			wOrgDate,
			wCounter,
			wTranType,
			wRefNo,
			wChipCode,
			wCashChip,
			wNNChip,
			wCashChip_ToNew,
			wNNChip_ToNew,
			wStoreType,
			wType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt_Cash,
			wTotSetAmt_NN,
			wGrpTotAmt_Cash,
			wLocGrpTotAmt_Cash,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wMonthlyRowID,
			wGuid,
			wUpdBy,
			wUpdDt,
			wInterestYearMth,
			wIsInterest,
			wFxRate,
			wToken,
			wIOURefNo 
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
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
			c.wCageCName
		FROM cteAllChipTran ct(NOLOCK)
		INNER JOIN cteComp c
			ON ct.wCompNo = c.wCompNo
			AND ct.wCageCodeIn = c.wCageCodeIn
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
			ct.wCageCName,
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
			ct.wCustomerRid AS wCustomerRowID
		FROM cteChipTran ct
		INNER JOIN cteAgent a(NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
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
