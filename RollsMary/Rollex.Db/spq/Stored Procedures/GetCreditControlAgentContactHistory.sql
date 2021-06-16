CREATE PROCEDURE [spq].[GetCreditControlAgentContactHistory]
(
	@pAgentCodeIn			VARCHAR(14), -- necessary
	@pIncludeSubsidiary		CHAR(1) = 'N',
    @pIsEnded				VARCHAR(1) = '', -- ALL, Y = no follow date, N = has follow date
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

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

    ;WITH cteContacts AS (
	    SELECT 
			ccc.RowID
			,ccc.wSeq
			,ccc.wCompNo
			,ccc.wCageCodeIn
			,ccc.wCurDateTime
			,ccc.wDate
			,ccc.wShift
			,ccc.wPeriodCodeIn
			,ccc.wAgentCodeIn
			,ccc.wContactPersonRID
			,ccc.wType
			,ccc.wCallNo
			,ccc.wLocation
			,ccc.wContactDate
			,ccc.wIOURefNo
			,ccc.wResponse
			,ccc.wSolution
			,ccc.wRemark
			,ccc.wFollowDateTime
			,ccc.wAppointmentDate
			,ccc.wSolutionExpDate
			,ccc.wIOUOutstanding
			,ccc.wIOUOutstandingF
			,ccc.wIOUOutstandingY
			,wIOUOutstadningTTL = ccc.wIOUOutstanding + ccc.wIOUOutstandingF + ccc.wIOUOutstandingY
			,ccc.wIOUOverdue
			,ccc.wPenalty
			,ccc.wUpdBy
			,ccc.wUpdDt			
			,ccc.wAppointmentStatus
			,ccc.wSolutionExtDay
        	,wContactCName = a.wCName
	        ,wUpdByCName = s.wCName
			,ag.wAgentCode_Display
			,SUBSTRING((SELECT ',' + cccd.wLabel 
			FROM eCreditControlContactDtl cccd 
			WHERE cccd.wContactRID = ccc.RowID
			ORDER BY cccd.wSeqNo
			FOR XML PATH('')),2,1000) AS wLabel
    	FROM 
    		eCreditControlContact ccc 	
		LEFT JOIN
    		mAgent ag ON ccc.wAgentCodeIn = ag.wAgentCodeIn			
	    LEFT JOIN
    		mAgent a ON ccc.wContactPersonRID = a.RowID
	    LEFT JOIN
    		mUsr s ON ccc.wUpdBy = s.RowID
		INNER JOIN
    		@sAgentCodeIn fil ON ccc.wAgentCodeIn = fil.wAgentCodeIn
	    WHERE
    		(@pIsEnded = '' OR (@pIsEnded = 'Y' AND ccc.wFollowDateTime IS NOT NULL) OR (@pIsEnded = 'N' AND ccc.wFollowDateTime IS NULL))
		AND 
			ccc.wStatus = 'A'
	), cteCnt AS (
		SELECT wCnt = COUNT(*) FROM cteContacts
	)
    
    SELECT
    	*
    FROM
    	cteContacts c, cteCnt cnt
    ORDER BY
    	c.wSeq DESC
    OFFSET 
    	@pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT 
    	@pPageSize ROWS ONLY
    
END