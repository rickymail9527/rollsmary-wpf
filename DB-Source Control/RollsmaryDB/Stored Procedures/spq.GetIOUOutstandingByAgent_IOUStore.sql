SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUOutstandingByAgent_IOUStore]
(
	/*
		exec spq.GetIOUOutstandingByAgent '1000010180', 0,'mac01','','HKD','Y'
		exec spq.GetIOUOutstandingByAgent '1000010180', 0,'mac01','','HKD','N'
		
	*/
	@pAgentCodeIn			varchar(14),
    @pCompNo				INT = 0, -- 0 for ALL
	@pCageCodeIn			VARCHAR(14), -- '' for ALL
	@pLocationGrp			VARCHAR(15) = 'mac01',
    @pLineGrp				NVARCHAR(10) = '',
    @pCurrCode				VARCHAR(3) = 'HKD'
)
AS
BEGIN
	SET NOCOUNT ON;
    	
	WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wType, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
		wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wCreditDay, wRateType, wFxRate, wCounter, wIsVoid, wStatus 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wType, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
		wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wCreditDay, wRateType, wFxRate, wCounter, wIsVoid, wStatus  
		FROM arch.vwSpecialIOUTran AS vsit
	), 
	cteCompExclude AS (
		SELECT clg.wCompNo, clg.wCageCodeIn, clg.wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != @pLineGrp AND wExpireYearMth = '' AND wHaveCounter > 0
    ), 
    cteData AS (
				
		SELECT 
			iou.wAgentCodeIn,a.wAgentCode_Display,a.wCName,a.wAgentCode_Src,a.wAgentCode_Old,
			wDbType = 'SIOU' + iou.wType, iou.RowID AS wIOURid, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
            iou.wCurDateTime, iou.wCheckOutDateTime, 
            iou.wRefNo, iou.wIOUType, iou.wConditionType,
            iou.wCurrCode, wTranType, wAmount = iou.wAmount * -1, wTotSetAmt = iou.wTotSetAmt,
			wMType = iou.wType,
			wBPlayRefNo = '',
			iou.wCreditDay,
			iou.wRateType,iou.wFxRate,
			mc.wLocationGrp,
			iou.wCounter,
			mc2.wCName AS wCageCName
		FROM 
			cteAllSpecialIOUTran iou 
		
        INNER JOIN
        	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN 
			dbo.mCompany mc ON iou.wCompNo = mc.wCompNo
		INNER JOIN 
			dbo.mCage AS mc2 ON mc2.wCageCodeIn = iou.wCageCodeIn
		LEFT JOIN
        	cteCompExclude ce ON iou.wCompNo = ce.wCompNo AND ce.wLineGrp = a.wLineGrp AND ce.wCageCodeIn = iou.wCageCodeIn
		WHERE 
			iou.wAgentCodeIn = @pAgentCodeIn
		AND 
			iou.wType = 'Y'
		AND
        	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
        AND
			iou.wTranType IN ('CWO','TSO')
		AND
        	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
        	(ISNULL(@pCageCodeIn, '') = '' OR iou.wCageCodeIn = @pCageCodeIn)
        AND
        	(ce.wCompNo IS NULL OR a.wLineGrp = @pLineGrp)
        AND
        	(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
		AND 
			(@pLocationGrp = '' OR mc.wLocationGrp = @pLocationGrp)
		AND
			ISNULL(iou.wIsVoid,'N') = 'N'  
		AND     
			iou.wAmount < 0
		AND
			iou.wStatus = 'O'
    )	
    
	SELECT
		RowId = ROW_NUMBER() OVER ( ORDER BY wIOUType, wCurDateTime DESC ),
		iou.wAgentCodeIn,
		iou.wAgentCode_Display,
		iou.wCName,
		iou.wAgentCode_Src,
		iou.wAgentCode_Old,
		iou.wDbType,
		iou.wIOURid,
		iou.wCompNo,
		iou.wCageCodeIn,
		iou.wCustomerRid,
		iou.wCurDateTime,
		iou.wCheckOutDateTime,
		iou.wRefNo,
		iou.wIOUType,
		iou.wConditionType,
		iou.wCurrCode,
		iou.wTranType,
		iou.wAmount,
		iou.wTotSetAmt,
		iou.wMType,
		c.wLocationGrp,
		wCompCName = c.wCName,
		cust.wCustCName,
		iou.wRateType,
		iou.wFxRate,
		'N' AS wIsChecked,
		iou.wCageCName,
		iou.wCounter
	FROM
		cteData iou
		LEFT JOIN mCompany c ON c.wCompNo = iou.wCompNo
		LEFT JOIN mCustomer cust ON iou.wCustomerRid = cust.RowID
	WHERE
		c.wLocationGrp = @pLocationGrp
	ORDER BY
		wIOUType,
		wCurDateTime DESC;
    
END






GO
