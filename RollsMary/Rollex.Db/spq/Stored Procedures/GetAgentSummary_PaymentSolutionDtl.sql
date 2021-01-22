
CREATE PROCEDURE [spq].[GetAgentSummary_PaymentSolutionDtl] (
	@pAgentCodeIn VARCHAR(14) 	
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ag.wAgentCode_Display
		,ag.wCName
		,ccc.wDate
		,ccc.wIOUOverdue
		,ccc.wPenalty
		,ccc.wIOUOutstanding
		,ccc.wIOUOutstandingF
		,ccc.wIOUOutstandingY
		,wIOUOutstadningTTL = ccc.wIOUOutstanding + ccc.wIOUOutstandingF + ccc.wIOUOutstandingY
		,ccc.wResponse
		,ccc.wSolution
		,ccc.wUpdDt
		,ccc.wUpdBy
		,wUpdByCName = usr.wCName
		,SUBSTRING((SELECT ',' + lu.wTitle FROM eCreditControlContactDtl cccd
		INNER JOIN mLookUp lu
		ON cccd.wLabel = lu.wCode AND lu.wType = 'CCCONTACTLABEL'
		WHERE wContactRID = ccc.RowID FOR XML PATH('')),2,1000) AS wLabel
	FROM dbo.eCreditControlContact ccc
	INNER JOIN dbo.mAgent ag
		ON ccc.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mUsr usr
		ON ccc.wUpdBy = usr.RowID
	WHERE ccc.wAgentCodeIn = @pAgentCodeIn
	ORDER BY wDate desc
END