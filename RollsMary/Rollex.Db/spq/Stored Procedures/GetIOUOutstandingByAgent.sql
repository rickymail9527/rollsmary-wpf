CREATE PROCEDURE [spq].[GetIOUOutstandingByAgent]
(
	/*
		exec spq.GetIOUOutstandingByAgent '1000010180', 0,'mac01','','HKD','Y'
		exec spq.GetIOUOutstandingByAgent '1000010180', 0,'mac01','','HKD','N'
		
	*/
	@pAgentCodeIn			varchar(14),
    @pCompNo				INT = 0, -- 0 for ALL
	@pLocationGrp			VARCHAR(15) = 'mac01',
    @pLineGrp				NVARCHAR(10) = '',
    @pCurrCode				VARCHAR(3) = 'HKD',
	@pShowSubsidiary		CHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    

	;WITH cteFilterAgent AS (
		SELECT wAgentCodeIn
		FROM dbo.mAgentLevel
		WHERE wLvlAgentCodeIn = @pAgentCodeIn
			AND wExpireYearMth = ''
			AND  (wAgentCodeIn != @pAgentCodeIn AND @pShowSubsidiary = 'Y') OR
            (wAgentCodeIn = @pAgentCodeIn AND @pShowSubsidiary = 'N')
		GROUP BY wAgentCodeIn
	),cteIOUPenalty	AS (
		SELECT wIOURid
			,SUM(iouP.wCurPenalty - iouP.wTotSettleAmt) AS wCurPenalty
		FROM eIOUPenalty ioup
		WHERE ioup.wDisable_Current = 0
			AND ioup.wDisable_Permanent = 0
			AND ioup.wActionType = ''
			AND wStatus = 'O'
			AND wMType = 'IOU'
		GROUP BY wIOURid
	),cteSIOUPenalty AS (
	    SELECT
    		wIOURid, SUM(iouP.wCurPenalty - iouP.wTotSettleAmt) AS wCurPenalty
    	FROM
	    	eIOUPenalty ioup 
        WHERE
        	ioup.wDisable_Current = 0 AND ioup.wDisable_Permanent = 0 AND ioup.wActionType = '' AND wStatus='O' And wMType in ('F', 'Y') 
        GROUP BY
        	wIOURid
    ),
    cteFreeze AS (
    	SELECT
        	wIOURefNo, wFreezeAmt = SUM(ctf.wFreezeAmt - ctf.wSettleAmt)
    	FROM
        	eCapitalTranFreezeDtl ctf
        GROUP BY
        	ctf.wIOURefNo
    ),
    cteCompExclude AS (
		SELECT clg.wCompNo, clg.wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != @pLineGrp AND wExpireYearMth = '' AND wHaveCounter > 0
    ), 
    cteData AS (
		SELECT 
			iou.wAgentCodeIn,a.wAgentCode_Display,a.wCName,a.wAgentCode_Src,a.wAgentCode_Old,
			wDbType = 'IOU', iou.RowID AS wIOURid, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
            iou.wCurDateTime, iou.wCheckOutDateTime,
            iou.wRefNo, iou.wIOUType, iou.wConditionType,
            iou.wCurrCode, wTranType, iou.wAmount, iou.wTotSetAmt,
			ISNULL(ioup.wCurPenalty, 0) AS wPenaltyAmt,
            wMType = iou.wIOUType,
			wBPlayRefNo = ISNULL(iou.wBPlayRefNo,''),
			iou.wCreditDay,
			iou.wRateType,iou.wFxRate
		FROM 
			eIOUTran iou 
		INNER JOIN 
			cteFilterAgent fa ON iou.wAgentCodeIn = fa.wAgentCodeIn
        INNER JOIN
        	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN 
			dbo.mCompany mc ON iou.wCompNo = mc.wCompNo
		LEFT JOIN
			cteIOUPenalty ioup ON iou.RowID = ioup.wIOURid
        LEFT JOIN
        	cteCompExclude ce ON iou.wCompNo = ce.wCompNo AND ce.wLineGrp = a.wLineGrp 
		WHERE 
			RIGHT(iou.wTranType, 1) = 'O'
        AND
        	((iou.wAmount - iou.wTotSetAmt) > 0 OR ISNULL(ioup.wCurPenalty, 0) > 0)
		AND
        	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
        	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
        AND
        	(ce.wCompNo IS NULL OR a.wLineGrp = @pLineGrp)
        AND
        	(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
		AND 
			(@pLocationGrp = '' OR mc.wLocationGrp = @pLocationGrp)
		AND
			ISNULL(iou.wIsVoid,'N') = 'N'    
		AND 
			(iou.wStatus = 'O' OR ISNULL(ioup.wCurPenalty, 0) > 0)  

		UNION
		
		SELECT 
			iou.wAgentCodeIn,a.wAgentCode_Display,a.wCName,a.wAgentCode_Src,a.wAgentCode_Old,
			wDbType = 'SIOU' + iou.wType, iou.RowID, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
            iou.wCurDateTime, iou.wCheckOutDateTime, 
            iou.wRefNo, iou.wIOUType, iou.wConditionType,
            iou.wCurrCode, wTranType, wAmount = iou.wAmount, wTotSetAmt = iou.wTotSetAmt,
			ISNULL(sioup.wCurPenalty, 0) AS wPenaltyAmt,
			wMType = iou.wType,
			wBPlayRefNo = '',
			iou.wCreditDay,
			iou.wRateType,iou.wFxRate
		FROM 
			eSpecialIOUTran iou 
		INNER JOIN 
			cteFilterAgent fa ON iou.wAgentCodeIn = fa.wAgentCodeIn
        INNER JOIN
        	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN 
			dbo.mCompany mc ON iou.wCompNo = mc.wCompNo
        LEFT JOIN
			cteSIOUPenalty sioup ON iou.RowID = sioup.wIOURid
		LEFT JOIN
        	cteCompExclude ce ON iou.wCompNo = ce.wCompNo AND ce.wLineGrp = a.wLineGrp
		WHERE 
			iou.wType In ('F','Y')
		AND
        	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
        AND
			iou.wTranType IN ('SO','IO','CIO')
        AND
        	((iou.wAmount - iou.wTotSetAmt) > 0 OR ISNULL(sioup.wCurPenalty, 0) > 0)
		AND
        	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
        AND
        	(ce.wCompNo IS NULL OR a.wLineGrp = @pLineGrp)
        AND
        	(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
		AND 
			(@pLocationGrp = '' OR mc.wLocationGrp = @pLocationGrp)
		AND
			ISNULL(iou.wIsVoid,'N') = 'N'   
		AND 
			(iou.wStatus = 'O' OR ISNULL(sioup.wCurPenalty, 0) > 0)   
    )
    
    SELECT 
    	RowId = ROW_NUMBER() OVER(ORDER BY wIOUType, wCurDateTime DESC),
		iou.wAgentCodeIn,iou.wAgentCode_Display,iou.wCName,iou.wAgentCode_Src,iou.wAgentCode_Old,
 		iou.wDbType, iou.wIOURid, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
		iou.wCurDateTime, iou.wCheckOutDateTime, 
        iou.wRefNo, iou.wIOUType, iou.wConditionType,
		iou.wCurrCode, iou.wTranType, iou.wAmount, iou.wTotSetAmt,
		iou.wPenaltyAmt, iou.wMType,
		c.wLocationGrp,
        wFreezeAmt = ISNULL(fre.wFreezeAmt, 0),
        wCompCName = c.wCName,
        cust.wCustCName,
        --For Input
		wInputIOURtnAmt = CAST(0 AS NUMERIC(18, 4)),
		wInputPenaltyRtnAmt = CAST(0 AS NUMERIC(18, 4)),
		iou.wBPlayRefNo,
		iou.wCreditDay,
		iou.wRateType,iou.wFxRate
    FROM 
    	cteData iou
    LEFT JOIN
    	cteFreeze fre ON iou.wRefNo = fre.wIOURefNo
    LEFT JOIN
    	mCompany c ON c.wCompNo = iou.wCompNo
    LEFT JOIN
      	mCustomer cust ON iou.wCustomerRid = cust.RowID
	WHERE 
		c.wLocationGrp = @pLocationGrp
    ORDER BY
    	wIOUType, wCurDateTime DESC
    
END