SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSpecialIOUByCageByAgent]
(
	/*    
		營運_1, 03_oversea_1
		exec apiGet.UO_GetSpecialIOUByCageByAgent '1000010180', '0','2014-07-08', 'F','',''
		exec apiGet.UO_GetSpecialIOUByCageByAgent '1000010180', '0','2011-12-09', 'Y','',''
	*/
	@pAgentCodeIn varchar(14),
	@pCompNo AS 		INT, -- 0 for ALL
	@pDateTime AS 		DATETIME2 = '0001-01-01 00:00:00',
	@pType AS			varchar(10),
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	 SET NOCOUNT ON;
	 /*
	 --dtml
	 declare @sRtnLst as TABLE
	 (
		 RowID			bigint not null,
		 wBorrower		nvarchar(30),
		 wAgentCodeIn	varchar(14),
		 wSite			varchar(15),
		 wSiteName		nvarchar(30),
		 wBetLocation	nvarchar(50),
		 wRefNo			varchar(50),
		 wCurDateTime	datetime2(7),
		 wCreditDay		int not null,
		 wAmount		numeric(18,4),
		 wTotSetAmt		numeric(18,4),
		 wGetDate		datetime2(7)
	 )
	 select * from @sRtnLst 
	 return
	 */
     SET @pDateTime = ISNULL(@pDateTime,'0001-01-01 00:00:00')
     DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

     IF @pDateTime = '0001-01-01 00:00:00' BEGIN
	     SELECT
    	 	iou.RowID, ISNULL(c.wCustCName, '') AS wBorrower, iou.wAgentCodeIn, wSite, lk.wTitle as wSiteName, wBetLocation, wRefNo, wCurDateTime, wCreditDay, 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then wAmountHKD else wAmount end as wAmount, 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then wTotSetAmtHKD else wTotSetAmt end as wTotSetAmt
	     FROM
    	 	eSpecialIOUTran iou  with (nolock)
         LEFT JOIN
         	mCustomer c  with (nolock) ON iou.wCustomerRid = c.RowID
		 LEFT JOIN
			mlookup lk  with (nolock) ON lk.wType ='IOUSITE' And lk.wCode=wSite
	     WHERE
    	 	iou.wAgentCodeIn = @pAgentCodeIn
         AND
         	iou.wCheckOutDateTime IS NOT NULL
	     AND
    	 	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
         AND
         	iou.wStatus = 'O'
         AND
         	RIGHT(iou.wTranType, 1) = 'O'
		 AND
			iou.wType = @pType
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
            	eSpecialIOUTran iou  with (nolock)
            WHERE 
            	(@pCompNo = 0 OR wCompNo = @pCompNo)
            AND 
            	wAgentCodeIn = @pAgentCodeIn 
            AND
            	wCurDateTime <= @pDateTime
			AND
    	     	RIGHT(wTranType, 1) = 'O'
			AND
				iou.wType = @pType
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
				iou.wRefNo, SUM(case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then wAmountHKD else wAmount end) AS wTotSetAmt
		    FROM
    			eSpecialIOUTran iou  with (nolock)
        	INNER JOIN
	        	cteBackDayOutstanding bdo ON bdo.wRefNo = iou.wRefNo
		    WHERE
    		 	wAgentCodeIn = @pAgentCodeIn
            AND
            	RIGHT(wTranType, 1) = 'R'
			AND
				iou.wType = @pType
		    AND
    		 	(@pCompNo = 0 OR wCompNo = @pCompNo)
        	AND
	         	iou.wCurDateTime <= @pDateTime
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wRefNo
        )

     
		SELECT
			iou.RowID, isnull(mc.wCustCName,'') as wBorrower, iou.wAgentCodeIn, iou.wSite, lk.wTitle as wSiteName, iou.wBetLocation, iou.wRefNo, iou.wCurDateTime, wCreditDay, 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then wAmountHKD else wAmount end as wAmount, 
			bdout.wTotSetAmt,@pDateTime as wGetDate
		FROM
			eSpecialIOUTran iou  with (nolock)
       	INNER JOIN
        	cteBackDayOutstanding bdo ON bdo.wRefNo = iou.wRefNo
		LEFT JOIN 
			mCustomer mc  with (nolock) on iou.wCustomerRid=mc.RowID
		LEFT JOIN
			mlookup lk  with (nolock) ON lk.wType ='IOUSITE' And lk.wCode=wSite
		LEFT JOIN
			cteBackDayTotSetAmt bdout ON bdout.wRefNo = iou.wRefNo
		WHERE
			iou.wAgentCodeIn = @pAgentCodeIn
        AND
        	iou.wCheckOutDateTime IS NOT NULL
		AND
			(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
			wAmount != ISNULL(bdout.wTotSetAmt, 0)
		AND
			RIGHT(wTranType, 1) = 'O'
		AND
			iou.wType = @pType
		AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
		ORDER BY
			iou.wCurDateTime DESC

	END
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetSpecialIOUByCageByAgent] TO [ITUserSU]
GO
