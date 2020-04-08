SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetSMSChip]
(
	/*
		exec test.spqGetSMSChip 9500020006
		exec test.spqGetSMSChip 9500020003
		exec test.spqGetSMSChip 4001815743
		exec test.spqGetSMSChip 1003007475
		exec test.spqGetSMSChip 1003007476
		exec test.spqGetSMSChip 1003007477
	*/
	@pChipTranID AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sAgentLine AS		NVARCHAR(100) = '',
		@sGuid AS VARCHAR(17),
		@sTranType AS VARCHAR(2);
        
	SELECT @sGuid = wGuid, @sTranType = wTranType FROM eChipTran WHERE RowID = @pChipTranID

	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
    	eChipTran ct
	INNER JOIN
		mAgentLevel al ON ct.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		ct.rowid = @pChipTranID
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC
    
	SELECT
    	TOP 1 
    	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt, 
        c.wCName AS wCageCName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
        ctAmt.wCashChipAmt AS wCashChipAmt, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmt, 
        CAST(ctAmtGroup.wCashChipAmtGroup AS NUMERIC(18, 4)) AS wCashChipAmtGroup, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmtGroup,
        CAST(credit.wMthInterestAmt AS NUMERIC(18, 4)) as wMthInterestAmt,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine
    FROM
    	eChipTran ct
	LEFT JOIN 
		mCompany mc2 ON ct.wCompNo = mc2.wCompNo
    LEFT JOIN
    	mCage c ON c.wCageCodeIn = ct.wCageCodeIn
    LEFT JOIN
    	mAgent a on a.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	mUsr u ON u.RowID = ct.wUpdBy
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn, wCompNo, wCurrCode, SUM(wStoreCashChip) AS wCashChipAmt
        FROM
        	mAgentBal
        GROUP BY
        	wAgentCodeIn, wCompNo, wCurrCode 
        ) AS ctAmt ON ctAmt.wAGentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn,mc3.wLocationGrp, SUM(wStoreCashChip) AS wCashChipAmtGroup
        FROM
        	mAgentBal mab
		INNER JOIN mCompany mc3 ON mab.wCompNo = mc3.wCompNo
        GROUP BY
        	wAgentCodeIn, mc3.wLocationGrp
        ) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND  ctAmtGroup.wLocationGrp = mc2.wLocationGrp
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
    LEFT JOIN
		-- eCreditTran credit ON ct.wAgentCodeIn = credit.wAgentCodeIn AND credit.wStatus = 'O'
		(Select wAgentCodeIn, mc3.wLocationGrp, SUM(wMthInterestAmt) AS wMthInterestAmt
		 From mAgentBal mab
		 INNER JOIN 
			mCompany mc3 ON mab.wCompNo = mc3.wCompNo
		 Group by wAgentCodeIn,  mc3.wLocationGrp) 
		 as credit ON credit.wAgentCodeIn = ct.wAgentCodeIn	AND credit.wLocationGrp = mc2.wLocationGrp
    WHERE
    	ct.RowID = @pChipTranID
		--ct.wGuid = @sGuid AND ct.wTranType = @sTranType
END



GO
