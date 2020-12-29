CREATE PROCEDURE [spq].[GetChipTran_Base_ByRowID](
		@pRowID Bigint
)
AS
BEGIN
SELECT 
--RowID, wCompNo, wCageCodeIn, wCurDateTime, wShift, wOrgDate, wTranType,wAgentCodeIn,wDepositor,wRefNo
--	,wChipCode,wChipCode,wAmount, wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wTotSetAmt,wGrpTotAmt,
--	wPeriodCodeIn,w
	  ect.RowID,ect.wCompNo,ect.wCageCodeIn,ect.wDate,ect.wCurDateTime,ect.wShift,ect.wOrgDate,ect.wCounter,ect.wTranType,ect.wAgentCodeIn,ISNULL(mc.wCustCName, N'') AS wDepositor,ect.wRefNo,ect.wChipCode
      ,ect.wCashChip,ect.wNNChip,ect.wCashChip_ToNew,ect.wNNChip_ToNew,ect.wStoreType,ect.wType,ect.wSysRemark,ect.wRemark,ect.wStatus,ect.wLastSettleDate,ect.wTotSetAmt_Cash
      ,ect.wTotSetAmt_NN,ect.wPeriodCodeIn,ISNULL(ect.wPrtPage,1),ect.wPrtRow,ect.wLinkRefNo,ect.wGuid,ect.wUpdBy,ect.wUpdDt,ect.wGrpTotAmt_Cash,ect.wIsInternal,ect.wIsInterest
      ,ect.wInterestYearMth,ect.wAuthBy,ect.wIOURefNo,ect.wGuidType,ect.wCustomerRid,ect.wSettleInstantTranNo,ect.wCurrCode,ect.wFxRate,ect.wMonthlyRowID,ect.wToken
      ,ect.wIsTransfer,ect.wLocGrpTotAmt_Cash, CAST(ISNULL(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,a.wCName AS wAgentCName,a.wAgentCode, cu.wCName AS wCurrCName
	 FROM dbo.eChipTran ect
	 LEFT JOIN
	mCompany m WITH (NOLOCK) ON m.wCompNo = ect.wCompNo
	 LEFT JOIN
	(SELECT 
    	wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
    FROM 
    	mAgentBal mab WITH (NOLOCK)
	INNER JOIN 
		mCompany mc2 ON mab.wCompNo = mc2.wCompNo
    GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ect.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ect.wCurrCode = ctAll.wCurrCode
	LEFT JOIN mAgent AS a ON ctAll.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mCurrency AS cu ON ect.wCurrCode =  cu.wCurrCode
	LEFT JOIN mCustomer mc ON ect.wCustomerRid=mc.RowID
	WHERE ect.RowID = @pRowID;
END
