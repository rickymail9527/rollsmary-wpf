SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChipTran_RowID_Offline] (
	@pRowID BIGINT
	)
AS
BEGIN
;WITH cteAllWriteChipTran AS (
	SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
      ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
      ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
      ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
      ,wIsTransfer,wLocGrpTotAmt_Cash FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (NOLOCK)
	UNION ALL
	SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
      ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
      ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
      ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
      ,wIsTransfer,wLocGrpTotAmt_Cash FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (NOLOCK) 
), cteAllReadChipTran AS (
	SELECT ect.RowID, ect.wRefNo, ect.wChipCode, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wCurDateTime, ect.wShift, ect.wOrgDate, ect.wCounter, ect.wTranType, ect.wAgentCodeIn
      ,ect.wCashChip, ect.wNNChip, ect.wCashChip_ToNew, ect.wNNChip_ToNew, ect.wStoreType, ect.wType, ect.wSysRemark, ect.wRemark, ect.wStatus, ect.wLastSettleDate, ect.wTotSetAmt_Cash
      ,ect.wTotSetAmt_NN, ect.wPeriodCodeIn, ect.wPrtPage, ect.wPrtRow, ect.wLinkRefNo, ect.wGuid, ect.wUpdBy, ect.wUpdDt, ect.wGrpTotAmt_Cash, ect.wIsInternal, ect.wIsInterest
      ,ect.wInterestYearMth, ect.wAuthBy, ect.wIOURefNo, ect.wGuidType, ect.wCustomerRid, ect.wSettleInstantTranNo, ect.wCurrCode, ect.wFxRate, ect.wMonthlyRowID, ect.wToken
      ,ect.wIsTransfer, ect.wLocGrpTotAmt_Cash FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
	  LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
	  WHERE wct.RowID IS NULL
	UNION ALL
	SELECT vct.RowID, vct.wRefNo, vct.wChipCode, vct.wCompNo, vct.wCageCodeIn, vct.wDate, vct.wCurDateTime, vct.wShift, vct.wOrgDate, vct.wCounter, vct.wTranType, vct.wAgentCodeIn
      ,vct.wCashChip, vct.wNNChip, vct.wCashChip_ToNew, vct.wNNChip_ToNew, vct.wStoreType, vct.wType, vct.wSysRemark, vct.wRemark, vct.wStatus, vct.wLastSettleDate, vct.wTotSetAmt_Cash
      ,vct.wTotSetAmt_NN, vct.wPeriodCodeIn, vct.wPrtPage, vct.wPrtRow, vct.wLinkRefNo, vct.wGuid, vct.wUpdBy, vct.wUpdDt, vct.wGrpTotAmt_Cash, vct.wIsInternal, vct.wIsInterest
      ,vct.wInterestYearMth, vct.wAuthBy, vct.wIOURefNo, vct.wGuidType, vct.wCustomerRid, vct.wSettleInstantTranNo, vct.wCurrCode, vct.wFxRate, vct.wMonthlyRowID, vct.wToken
      ,vct.wIsTransfer, vct.wLocGrpTotAmt_Cash FROM RollsMary.arch.vwChipTran AS vct WITH (NOLOCK) 
	  LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
	  WHERE wct.RowID IS NULL
), cteAllChipTran AS (
	SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
      ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
      ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
      ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
      ,wIsTransfer,wLocGrpTotAmt_Cash FROM cteAllWriteChipTran
	UNION ALL
	SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
      ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
      ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
      ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
      ,wIsTransfer,wLocGrpTotAmt_Cash FROM cteAllReadChipTran 
)
SELECT 
--RowID, wCompNo, wCageCodeIn, wCurDateTime, wShift, wOrgDate, wTranType,wAgentCodeIn,wDepositor,wRefNo
--	,wChipCode,wChipCode,wAmount, wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wTotSetAmt,wGrpTotAmt,
--	wPeriodCodeIn,w
	  ect.RowID,ect.wCompNo,ect.wCageCodeIn,ect.wDate,ect.wCurDateTime,ect.wShift,ect.wOrgDate,ect.wCounter,ect.wTranType,ect.wAgentCodeIn,ISNULL(mc.wCustCName, N'') AS wDepositor,ect.wRefNo,ect.wChipCode
      ,ect.wCashChip,ect.wNNChip,ect.wCashChip_ToNew,ect.wNNChip_ToNew,ect.wStoreType,ect.wType,ect.wSysRemark,ect.wRemark,ect.wStatus,ect.wLastSettleDate,ect.wTotSetAmt_Cash
      ,ect.wTotSetAmt_NN,ect.wPeriodCodeIn,ect.wPrtPage,ect.wPrtRow,ect.wLinkRefNo,ect.wGuid,ect.wUpdBy,ect.wUpdDt,ect.wGrpTotAmt_Cash,ect.wIsInternal,ect.wIsInterest
      ,ect.wInterestYearMth,ect.wAuthBy,ect.wIOURefNo,ect.wGuidType,ect.wCustomerRid,ect.wSettleInstantTranNo,ect.wCurrCode,ect.wFxRate,ect.wMonthlyRowID,ect.wToken
      ,ect.wIsTransfer,ect.wLocGrpTotAmt_Cash, CAST(ISNULL(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,a.wCName AS wAgentCName,a.wAgentCode, cu.wCName AS wCurrCName
	 FROM cteAllChipTran ect
	 LEFT JOIN
	RollsMary.dbo.mCompany m WITH (NOLOCK) ON m.wCompNo = ect.wCompNo
	 LEFT JOIN
	(SELECT 
    	wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
    FROM 
    	RollsMary.dbo.mAgentBal mab WITH (NOLOCK)
	INNER JOIN 
		RollsMary.dbo.mCompany mc2 ON mab.wCompNo = mc2.wCompNo
    GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ect.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ect.wCurrCode = ctAll.wCurrCode
	LEFT JOIN RollsMary.dbo.mAgent AS a ON ctAll.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCurrency AS cu ON ect.wCurrCode =  cu.wCurrCode
	LEFT JOIN RollsMary.dbo.mCustomer mc ON ect.wCustomerRid=mc.RowID
	WHERE ect.RowID = @pRowID;
END

GO
