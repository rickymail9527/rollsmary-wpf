SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSCustChip]
(
	/*
		exec dbo.spqGetSMSCustChip 3400010001
	*/
	@pChipTranID AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    

	;WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wRefNo, wChipCode, wAuthBy, wCashChip, wNNChip, 
		wCashChip_ToNew, wNNChip_ToNew, wCurrCode, wCustomerRid, wCurrCode wStoreType, wType, wRemark, wStatus, wLastSettleDate, 
		wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wOrgDate, wCounter, wTranType, wAgentCodeIn FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wRefNo, wChipCode, wAuthBy, wCashChip, wNNChip, 
		wCashChip_ToNew, wNNChip_ToNew, wCurrCode, wCustomerRid, wCurrCode wStoreType, wType, wRemark, wStatus, wLastSettleDate, 
		wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 
		wOrgDate, wCounter, wTranType, wAgentCodeIn FROM arch.vwCustomerChipTran AS vcct
	)
	SELECT
    	TOP 1 
    	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, 
		ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
		isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, 
		ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, 
		ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, 
		ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, 
		ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt, 
        mcl.wLineGrpCompCName AS wCageCName, mcl.wLineGrpCompEName AS wCageEName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
        u.wUsrID, u.wCName AS wUpdByCName,
        uA.wUsrID AS wAuthByUsrId, uA.wCName AS wAuthByCName,
		ct.wCurrCode,mc.wTelbCustomerID,mStatus.wTelbStatus,wCustomerRid
    FROM
    	cteAllCustomerChipTran ct
	LEFT JOIN 
		mCompany mc2 ON ct.wCompNo = mc2.wCompNo
    LEFT JOIN
    	mCage c ON c.wCageCodeIn = ct.wCageCodeIn
	INNER JOIN 
		dbo.mCompanyLineGrp mcl ON mcl.wCompNo = mc2.wCompNo AND mcl.wLineGrp = '' AND mcl.wExpireYearMth = ''
    LEFT JOIN
    	mAgent a on a.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	mUsr u ON u.RowID = ct.wUpdBy
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
   LEFT JOIN 
		(
		SELECT TOP 1 wCustomerID,CASE WHEN wRollingStatus = 2 THEN 'C' ELSE 'O' END AS wTelbStatus FROM dbo.mCustomerTelebetLog WHERE
			wCustomerID = (
							SELECT
								mc.wTelbCustomerID
							FROM
    							cteAllCustomerChipTran ct
							LEFT JOIN 
								mCustomer mc on ct.wCustomerRid=mc.RowID
    						WHERE
    							ct.RowID = @pChipTranID)  AND 
			 wType = 'CUSTLOG' AND wSessionID > 0 AND wRollingStatus!= 9 AND wRollTranID > 0
		ORDER BY wCurDateTime DESC 
		) mStatus ON mStatus.wCustomerID = mc.wTelbCustomerID
    WHERE
    	ct.RowID = @pChipTranID
END




GO
