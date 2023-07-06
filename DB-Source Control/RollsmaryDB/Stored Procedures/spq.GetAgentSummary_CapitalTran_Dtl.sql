SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_CapitalTran_Dtl]
		/*
			版面：查数易-->集團概況-->凍結存款popup

			exec [spq].[GetAgentSummary_CapitalTran_Dtl] '1000010180','','','H','O','','',0,'','HKD','','',null,null,'N',0,null,'N',null,1,20
		*/
		@pAgentCodeIn			varchar(14),
		@pAgentCName			nvarchar(30),
		@pLineGrp				nvarchar(10),
		@pType					char(1),
		@pStatus				char(1) = '',
		@pTranType				char(2),
		@pRefNo					varchar(15),
		@pCompNo				int,
		@pCageCodeIn			varchar(14),
		@pCurrCode				VARCHAR(3),
		@pLocation				VARCHAR(50),
		@pLocationGrp			VARCHAR(15),
		@pFmDate				DATETIME2 = NULL,
		@pToDate				DATETIME2 = NULL,
		@pShowStoreOutstanding	char(1),
		@pDayIssueInterest		smallint,
		@pIOUType				varchar(10),
		@pIsInternal			CHAR(1),
		@pSort					varchar(20),
		@pPageNum				int,
		@pPageSize				int
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sRtnTable AS TABLE
	--(
	--	[wRowNum] BIGINT,
	--	[RowID] BIGINT,
	--	[wCompLocation] VARCHAR(50),
	--	[wCompLocationGrp] VARCHAR(15),
	--	[wCompNo] INT,
	--	[wCageCodeIn] VARCHAR(14),
	--	[wDate] DATE,
	--	[wCurDateTime] DATETIME2(7),
	--	[wShift] CHAR(1),
	--	[wOrgDate] DATETIME2(7),
	--	[wTranType] CHAR(2),
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wDepositor] NVARCHAR(30),
	--	[wRefNo] VARCHAR(15),
	--	[wChipCode] VARCHAR(10),
	--	[wCurrCode] VARCHAR(3),
	--	[wCurrCName] NVARCHAR(20),
	--	[wFxRate] DECIMAL(12, 6),
	--	[wAmount] DECIMAL(18, 6),
	--	[wAmount_ToNew] DECIMAL(18, 6),
	--	[wTotSetAmt] DECIMAL(18, 6),
	--	[wCashPendingAmount] DECIMAL(18, 6),
	--	[wAmountHKD] DECIMAL(18, 6),
	--	[wAmount_ToNewHKD] DECIMAL(18, 6),
	--	[wTotSetAmtHKD] DECIMAL(18, 6),
	--	[wCashPendingAmountHKD] DECIMAL(18, 6),
	--	[wType] CHAR(1),
	--	[wMType] VARCHAR(10),
	--	[wRemark] NVARCHAR(1500),
	--	[wSysRemark] NVARCHAR(1500),
	--	[wStatus] CHAR(1),
	--	[wLastSettleDate] DATE,
	--	[wGrpTotAmt] DECIMAL(18, 6),
	--	[wPeriodCodeIn] VARCHAR(14),
	--	[wPrtPage] INT,
	--	[wPrtRow] INT,
	--	[wLinkRefNo] VARCHAR(15),
	--	[wGuid] VARCHAR(30),
	--	[wUpdBy] BIGINT,
	--	[wUpdByCName] NVARCHAR(30),
	--	[wUpdDt] DATETIME2(7),
	--	[wIsInternal] CHAR(1),
	--	[wInterestYearMth] VARCHAR(6),
	--	[wIsInterest] CHAR(1),
	--	[wAuthBy] BIGINT,
	--	[wIOURid] BIGINT,
	--	[wIOUType] VARCHAR(10),
	--	[wIOURefNo] VARCHAR(15),
	--	[wCompCName] NVARCHAR(30),
	--	[wAgentCode] NVARCHAR(20),
	--	[wAgentCName] NVARCHAR(50),
	--	[wAgentEName] NVARCHAR(40),
	--	[wUpLvlAgentCodeIn] VARCHAR(14),
	--	[wAllLevelAgentCodeIn] VARCHAR(200),
	--	[wLineGrp] NVARCHAR(10),
	--	[wTel] NVARCHAR(150),
	--	[wAgentCode_Old] NVARCHAR(20),
	--	[wAgentCode_Src] NVARCHAR(20),
	--	[wIsIncludeCredit] CHAR(1),
	--	[wRate] DECIMAL(7, 4),
	--	[wIsVoid] CHAR(1),
	--	[wVoidRid] BIGINT,
	--	[wOperateRefNo] VARCHAR(20),
	--	[wForeignTourNo] VARCHAR(20),
	--	[wBPlayRefNo] VARCHAR(20),
	--	[wToken] VARCHAR(40),
	--	[wUserName] NVARCHAR(30),
	--	[wDayIssueInterest] SMALLINT,
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[wMthInterestAmt] DECIMAL(18, 4),
	--	[wMthInterestAmtGroup] DECIMAL(18, 4),
	--	[wCapitalAmt] DECIMAL(18, 4),
	--	[wCapitalAmtGroup] DECIMAL(18, 4),
	--	[wFreezeAmt] DECIMAL(18, 4),
	--	[wFreezeAmtGroup] DECIMAL(18, 4),
	--	[wYellowAmt] DECIMAL(18, 4),
	--	[wYellowAmtGroup] DECIMAL(18, 4),
	--	[wHoldChipAmt] DECIMAL(18, 4),
	--	[wHoldChipAmtGroup] DECIMAL(18, 4),
	--	[wOperateAmt] DECIMAL(18, 4),
	--	[wOperateAmtGroup] DECIMAL(18, 4),
	--	[wTotalPendingAmount] DECIMAL(20, 6),
	--	[wNewRefNo] VARCHAR(10),
	--	[wAuthCName] NVARCHAR(30),
	--	[wCustomerRowID] BIGINT,
	--	[wFBPlayRefNo] VARCHAR(20),
	--	[wIOUTranType] VARCHAR(50),
	--	[wCageCName] NVARCHAR(30),
	--	[wDept] NVARCHAR(50),
	--	[wRecordCount] INT
	--);

	--SELECT * FROM @sRtnTable srt
	--RETURN



	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCapitalTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = ISNULL(@pFmDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT;

	;WITH cteAllCapitalTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, wSysRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, wSysRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo 
			FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
		)
     ,cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wIOUType FROM arch.vwIOUTran AS vit
	)
	,cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wType FROM arch.vwSpecialIOUTran AS vsit
	)
	,tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC)
			WHEN 'RETURN' THEN
				ROW_NUMBER() OVER (ORDER BY wDate DESC)
			END AS wRowNum,
			    ct.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, 
                         ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName, '') AS wDepositor, ct.wRefNo, ct.wChipCode, ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wAmount, ct.wAmount_ToNew, 
                         ct.wTotSetAmt, ct.wAmount AS wCashPendingAmount, ct.wAmountHKD, ct.wAmount_ToNewHKD, ct.wTotSetAmtHKD, ct.wAmount AS wCashPendingAmountHKD, 
                         ct.wType, ct.wMType, ct.wRemark, ct.wSysRemark, ct.wStatus, ct.wLastSettleDate, ct.wGrpTotAmt, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, u.wCName AS wUpdByCName,
                         ct.wUpdDt, ct.wIsInternal, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURid, ct.wIOUType, ct.wIOURefNo, m.wCName AS wCompCName, a.wAgentCode, 
                         a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wTel, a.wAgentCode_Old, 
                         a.wAgentCode_Src, ct.wIsIncludeCredit, ct.wRate, ct.wIsVoid, ct.wVoidRid, ct.wOperateRefNo, ct.wForeignTourNo, ct.wBPlayRefNo, ct.wToken, 
                         u.wCName AS wUserName, ct.wDayIssueInterest, a.wAgentCode_Display, (CASE WHEN ct.wType = 'M' THEN CAST(ctAmt.wMthInterestAmt AS NUMERIC(18, 4)) 
                         ELSE 0 END) AS wMthInterestAmt, (CASE WHEN ct.wType = 'M' THEN CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) 
                         AS wMthInterestAmtGroup, (CASE WHEN ct.wType = 'S' THEN CAST(ctAmt.wCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmt, 
                         (CASE WHEN ct.wType = 'S' THEN CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmtGroup, 
                         (CASE WHEN ct.wType = 'F' THEN CAST(ctAmt.wFreezeAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmt, 
                         (CASE WHEN ct.wType = 'F' THEN CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmtGroup, 
                         (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmt.wYellowAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmt, 
                         (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmtGroup, 
                         (CASE WHEN ct.wType = 'H' THEN CAST(ctAmt.wHoldChipAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmt, 
                         (CASE WHEN ct.wType = 'H' THEN CAST(ctAmtGroup.wHoldChipAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmtGroup, 
                         (CASE WHEN ct.wType = 'O' THEN CAST(ctAmt.wOperateAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmt, 
                         (CASE WHEN ct.wType = 'O' THEN CAST(ctAmtGroup.wOperateAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmtGroup, CASE WHEN (ct.wType = 'M' OR
                         ct.wType = 'H') AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wAmount_ToNew - ct.wTotSetAmt) END AS wTotalPendingAmount, CAST(NULL 
                         AS VARCHAR(10)) AS wNewRefNo, uu.wCName AS wAuthCName, ct.wCustomerRid AS wCustomerRowID, ct.wFBPlayRefNo,tn.wIOUType AS wIOUTranType, cg.wCName AS wCageCName,
						 mlu.wTitle AS wDept
				FROM     cteAllCapitalTran AS ct WITH (NOLOCK) LEFT OUTER JOIN
                         dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo LEFT OUTER JOIN
						 dbo.mCage AS cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn LEFT OUTER JOIN
                         dbo.mAgent AS a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON ct.wUpdBy = u.RowID LEFT OUTER JOIN

						 dbo.mLookUp mlu ON
						 mlu.wType = 'DEPT'
						 AND mlu.wUserLineGrp = ''
						 AND u.wDept = mlu.wCode LEFT OUTER JOIN

                         dbo.mUsr AS uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID LEFT OUTER JOIN
                             (SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, SUM(wMthInterestAmt) AS wMthInterestAmt, SUM(wCapitalAmt) AS wCapitalAmt, SUM(wFreezeAmt) --mod by Ivan Tsang 2017/02/21 +wCageCodeIn
                               AS wFreezeAmt, SUM(wYellowAmt) AS wYellowAmt, SUM(wHoldChipAmt) AS wHoldChipAmt, SUM(wOperateAmt) AS wOperateAmt
                               FROM dbo.mAgentBal
                               GROUP BY wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode) AS ctAmt 
							   ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND
								ct.wCageCodeIn = ctAmt.wCageCodeIn AND --mod by Ivan Tsang 2017/02/21
								ct.wCurrCode = ctAmt.wCurrCode LEFT OUTER JOIN
                             (SELECT mAgentBal_1.wAgentCodeIn, mc.wLocationGrp, SUM(mAgentBal_1.wMthInterestAmt) AS wMthInterestAmtGroup, SUM(mAgentBal_1.wCapitalAmt) 
                               AS wCapitalAmtGroup, SUM(mAgentBal_1.wFreezeAmt) AS wFreezeAmtGroup, SUM(mAgentBal_1.wYellowAmt) AS wYellowAmtGroup, 
                               SUM(mAgentBal_1.wHoldChipAmt) AS wHoldChipAmtGroup, SUM(mAgentBal_1.wOperateAmt) AS wOperateAmtGroup
                               FROM dbo.mAgentBal AS mAgentBal_1 INNER JOIN
                                    dbo.mCompany AS mc ON mAgentBal_1.wCompNo = mc.wCompNo 
									--dbo.mCage as cg ON mAgentBal_1.wCageCodeIn = cg.wCageCodeIn
                               GROUP BY mAgentBal_1.wAgentCodeIn, mc.wLocationGrp) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND 
                         ctAmtGroup.wLocationGrp = m.wLocationGrp LEFT OUTER JOIN
                         dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy LEFT OUTER JOIN
                         dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID LEFT OUTER JOIN
						 dbo.mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode LEFT OUTER JOIN
						 (
							SELECT DISTINCT wRefNo,wIOUType FROM cteAllIOUTran
							UNION ALL
							SELECT DISTINCT wRefNo,wType AS wIOUType FROM cteAllSpecialIOUTran
						 ) AS tn on tn.wRefNo = ISNULL(ct.wIOURefNo,'')
		  WHERE (ISNULL(@pAgentCodeIn,'')='' OR ct.wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pAgentCName,'')='' OR a.wCName = @pAgentCName)
			AND (ISNULL(@pLineGrp,'')='' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --2017-4-25  R#30398 加上wLineGrp處理
			AND (ISNULL(@pType,'')='' OR ct.wType = @pType)
			AND (ISNULL(@pStatus,'')=CHAR(0) OR ct.wStatus = @pStatus)
			AND (ISNULL(@pTranType,'')='' OR wTranType LIKE ('%' + RTRIM(LTRIM(@pTranType)) + '%'))
			AND (ISNULL(@pRefNo,'')='' OR ct.wRefNo = @pRefNo)
			AND (ISNULL(@pCompNo,'') = '' OR ct.wCompNo = @pCompNo)
			AND (ISNULL(@pCageCodeIn,'') = '' OR ct.wCageCodeIn = @pCageCodeIn)
			AND (ISNULL(@pCurrCode,'')='' OR ct.wCurrCode = @pCurrCode)
			AND (ISNULL(@pLocation,'')='' OR m.wLocation = @pLocation)
			AND (ISNULL(@pLocationGrp,'')='' OR m.wLocationGrp = @pLocationGrp)
			AND (ISNULL(@pIOUType,'') ='' OR tn.wIOUType = @pIOUType)
			AND (@pDayIssueInterest=0 OR @pDayIssueInterest = ct.wDayIssueInterest)
			AND (ct.wCurDateTime BETWEEN @pFmDate AND @pToDate OR (@pFmDate IS NULL AND @pToDate IS NULL))
			AND (@pIsInternal = 'Y' OR ct.wIsInternal = @pIsInternal)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
	WHERE (ISNULL(@pShowStoreOutstanding,'N')='N' OR (@pShowStoreOutstanding = 'Y' AND tResult.wTotalPendingAmount > 0))
	ORDER BY wRowNum
	OFFSET (@pPageNum -1) *@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END



GO
