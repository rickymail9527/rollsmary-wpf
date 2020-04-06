SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTran_ByRowID_Queue]
(
/*取得所有Field, 等於 SELECT * FROM vwChipTran
	For sync to Cali*/
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllChipTran AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
		wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
		wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
		wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
		wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	),  cteView AS(	
		SELECT
			ct.RowID, m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
			ISNULL(mc.wCustCName,'') AS wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, 
			ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash,ct.wLocGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, 
			ct.wPrtRow, ct.wLinkRefNo,ct.wMonthlyRowID, ct.wGuid, ct.wUpdBy, ct.wUpdDt, ct.wIsInternal,ct.wIsTransfer, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURefNo, 
			m.wCName AS wCompCName,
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
			CAST(ISNULL(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,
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
			GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wCurrCode
		LEFT JOIN 
			mCustomer mc ON ct.wCustomerRid=mc.RowID
		LEFT JOIN
			mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
	)
	SELECT * 
		FROM cteView
		WHERE RowID = @pRowID;
END
GO
