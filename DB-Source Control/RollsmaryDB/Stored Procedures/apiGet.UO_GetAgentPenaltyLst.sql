SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentPenaltyLst]
(
	/*	
		exec apiGet.UO_GetAgentPenaltyLst '1000041550', '2014-05-01','',''
		exec apiGet.UO_GetAgentPenaltyLst '1000013474', '2015-10-01','',''
		exec apiGet.UO_GetAgentPenaltyLst '1000013474', '2016-10-01','',''
		exec apiGet.UO_GetAgentPenaltyLst '1000013474', null,'',''
	*/
	@pAgentCodeIn varchar(14),
    @pDateTime			AS	DATETIME2(6),
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	SET NOCOUNT ON;

	
	
	declare @sRtnLst as TABLE
	( 
	  wAgentCodeIn	varchar(14),	
	  wType_TT		varchar(50), 
	  wType			varchar(5),
	  wCurDateTime	datetime2(7),
	  wBorrowerCName nvarchar(30),
	  wRefNo		varchar(50),
	  wCompNo_TT	varchar(50),
	  wCompNo		int,
	  wCompCName	nvarchar(30),
	  wCurrCode_TT	varchar(50),
	  wCurrCode		varchar(3),
	  wAmount		numeric(18,4),	 -- 未歸還本金
	  wPenaltyAmt	numeric(18,4)	 -- 罰息
	 );

	--dbml
	
	--select * from  @sRtnLst
	--return
	
	


	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)

	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
    IF  @pDateTime IS NULL OR @pDateTime = '0001-01-01 00:00:00' BEGIN
		;WITH ctePenalty AS (
			SELECT				
				wMType,
				wIOURid, 
				wCurrCode,
				SUM(wCurPenalty - wTotSettleAmt) AS wPenaltyAmt
			FROM 
				eIOUPenalty iouP  with (nolock) 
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
				iouP.wMType in ('IOU', 'Y', 'F')
			AND
				(iouP.wCurrCode = @pCurrCode or @pCurrCode = '')
			GROUP BY
				wMType, iouP.wIOURid, iouP.wCurrCode 
		)
		
		INSERT INTO @sRtnLst (wAgentCodeIn,wType_TT, wType,  wCurDateTime, wBorrowerCName, 
								wRefNo, wCompNo_TT,wCompNo, wCompCName,wCurrCode_TT, wCurrCode,
								wAmount, wPenaltyAmt)
		SELECT
			iou.wAgentCodeIn,
			'TT_MARKER_TYPE',
			iouP.wMType,
			iou.wCurDateTime, 
			cust.wCustCName as wBorrowerCName,
			iou.wRefNo, 
			'TT_COMPANY',
			c.wCompNo,
			c.wCName AS wCompCName,
			'TT_CURRENCY',
			iou.wCurrCode,			
			(iou.wAmount - iou.wTotSetAmt) as wAmount,
             iouP.wPenaltyAmt
		FROM 
			ctePenalty iouP  with (nolock) 
		INNER JOIN
			eIOUTran iou  with (nolock) ON iouP.wIOURid = iou.rowid
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid
		WHERE
			iouP.wMType ='IOU'
        UNION ALL
		SELECT
			iou.wAgentCodeIn,
			'TT_MARKER_TYPE',
			iouP.wMType,
			iou.wCurDateTime, 
			cust.wCustCName as wBorrowerCName,
			iou.wRefNo, 
			'TT_COMPANY',
			c.wCompNo,
			c.wCName AS wCompCName,
			'TT_CURRENCY',
			iou.wCurrCode,			
			(iou.wAmount - iou.wTotSetAmt) as wAmount,
             iouP.wPenaltyAmt
		FROM 
			ctePenalty iouP  with (nolock) 
		INNER JOIN
			eSpecialIOUTran iou  with (nolock) ON iouP.wIOURid = iou.rowid
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid
		WHERE			
			iouP.wMType in ('Y', 'F')

		-- Return

		Select wAgentCodeIn, wType_TT,wType, wCurDateTime, wBorrowerCName, 
			   wRefNo, wCompNo_TT,wCompNo, wCompCName,wCurrCode_TT, wCurrCode,
			   wAmount, wPenaltyAmt
		FROM 
			@sRtnLst
		ORDER BY
			wType, wCurDatetime DESC
    END
    -- BACK DAY  -----------------------------------------------------------------------------------------------
    ELSE BEGIN	

		;WITH cteBackDayOutstanding AS (
        	SELECT             	
				iou.wRefNo
            FROM 
            	eIOUTran iou  with (nolock) 
            WHERE 
    			iou.wAgentCodeIn = @pAgentCodeIn
            AND
    	     	iou.wTranType IN ('SO','IO','CIO')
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
			UNION ALL
			SELECT 				
            	iou.wRefNo
            FROM 
            	eSpecialIOUTran iou  with (nolock) 
            WHERE 
    			iou.wAgentCodeIn = @pAgentCodeIn
            AND
    	     	iou.wTranType IN ('SO','IO','CIO')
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
				'IOU' as wMType,
				iou.wRefNo, 
				iou.wCurrCode,
				SUM(wAmount) AS wAmount
		    FROM
    			eIOUTran iou  with (nolock) 
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            AND
            	iou.wAgentCodeIn = @pAgentCodeIn
            AND
	         	wCurDateTime <= @pDateTime
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wRefNo, iou.wCurrCode 
			UNION ALL
			SELECT
				iou.wType as wMType,
				iou.wRefNo, 
				iou.wCurrCode,
				SUM(wAmount) AS wAmount
		    FROM
    			eSpecialIOUTran iou  with (nolock) 
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            AND
            	iou.wAgentCodeIn = @pAgentCodeIn
            AND
	         	wCurDateTime <= @pDateTime
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
			AND 
				iou.wType in ('Y', 'F')
            GROUP BY
            	iou.wType, iou.wRefNo, iou.wCurrCode 

       ), cteBackDayPenalty AS (
			SELECT 
            	iouP.wMType,
				iouP.wIOURid, iouP.wRefNo, 
				ioup.wCurrCode,
				SUM(ROUND(iouPD.wCurPenalty, 4)) AS wPenaltyAmt 
            FROM 
            	eIOUPenalty iouP  with (nolock) 
            INNER JOIN
            	eIOUPenaltyDtl iouPD  with (nolock) ON iouPD.wStatus='A' AND iouP.RowID = iouPD.wPenaltyRID
            WHERE
    	    	iouP.wAgentCodeIn = @pAgentCodeIn
	        AND
            	iouP.wActionType = ''
			AND 
				iouP.wMType in ('IOU', 'Y', 'F')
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
            	iouP.wMType, iouP.wIOURid, iouP.wRefNo, iouP.wCurrCode 
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	iouP.wMType,
				iouP.wIOURid, iouP.wRefNo, 
				iouP.wCurrCode,
				SUM(ROUND(iouPS.wAmount, 4)) AS wPenaltySettleAmt
            FROM 
            	eIOUPenalty iouP  with (nolock) 
			INNER JOIN 
            	--eioupenaltysettle iouPS  with (nolock) ON iouPS.wSettleRID=iouP.Rowid 
				eIOUPenaltysettle iouPS  with (nolock) ON iouPS.wPenaltyRid=iouP.Rowid 
	    	WHERE 
            	iouP.wAgentCodeIn = @pAgentCodeIn
            AND
            	iouPS.wType='ADJ' 
			AND 
				iouPS.wMType in ('IOU', 'Y', 'F')
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            AND 
            	iouP.wCurDateTime <= @pDateTime
			AND
            	(iouP.wStatus = 'O' OR (iouP.wStatus = 'C' AND ISNULL(iouP.wLastSettleDate,GETDATE()) >= @pDateTime))
			AND
				(iouP.wCurrCode = @pCurrCode or @pCurrCode = '')  
            GROUP BY 
            	iouP.wMType, iouP.wIOURid, iouP.wRefNo, iouP.wCurrCode 
        ), cteRelatedRefNo AS (
        	SELECT wRefNo FROM cteBackDayOutstanding group by wRefNo				
            UNION
            SELECT wRefNo FROM cteBackDayPenalty group by wRefNo
        ) 
		   
		INSERT INTO @sRtnLst (wAgentCodeIn,wType_TT, wType,  wCurDateTime, wBorrowerCName, 
								wRefNo,wCompNo_TT, wCompNo, wCompCName,wCurrCode_TT, wCurrCode,
								wAmount, wPenaltyAmt)
		SELECT
			iou.wAgentCodeIn, 
			'TT_MARKER_TYPE',
			'IOU' as wMtype,			 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,	
			iou.wRefNo,	
			'TT_COMPANY',
			c.wCompNo,
			c.wCName AS wCompCName, 
			'TT_CURRENCY',
			iou.wCurrCode,
			(iou.wAmount - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息											
		FROM
        	eIOUTran iou  with (nolock) 
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo and (iouP.wMType='IOU')
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid and (iouPR.wMType='IOU')
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo and (bdIOU.wMType='IOU')
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        AND
        	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
		AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
		AND
			(c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')      
	    UNION ALL
		SELECT
			iou.wAgentCodeIn, 
			'TT_MARKER_TYPE',
			iou.wType as wMType,			 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,	
			iou.wRefNo,	
			'TT_COMPANY',
			c.wCompNo,
			c.wCName AS wCompCName, 
			'TT_CURRENCY',
			iou.wCurrCode,
			(iou.wAmount - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息								
		FROM
        	eSpecialIOUTran iou  with (nolock) 
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo and (iouP.wMType in ('Y', 'F')) 
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid and (iouPR.wMType in ('Y', 'F'))
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo and (bdIOU.wMType in ('Y', 'F')) 
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        AND
        	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            (iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
		AND
			(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
		AND
			(c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')		

		--Return
		Select wAgentCodeIn,wType_TT, wType, wCurDateTime, wBorrowerCName, 
			   wRefNo,wCompNo_TT, wCompNo, wCompCName,wCurrCode_TT, wCurrCode,
			   wAmount, wPenaltyAmt
		FROM 
			@sRtnLst
		ORDER BY
			wType, wCurDatetime DESC
		--ORDER BY
        --	iou.wCurDatetime DESC
    END
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentPenaltyLst] TO [ITUserSU]
GO
