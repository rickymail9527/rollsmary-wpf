SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTran_RefNo] (
	@pRowID Bigint = 0,
	@pRefNo varchar(15),
	@pTranType char(2)
	)
AS
BEGIN
	--DECLARE @sResult TABLE
	--(
	--	[RowID] BIGINT NOT NULL,
	--	[wCompNo] INT NOT NULL,
	--	[wCageCodeIn] VARCHAR(14) NOT NULL,
	--	[wDate] DATE NOT NULL,
	--	[wCurDateTime] DATETIME2(7) NOT NULL,
	--	[wShift] CHAR(1) NOT NULL,
	--	[wOrgDate] DATETIME2(7) NOT NULL,
	--	[wCounter] VARCHAR(2) NOT NULL,
	--	[wTranType] VARCHAR(2) NOT NULL,
	--	[wAgentCodeIn] VARCHAR(14) NOT NULL,
	--	[wDepositor] NVARCHAR(30) NOT NULL,
	--	[wRefNo] VARCHAR(15),
	--	[wChipCode] VARCHAR(10) NOT NULL,
	--	[wCashChip] DECIMAL(18, 4) NOT NULL,
	--	[wNNChip] DECIMAL(18, 4) NOT NULL,
	--	[wCashChip_ToNew] DECIMAL(18, 4),
	--	[wNNChip_ToNew] DECIMAL(18, 4),
	--	[wStoreType] VARCHAR(10),
	--	[wType] CHAR(1),
	--	[wSysRemark] NVARCHAR(1500),
	--	[wRemark] NVARCHAR(1500),
	--	[wStatus] CHAR(1),
	--	[wLastSettleDate] DATE,
	--	[wTotSetAmt_Cash] DECIMAL(18, 4),
	--	[wTotSetAmt_NN] DECIMAL(18, 4),
	--	[wPeriodCodeIn] VARCHAR(14),
	--	[wPrtPage] INT,
	--	[wPrtRow] INT,
	--	[wLinkRefNo] VARCHAR(15),
	--	[wGuid] VARCHAR(30),
	--	[wUpdBy] BIGINT,
	--	[wUpdDt] DATETIME2(7),
	--	[wGrpTotAmt_Cash] DECIMAL(18, 4),
	--	[wIsInternal] CHAR(1) NOT NULL,
	--	[wIsInterest] CHAR(1) NOT NULL,
	--	[wInterestYearMth] VARCHAR(6),
	--	[wAuthBy] BIGINT NOT NULL,
	--	[wIOURefNo] VARCHAR(15),
	--	[wGuidType] VARCHAR(15),
	--	[wCustomerRid] BIGINT,
	--	[wSettleInstantTranNo] VARCHAR(20),
	--	[wCurrCode] VARCHAR(3),
	--	[wFxRate] DECIMAL(12, 6),
	--	[wMonthlyRowID] BIGINT,
	--	[wToken] VARCHAR(40),
	--	[wIsTransfer] CHAR(1) NOT NULL,
	--	[wLocGrpTotAmt_Cash] DECIMAL(18, 4),
	--	[wTotalCashChip] DECIMAL(18, 4),
	--	[wAgentCName] NVARCHAR(50),
	--	[wAgentCode] NVARCHAR(20) NOT NULL,
	--	[wCurrCName] NVARCHAR(20) NOT NULL,
	--	[wCanWithdraw] VARCHAR(1) NOT NULL
	--);

	--SELECT * FROM @sResult

	DECLARE @sAgentCodeIn VARCHAR(14)

	SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, 
		wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, 
		wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
	INTO #sChipTran FROM dbo.eChipTran ect WHERE 1=0


	IF @pRowID = 0
	BEGIN		
		INSERT INTO #sChipTran
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, 
		wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, 
		wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
		FROM dbo.eChipTran ect 
		WHERE ect.wRefNo = @pRefNo AND ect.wTranType = @pTranType 
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, 
		wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, 
		wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
		FROM arch.vwChipTran vct 
		WHERE vct.wRefNo = @pRefNo AND vct.wTranType = @pTranType 
	END
	ELSE
    BEGIN
		INSERT INTO #sChipTran
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, 
		wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, 
		wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp 
		FROM dbo.eChipTran ect
		WHERE ect.RowID = @pRowID 
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, 
		wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, 
		wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp 
		FROM arch.vwChipTran vct 
		WHERE vct.RowID = @pRowID 
	END 





	SELECT 
    	mab.wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
	INTO
		#sAgent_StoreCashChip  
    FROM 
    	mAgentBal mab WITH (NOLOCK)
	INNER JOIN 
		#sChipTran ct ON mab.wAgentCodeIn = ct.wAgentCodeIn
	INNER JOIN 
		mCompany mc2 ON mab.wCompNo = mc2.wCompNo

    GROUP BY mab.wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp

	;WITH cteAllChipTranMapping AS (
		SELECT RowID, wChipTranRid, wType FROM dbo.eChipTranMapping AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wChipTranRid, wType FROM arch.vwChipTranMapping AS vct WITH (nolock) 
	)

	SELECT 
	  ect.RowID,ect.wCompNo,ect.wCageCodeIn,ect.wDate,ect.wCurDateTime,ect.wShift,ect.wOrgDate,ect.wCounter,ect.wTranType,ect.wAgentCodeIn,ISNULL(mc.wCustCName, N'') AS wDepositor,ect.wRefNo,ect.wChipCode
      ,ect.wCashChip,ect.wNNChip,ect.wCashChip_ToNew,ect.wNNChip_ToNew,ect.wStoreType,ect.wType,ect.wSysRemark,ect.wRemark,ect.wStatus,ect.wLastSettleDate,ect.wTotSetAmt_Cash
      ,ect.wTotSetAmt_NN,ect.wPeriodCodeIn,ect.wPrtPage,ect.wPrtRow,ect.wLinkRefNo,ect.wGuid,ect.wUpdBy,ect.wUpdDt,ect.wGrpTotAmt_Cash,ect.wIsInternal,ect.wIsInterest
      ,ect.wInterestYearMth,ISNULL(ect.wAuthBy,0) AS wAuthBy,ect.wIOURefNo,ect.wGuidType,ect.wCustomerRid,ect.wSettleInstantTranNo,ect.wCurrCode,ect.wFxRate,ect.wMonthlyRowID,ect.wToken
      ,ect.wIsTransfer,ect.wLocGrpTotAmt_Cash, CAST(ISNULL(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,a.wCName AS wAgentCName,a.wAgentCode, cu.wCName AS wCurrCName,
		CASE WHEN ect.wType = 'I' AND ect.wStatus = 'O' AND ect.wTranType = 'CS' AND ectm.RowID IS NULL THEN 'Y' ELSE 'N' END AS wCanWithdraw
	 FROM #sChipTran ect
	 inner JOIN	mCompany m WITH (NOLOCK) ON m.wCompNo = ect.wCompNo
	 inner JOIN	#sAgent_StoreCashChip AS ctAll ON ect.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ect.wCurrCode = ctAll.wCurrCode
	 inner JOIN mAgent AS a ON ect.wAgentCodeIn = a.wAgentCodeIn
	 inner JOIN mCurrency AS cu ON ect.wCurrCode =  cu.wCurrCode
	 LEFT JOIN mCustomer mc ON ect.wCustomerRid=mc.RowID
	 LEFT JOIN cteAllChipTranMapping ectm
					ON ect.RowID = ectm.wChipTranRid
					AND ectm.wType IN ('BPlay_B','ROLLING_I')
	 WHERE (ect.RowID = @pRowID OR @pRowID = 0) AND 
		(ect.wRefNo = @pRefNo OR @pRefNo = '') AND 
		(ect.wTranType = @pTranType OR @pTranType = '')

	IF OBJECT_ID('tempdb..#sAgent_StoreCashChip') IS NOT NULL
			DROP TABLE #sAgent_StoreCashChip

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
			DROP TABLE #sChipTran
END


GO
