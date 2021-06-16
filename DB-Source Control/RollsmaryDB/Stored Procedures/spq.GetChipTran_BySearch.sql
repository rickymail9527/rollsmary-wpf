SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTran_BySearch]
	@pRefNo				VARCHAR(15) = '',	
	@pAgentCode			NVARCHAR(20),
	@pAgentCName		NVARCHAR(30),
	@pAgentEName		NVARCHAR(40),
	@pLineGrp			NVARCHAR(10),
	@pPageNum			INT,
	@pPageSize			INT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllChipTran AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark
		FROM arch.vwChipTran AS vct WITH (nolock) 
	),  cteData AS (
			SELECT  ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC) AS wRowNum,
						ct.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, 
                         ct.wCounter, ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName, N'') AS wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, 
                         ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, 
                         ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wMonthlyRowID, ct.wGuid, ct.wUpdBy, ct.wUpdDt, ct.wIsInternal, ct.wIsTransfer, 
                         ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURefNo, m.wCName AS wCompCName, ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wToken, 
                         ct.wCashChip + ct.wNNChip AS wTotalAmount, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
                         a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wTel, u.wCName AS wUserName, 
                         ct.wCashChip - ct.wTotSetAmt_Cash AS wCashPendingAmount, ct.wNNChip - ct.wTotSetAmt_NN AS wNNPendingAmount, a.wAgentCode_Display, 
                         CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) 
                         END AS wTotalPendingAmount, ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN AS wTotalSetAmt, CAST(ISNULL(ctAll.wTotalCashChip, 0) AS NUMERIC(18, 4)) 
                         AS wTotalCashChip, CAST(NULL AS VARCHAR(10)) AS wNewRefNo, uu.wCName AS wAuthCName, ct.wCustomerRid AS wCustomerRowID,ct.wSysRemark
	FROM            cteAllChipTran AS ct WITH (NOLOCK) LEFT OUTER JOIN
                         dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo LEFT OUTER JOIN
                         dbo.mAgent AS a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON ct.wUpdBy = u.RowID LEFT OUTER JOIN
                         dbo.mUsr AS uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID LEFT OUTER JOIN
                             (SELECT        mab.wAgentCodeIn, mab.wCurrCode, mc2.wLocationGrp, SUM(mab.wStoreCashChip) AS wTotalCashChip
                               FROM            dbo.mAgentBal AS mab WITH (NOLOCK) INNER JOIN
                                                         dbo.mCompany AS mc2 ON mab.wCompNo = mc2.wCompNo
                               GROUP BY mab.wAgentCodeIn, mab.wCurrCode, mc2.wLocationGrp) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND 
                         m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp LEFT OUTER JOIN
                         dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID LEFT OUTER JOIN
                         dbo.mCurrency AS cu ON ct.wCurrCode = cu.wCurrCode
	WHERE (ct.wRefNo LIKE @pRefNo +'%' OR
		a.wAgentCode LIKE @pAgentCode +'%' OR
		a.wCName LIKE @pAgentCName + '%' OR
		a.wEName LIKE @pAgentEName + '%') AND
		(ct.wType = 'I') AND
		(ISNULL(@pLineGrp,'') = '' OR a.wLineGrp = @pLineGrp)	 
	),cteCnt 
		AS(
			SELECT COUNT(*) AS wRecordCount
			FROM cteData		
		)
	SELECT 	cteData.*, wRecordCount
	FROM cteData,cteCnt
	ORDER BY wCurDateTime
	OFFSET (@pPageNum - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY	
END
GO
