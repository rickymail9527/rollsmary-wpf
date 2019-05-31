CREATE PROCEDURE [spq].[GetChipTran_RefNo] (
	@pRowID Bigint = 0,
	@pRefNo varchar(15),
	@pTranType char(2)
	)
AS
BEGIN

	DECLARE @sAgentCodeIn VARCHAR(14)

	SELECT * INTO #sChipTran FROM dbo.eChipTran ect WHERE 1=0


	IF @pRowID = 0
	BEGIN		
		INSERT INTO #sChipTran
		SELECT * FROM dbo.eChipTran ect 
		WHERE ect.wRefNo = @pRefNo AND ect.wTranType = @pTranType 
	END
	ELSE
    BEGIN
		INSERT INTO #sChipTran
		SELECT * FROM dbo.eChipTran ect
		WHERE ect.RowID = @pRowID 			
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

	SELECT 
	  ect.RowID,ect.wCompNo,ect.wCageCodeIn,ect.wDate,ect.wCurDateTime,ect.wShift,ect.wOrgDate,ect.wCounter,ect.wTranType,ect.wAgentCodeIn,ISNULL(mc.wCustCName, N'') AS wDepositor,ect.wRefNo,ect.wChipCode
      ,ect.wCashChip,ect.wNNChip,ect.wCashChip_ToNew,ect.wNNChip_ToNew,ect.wStoreType,ect.wType,ect.wSysRemark,ect.wRemark,ect.wStatus,ect.wLastSettleDate,ect.wTotSetAmt_Cash
      ,ect.wTotSetAmt_NN,ect.wPeriodCodeIn,ect.wPrtPage,ect.wPrtRow,ect.wLinkRefNo,ect.wGuid,ect.wUpdBy,ect.wUpdDt,ect.wGrpTotAmt_Cash,ect.wIsInternal,ect.wIsInterest
      ,ect.wInterestYearMth,ect.wAuthBy,ect.wIOURefNo,ect.wGuidType,ect.wCustomerRid,ect.wSettleInstantTranNo,ect.wCurrCode,ect.wFxRate,ect.wMonthlyRowID,ect.wToken
      ,ect.wIsTransfer,ect.wLocGrpTotAmt_Cash, CAST(ISNULL(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,a.wCName AS wAgentCName,a.wAgentCode, cu.wCName AS wCurrCName
	 FROM #sChipTran ect
	 inner JOIN	mCompany m WITH (NOLOCK) ON m.wCompNo = ect.wCompNo
	 inner JOIN	#sAgent_StoreCashChip AS ctAll ON ect.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ect.wCurrCode = ctAll.wCurrCode
	 inner JOIN mAgent AS a ON ect.wAgentCodeIn = a.wAgentCodeIn
	 inner JOIN mCurrency AS cu ON ect.wCurrCode =  cu.wCurrCode
	 LEFT JOIN mCustomer mc ON ect.wCustomerRid=mc.RowID
	 WHERE (ect.RowID = @pRowID OR @pRowID = 0) AND 
		(ect.wRefNo = @pRefNo OR @pRefNo = '') AND 
		(ect.wTranType = @pTranType OR @pTranType = '')

	IF OBJECT_ID('tempdb..#sAgent_StoreCashChip') IS NOT NULL
			DROP TABLE #sAgent_StoreCashChip

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
			DROP TABLE #sChipTran
END