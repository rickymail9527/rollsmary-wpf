SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUOutstandingByAgent]
(
	/*
		exec dbo.spqGetIOUOutstandingByAgent '1000010180', 0,'mac01',''
		exec dbo.spqGetIOUOutstandingByAgent '1000010209', 0,''
		
	*/
	@pAgentCodeIn			varchar(14),
    @pCompNo				INT = 0, -- 0 for ALL
	@pLocationGrp			VARCHAR(15),
    @pLineGrp				NVARCHAR(10) = '',
    @pCurrCode				VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
    
    IF ISNULL(@pCurrCode, '') = '' BEGIN
    	SELECT 
        	TOP 1
        	@pCurrCode = wCurrCode 
        FROM 
        	mCompany c
        WHERE 
        	(@pCompNo = 0 OR wCompNo = @pCompNo)
        AND
        	(@pLocationGrp = '' OR c.wLocationGrp = @pLocationGrp)
        AND
        	c.wStatus = 'A'
        ORDER BY
        	c.wMain DESC, wCompNo
    END
    
    ;WITH cteIOUPenalty AS (
	    SELECT
    		wIOURid, SUM(iouP.wCurPenalty - iouP.wTotSettleAmt) AS wCurPenalty
    	FROM
	    	eIOUPenalty ioup 
        WHERE
        	ioup.wDisable_Current = 0 AND ioup.wDisable_Permanent = 0 AND ioup.wActionType = '' AND wStatus='O' And wMType ='IOU'
        GROUP BY
        	wIOURid
    ),
	cteSIOUPenalty AS (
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
			wDbType = 'IOU', iou.RowID AS wIOURid, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
            iou.wCurDateTime, iou.wCheckOutDateTime,
            iou.wRefNo, iou.wIOUType, iou.wConditionType,
            wCurrCode, wTranType, iou.wAmount, iou.wTotSetAmt,
			ISNULL(ioup.wCurPenalty, 0) AS wPenaltyAmt,
            wMType = iou.wIOUType,
			wBPlayRefNo = ISNULL(iou.wBPlayRefNo,'')
		FROM 
			eIOUTran iou 
        INNER JOIN
        	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteIOUPenalty ioup ON iou.RowID = ioup.wIOURid
        LEFT JOIN
        	cteCompExclude ce ON iou.wCompNo = ce.wCompNo AND ce.wLineGrp = a.wLineGrp 
		WHERE 
			iou.wAgentCodeIn = @pAgentCodeIn AND RIGHT(iou.wTranType, 1) = 'O'
        AND
        	((iou.wAmount - iou.wTotSetAmt) > 0 OR ioup.wCurPenalty > 0)
		AND
        	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
        	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
        AND
        	(ce.wCompNo IS NULL OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
        AND
        	(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
		AND
			(iou.wCompNo in (Select wCompNo from mCompanyLineGrp where wLineGrp=isnull(@pLineGrp,'')) or @pLineGrp ='')

		UNION
		
		SELECT 
			wDbType = 'SIOU' + iou.wType, iou.RowID, iou.wCompNo, iou.wCageCodeIn, iou.wCustomerRid,
            iou.wCurDateTime, iou.wCheckOutDateTime, 
            iou.wRefNo, iou.wIOUType, iou.wConditionType,
   --         wCurrCode, wTranType, wAmount = iou.wAmountHKD, wTotSetAmt = iou.wTotSetAmtHKD,
			--ISNULL(sioup.wCurPenaltyHKD, 0) AS wPenaltyAmt,
			wCurrCode, wTranType, wAmount = iou.wAmount, wTotSetAmt = iou.wTotSetAmt,
			ISNULL(sioup.wCurPenalty, 0) AS wPenaltyAmt,
			wMType = iou.wType,
			wBPlayRefNo = ''
		FROM 
			eSpecialIOUTran iou 
        INNER JOIN
        	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN
			cteSIOUPenalty sioup ON iou.RowID = sioup.wIOURid
		LEFT JOIN
        	cteCompExclude ce ON iou.wCompNo = ce.wCompNo AND ce.wLineGrp = a.wLineGrp
		WHERE 
			iou.wType In ('F','Y')
 		AND 
			iou.wAgentCodeIn = @pAgentCodeIn
		AND
        	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
        AND
			iou.wTranType IN ('SO','IO','CIO')
        AND
        	((iou.wAmount - iou.wTotSetAmt) > 0 OR sioup.wCurPenalty > 0)
		AND
        	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
        AND
        	(ce.wCompNo IS NULL OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
        --AND --澳門之外的地方不能有海外, 營運單, 唔知點張個amount轉番去本地貨幣
        --	@pLocationGrp = 'mac01'
        --AND --不確定其他存款是否可以 外幣 歸還營運, 海外單
        --	@pCurrCode = 'HKD'
		AND
        	(@pCurrCode = '' OR iou.wSettleCurrCode = @pCurrCode)
		AND
			(iou.wCompNo in (Select wCompNo from mCompanyLineGrp where wLineGrp=isnull(@pLineGrp,'')) or @pLineGrp ='')
    )
    
    SELECT 
    	RowId = ROW_NUMBER() OVER(ORDER BY wIOUType, wCurDateTime DESC),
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
		iou.wBPlayRefNo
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



GO
