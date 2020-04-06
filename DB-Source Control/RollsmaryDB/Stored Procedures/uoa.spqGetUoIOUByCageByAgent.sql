SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoIOUByCageByAgent]
(    --account_A3
     -- exec [uoa].spqGetUoIOUByCageByAgent '7000013892', '10','2011-12-09'
	@pAgentCodeIn varchar(14),
	@pCompNo AS 		INT, -- 0 for ALL
	@pDateTime AS 		DATETIME2 = '0001-01-01 00:00:00',
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	 SET NOCOUNT ON;
     SET @pDateTime = ISNULL(@pDateTime,'0001-01-01 00:00:00')
     DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
     IF @pDateTime = '0001-01-01 00:00:00' BEGIN
	     SELECT
    	 	iou.RowID, ISNULL(c.wCustCName, '') AS wBorrower, iou.wAgentCodeIn, wRefNo, wCurDateTime, wCreditDay, 
			case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end AS wAmount, 
			case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wTotSetAmtHKD else wTotSetAmt end AS wTotSetAmt
	     FROM
    	 	eIOUTran iou WITH (NOLOCK)
         LEFT JOIN
         	mCustomer c ON iou.wCustomerRid = c.RowID
	     WHERE
    	 	iou.wAgentCodeIn = @pAgentCodeIn
	     AND
    	 	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
         AND
         	iou.wStatus = 'O'
         AND
         	iou.wTranType IN ('SO','IO','CIO','PO')
		 AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
         ORDER BY
         	iou.wCurDateTime DESC
	 END
     ELSE BEGIN
     	;WITH cteBackDayOutstanding AS
        (
        	SELECT 
            	wRefNo 
            FROM 
            	eIOUTran iou WITH (NOLOCK) 
            WHERE 
            	(@pCompNo = 0 OR wCompNo = @pCompNo)
            AND 
            	wAgentCodeIn = @pAgentCodeIn 
			AND
    	     	wTranType IN ('SO','IO','CIO','PO')
            AND
            	wCurDateTime <= @pDateTime
            AND
            	(
            		wStatus = 'O'
                OR 
                	(wStatus='C' AND iou.wLastSettleDate >= @pDateTime)
                )
            GROUP BY 
            	wRefNo
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wRefNo, SUM(case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end) AS wTotSetAmt
		    FROM
    			eIOUTran iou WITH (NOLOCK)
        	INNER JOIN
	        	cteBackDayOutstanding bdo ON bdo.wRefNo = iou.wRefNo
		    WHERE
    		 	wAgentCodeIn = @pAgentCodeIn
            AND
            	wTranType IN ('SR','IR','CIR','PR')
		    AND
    		 	(@pCompNo = 0 OR wCompNo = @pCompNo)
        	AND
	         	wCurDateTime <= @pDateTime
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wRefNo
        )
        
		SELECT
			iou.RowID, isnull(mc.wCustCName,'') as wBorrower, iou.wAgentCodeIn, iou.wRefNo, 
            wCurDateTime = ISNULL(wCheckOutDateTime, wCurDateTime), 
            wCreditDay, 
			case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end as wAmount, 
			bdout.wTotSetAmt,@pDateTime as wGetDate
		FROM
			eIOUTran iou WITH (NOLOCK)
       	INNER JOIN
        	cteBackDayOutstanding bdo ON bdo.wRefNo = iou.wRefNo
		LEFT JOIN 
			mCustomer mc WITH (NOLOCK) on iou.wCustomerRid=mc.RowID
		LEFT JOIN
			cteBackDayTotSetAmt bdout ON bdout.wRefNo = iou.wRefNo
		WHERE
			iou.wAgentCodeIn = @pAgentCodeIn
		AND
			(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
			wAmount != ISNULL(bdout.wTotSetAmt, 0)
		AND
			wTranType IN ('SO','IO','CIO','PO')
		AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
		ORDER BY
			wCurDatetime DESC

	END
END





GO
