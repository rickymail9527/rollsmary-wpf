CREATE PROCEDURE [spq].[GetCreditControlAgentIOUReturn] (
	@pAgentCodeIn			VARCHAR(14),
	@pIncludeSubsidiary		CHAR(1) = 'N',
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @pPageSize = -1 BEGIN
    	SET @pPageSize = 9999999;
    END

	DECLARE @sAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )

	IF @pIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @sAgentCodeIn (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @pAgentCodeIn
    END
    ELSE
    	INSERT INTO @sAgentCodeIn(wAgentCodeIn) SELECT @pAgentCodeIn
    
    
    ;WITH cteData AS (
	    SELECT
    		ag.wAgentCodeIn, ag.wAgentCode_Display, wMType = 'IOU', iou.wTranType, iou.wCurDateTime, iou.wRefNo, wRtnAmount = iou.wAmount, wRtnAmountHKD = iou.wAmountHKD, iou.wCurrCode, iou.wPenaltyRtnAmount, iou.wPenaltyRtnAmountHKD,
            ious.wAmount, ious.wAmountHKD, iou.wReturnType, ious.wAmount - ious.wTotSetAmt as wOutStanding, ious.wAmountHKD - ious.wTotSetAmtHKD as wOutStandingHKD
	    FROM
    		eIOUTran iou
		INNER JOIN
    		@sAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
			mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn
        LEFT JOIN
        	eIOUTran ious ON iou.wRefNo = ious.wRefNo AND ious.wTranType IN ('IO','SO','CIO')
	    WHERE
    		iou.wTranType IN ('IR','SR','CIR') AND ISNULL(iou.wIsVoid, 'N') != 'Y'
	    UNION
    	SELECT
    		ag.wAgentCodeIn, ag.wAgentCode_Display, wMType = CONCAT(iou.wType,'IOU'),iou.wTranType, iou.wCurDateTime, iou.wRefNo, wRtnAmount = iou.wAmount, wRtnAmountHKD = iou.wAmountHKD, iou.wCurrCode, iou.wPenaltyRtnAmount, iou.wPenaltyRtnAmount * iou.wFxRate,
            ious.wAmount, ious.wAmountHKD, ious.wReturnType, ious.wAmount - ious.wTotSetAmt as wOutStanding, ious.wAmountHKD - ious.wTotSetAmtHKD as wOutStandingHKD
	    FROM
    		eSpecialIOUTran iou
		INNER JOIN
    		@sAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
			mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn
        LEFT JOIN
        	eSpecialIOUTran ious ON iou.wRefNo = ious.wRefNo AND ious.wTranType IN ('IO','SO','CIO') 
	    WHERE
    		iou.wTranType IN ('IR','SR','CIR') AND ISNULL(iou.wIsVoid, 'N') != 'Y'
	    AND
    		iou.wAgentCodeIn = @pAgentCodeIn
    ), cteCnt AS (
		SELECT COUNT(*) AS wCnt FROM cteData cd
    )
    
	SELECT *
	FROM cteData cd, cteCnt cc
	ORDER BY wCurDateTime Desc
    OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    
    
END