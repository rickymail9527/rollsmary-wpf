SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ChipTran_Dtl]
/*
	版面：查數易-->集團概況-->存卡popup
	2020-06-01_15:35:23  OP#38394, OP#38832 HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷 
	2020-06-03_15:11:35 Fix bug &特別Handle 植志楊 2020-04-30 14:03:51.5782034的ChipTran(RowID=25000002133238)

	exec [spq].[GetAgentSummary_ChipTran_Dtl] '1000010180',null,'','',null,0,'','HKD',null,null,'B',null,null,'N',null,1,20, 'Y'
*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pLineGrp NVARCHAR(50),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14), -- mod by Ivan Tsang	2017/02/21
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pType CHAR(1),			 --B = 存卡 I = 存單 D = 交易碼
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

	--DECLARE @sRtnTable AS TABLE
	--(
	--	[RowID] BIGINT,
	--	[wCompLocation] VARCHAR(50),
	--	[wCompLocationGrp] VARCHAR(15),
	--	[wCompNo] INT,
	--	[wCageCodeIn] VARCHAR(14),
	--	[wDate] DATE,
	--	[wCurDateTime] DATETIME2(7),
	--	[wShift] CHAR(1),
	--	[wOrgDate] DATETIME2(7),
	--	[wCounter] VARCHAR(2),
	--	[wTranType] VARCHAR(2),
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wDepositor] NVARCHAR(30),
	--	[wRefNo] VARCHAR(15),
	--	[wChipCode] VARCHAR(10),
	--	[wCashChip] DECIMAL(18, 4),
	--	[wNNChip] DECIMAL(18, 4),
	--	[wCashChip_ToNew] DECIMAL(18, 4),
	--	[wNNChip_ToNew] DECIMAL(18, 4),
	--	[wStoreType] VARCHAR(10),
	--	[wType] CHAR(1),
	--	[wRemark] NVARCHAR(1500),
	--	[wSysRemark] NVARCHAR(1500),
	--	[wStatus] CHAR(1),
	--	[wLastSettleDate] DATE,
	--	[wTotSetAmt_Cash] DECIMAL(18, 4),
	--	[wTotSetAmt_NN] DECIMAL(18, 4),
	--	[wGrpTotAmt_Cash] DECIMAL(18, 4),
	--	[wLocGrpTotAmt_Cash] DECIMAL(18, 4),
	--	[wPeriodCodeIn] VARCHAR(14),
	--	[wPrtPage] INT,
	--	[wPrtRow] INT,
	--	[wLinkRefNo] VARCHAR(15),
	--	[wMonthlyRowID] BIGINT,
	--	[wGuid] VARCHAR(30),
	--	[wUpdBy] BIGINT,
	--	[wUpdDt] DATETIME2(7),
	--	[wIsInternal] CHAR(1),
	--	[wIsTransfer] CHAR(1),
	--	[wInterestYearMth] VARCHAR(6),
	--	[wIsInterest] CHAR(1),
	--	[wAuthBy] BIGINT,
	--	[wCompCName] NVARCHAR(30),
	--	[wCurrCode] VARCHAR(3),
	--	[wCurrCName] NVARCHAR(20),
	--	[wFxRate] DECIMAL(12, 6),
	--	[wToken] VARCHAR(40),
	--	[wIOURefNo] VARCHAR(15),
	--	[wTotalAmount] DECIMAL(19, 4),
	--	[wAgentCode] NVARCHAR(20),
	--	[wAgentCode_Old] NVARCHAR(20),
	--	[wAgentCode_Src] NVARCHAR(20),
	--	[wAgentCName] NVARCHAR(50),
	--	[wAgentEName] NVARCHAR(40),
	--	[wUpLvlAgentCodeIn] VARCHAR(14),
	--	[wAllLevelAgentCodeIn] VARCHAR(200),
	--	[wLineGrp] NVARCHAR(10),
	--	[wViewGrp] NVARCHAR(10),
	--	[wTel] NVARCHAR(150),
	--	[wUpdByCName] NVARCHAR(30),
	--	[wCashPendingAmount] DECIMAL(19, 4),
	--	[wNNPendingAmount] DECIMAL(19, 4),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[wTotalPendingAmount] DECIMAL(21, 4),
	--	[wTotalSetAmt] DECIMAL(19, 4),
	--	[wNewRefNo] VARCHAR(10),
	--	[wAuthCName] NVARCHAR(30),
	--	[wCustomerRowID] BIGINT,
	--	[wCageCName] NVARCHAR(30),
	--	[wIsSysTran] VARCHAR(1),
	--	[wDept] NVARCHAR(50),
	--	[wRecordCount] INT
	--);

	--SELECT * FROM @sRtnTable
	--RETURN;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sIsShowChip_Discount VARCHAR(1) = 'N',
			@sUseArcheChipTran VARCHAR(1);

	SET @sIsShowChip_Discount = CASE WHEN @pType = 'D' THEN 'Y' ELSE 'N' END 
	SET @pType = CASE WHEN @pType = 'D' THEN 'B' ELSE @pType END 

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

	--OP#38394 外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC;

	WITH cteComp
	AS (
		SELECT wCompNo,
			wLocation,
			wLocationGrp,
			wCName
		FROM mCompany(NOLOCK)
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
		FROM mAgent(NOLOCK)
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
	cteAllChipTran 
	AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('DTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END 
		FROM dbo.eChipTran AS ect WITH (nolock) 
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wSysRemark, wIOURefNo, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('DTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END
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
		INNER JOIN mCage cg
			ON cg.wCageCodeIn = ct.wCageCodeIn
		WHERE 
			--交易碼獨立顯示
			((@sIsShowChip_Discount = 'Y' AND wStoreType = 'CHIP_DIS') OR (@sIsShowChip_Discount = 'N' AND wStoreType != 'CHIP_DIS'))
			AND (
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
	cteDataSource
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
			ct.wIsSysTran,
			mlu.wTitle AS wDept
		FROM cteChipTran ct
		INNER JOIN cteAgent a(NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT JOIN dbo.mLookUp mlu ON
			mlu.wType = 'DEPT'
			AND mlu.wUserLineGrp = ''
			AND u.wDept = mlu.wCode
		LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
		LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn  --OP#38394
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --OP#38394 外線團
							WHERE a.wLineGrp = mclg.wLineGrp
								AND ct.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
		WHERE　(@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)     --	2020-06-03_15:11:35 Fix bug &特別Handle 植志楊 2020-04-30 14:03:51.5782034的ChipTran(RowID=25000002133238)
			AND NOT (ct.RowID = 25000002133238 OR (ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		),
	cteData AS (
		SELECT cd.RowID,
               cd.wCompLocation,
               cd.wCompLocationGrp,
               cd.wCompNo,
               cd.wCageCodeIn,
               cd.wDate,
               cd.wCurDateTime,
               cd.wShift,
               cd.wOrgDate,
               cd.wCounter,
               cd.wTranType,
               cd.wAgentCodeIn,
               cd.wDepositor,
               cd.wRefNo,
               cd.wChipCode,
               cd.wCashChip,
               cd.wNNChip,
               cd.wCashChip_ToNew,
               cd.wNNChip_ToNew,
               cd.wStoreType,
               cd.wType,
               cd.wRemark,
               cd.wSysRemark,
               cd.wStatus,
               cd.wLastSettleDate,
               cd.wTotSetAmt_Cash,
               cd.wTotSetAmt_NN,
               cd.wGrpTotAmt_Cash,
               cd.wLocGrpTotAmt_Cash,
               cd.wPeriodCodeIn,
               cd.wPrtPage,
               cd.wPrtRow,
               cd.wLinkRefNo,
               cd.wMonthlyRowID,
               cd.wGuid,
               cd.wUpdBy,
               cd.wUpdDt,
               cd.wIsInternal,
               cd.wIsTransfer,
               cd.wInterestYearMth,
               cd.wIsInterest,
               cd.wAuthBy,
               cd.wCompCName,
               cd.wCurrCode,
               cd.wCurrCName,
               cd.wFxRate,
               cd.wToken,
               cd.wIOURefNo,
               cd.wTotalAmount,
               cd.wAgentCode,
               cd.wAgentCode_Old,
               cd.wAgentCode_Src,
               cd.wAgentCName,
               cd.wAgentEName,
               cd.wUpLvlAgentCodeIn,
               cd.wAllLevelAgentCodeIn,
               cd.wLineGrp,
               cd.wViewGrp,
               cd.wTel,
               cd.wUpdByCName,
               cd.wCashPendingAmount,
               cd.wNNPendingAmount,
               cd.wAgentCode_Display,
               cd.wTotalPendingAmount,
               cd.wTotalSetAmt,
               cd.wNewRefNo,
               cd.wAuthCName,
               cd.wCustomerRowID,
               cd.wCageCName,
               cd.wIsSysTran,
			   cd.wDept
		FROM cteDataSource cd		
		INNER JOIN dbo.mAgent ma
		ON cd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg 
		ON ma.wLineGrp = mclg.wLineGrp 
		AND cd.wCompNo = mclg.wCompNo 
		AND cd.wCageCodeIn = mclg.wCageCodeIn 
		AND mclg.wExpireYearMth = '' 
		AND mclg.wHaveCounter = 1
		AND mclg.wLineGrp != ''
		WHERE mclg.RowID IS NULL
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
		OPTION (RECOMPILE);

	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
		DROP TABLE #sCompanyLineGrp;
END





GO
