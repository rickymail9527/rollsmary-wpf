SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoAgentPenaltyLst]
(
	/*
		exec uoa.spqGetUoAgentPenaltyLst '1000010180', '2014-04-09'
	*/
	@pAgentCodeIn varchar(14),
    @pDateTime			AS	DATETIME2(6),
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)

	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
    IF  @pDateTime IS NULL OR @pDateTime = '0001-01-01 00:00:00' BEGIN
		;WITH ctePenalty AS (
			SELECT
				wIOURid, SUM(
				case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
					wCurPenaltyHKD - wTotSettleAmtHKD
				else
					wCurPenalty - wTotSettleAmt
				end ) AS wPenaltyAmt
			FROM 
				eIOUPenalty iouP
			WHERE
				iouP.wAgentCodeIn = @pAgentCodeIn
			AND
				iouP.wStatus = 'O'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
			AND
				iouP.wActionType=''
			AND 
				iouP.wMType = 'IOU'
			AND
				(iouP.wCurrCode = @pCurrCode or @pCurrCode = '')
			GROUP BY
				iouP.wIOURid
		)
    
		SELECT
			iou.wCurDateTime, iou.wRefNo, 
			case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
				(iou.wAmountHKD - iou.wTotSetAmtHKD) 
			else 
				(iou.wAmount - iou.wTotSetAmt) 
			end as wAmount,
            c.wCName AS wCompCName, iouP.wPenaltyAmt
		FROM 
			ctePenalty iouP
		INNER JOIN
			eIOUTran iou ON iouP.wIOURid = iou.rowid
        LEFT JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo
        ORDER BY
        	iou.wCurDatetime DESC
    END
    -- BACK DAY  -----------------------------------------------------------------------------------------------
    ELSE BEGIN
		;WITH cteBackDayOutstanding AS (
        	SELECT 
            	iou.wRefNo
            FROM 
            	eIOUTran iou 
            WHERE 
    			iou.wAgentCodeIn = @pAgentCodeIn
            AND
    	     	iou.wTranType IN ('SO','IO','CIO','PO')
            AND
            	iou.wCurDateTime <= @pDateTime
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @pDateTime)
                )
            GROUP BY 
            	iou.wRefNo
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wRefNo, SUM(case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end) AS wAmount
		    FROM
    			eIOUTran iou
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR','PR')
            AND
            	iou.wAgentCodeIn = @pAgentCodeIn
            AND
	         	wCurDateTime <= @pDateTime
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wRefNo
       ), cteBackDayPenalty AS (
			SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then iouPD.wCurPenaltyHKD else iouPD.wCurPenalty end ,4)) AS wPenaltyAmt 
            FROM 
            	eIOUPenalty iouP
            INNER JOIN
            	eIOUPenaltyDtl iouPD ON iouPD.wStatus='A' AND iouP.RowID = iouPD.wPenaltyRID
            WHERE
    	    	iouP.wAgentCodeIn = @pAgentCodeIn
	        AND
            	iouP.wActionType = ''
			AND 
				iouP.wMType = 'IOU'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            AND
            	iouPD.wDate <= @pDateTime 
            AND
            	(iouP.wStatus = 'O' OR (iouP.wStatus = 'C' AND ISNULL(iouP.wLastSettleDate,GETDATE()) >= @pDateTime))
			AND
				(iouP.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then iouPS.wAmountHKD else iouPS.wAmount end ,4)) AS wPenaltySettleAmt
            FROM 
            	eIOUPenalty iouP
			INNER JOIN 
            	eioupenaltysettle iouPS ON iouPS.wSettleRID=iouP.Rowid 
	    	WHERE 
            	iouP.wAgentCodeIn = @pAgentCodeIn
            AND
            	iouPS.wType='ADJ' 
			AND 
				iouPS.wMType = 'IOU'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            AND 
            	iouP.wCurDateTime <= @pDateTime
			AND
				(iouP.wCurrCode = @pCurrCode or @pCurrCode = '')  
            GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
        ), cteRelatedRefNo AS (
        	SELECT wRefNo FROM cteBackDayOutstanding
            UNION
            SELECT wRefNo FROM cteBackDayPenalty
        )
    
   
		SELECT
			iou.wCurDateTime, iou.wRefNo, 
            ( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then iou.wAmountHKD else iou.wAmount end - ISNULL(bdIOU.wAmount,0)) AS wAmount,
            c.wCName AS wCompCName, 
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt
		FROM
        	eIOUTran iou
        LEFT JOIN 
			cteBackDayPenalty iouP ON iou.wRefNo = iouP.wRefNo
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR ON iouP.wIOURid = iouPR.wIOURid
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU ON iou.wRefNo = bdIOU.wRefNo
        LEFT JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo
        WHERE
        	iou.wTranType IN ('SO','IO','CIO','PO')
        AND
        	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
		AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
		AND
			(c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
        ORDER BY
        	iou.wCurDatetime DESC
    END
END




GO
