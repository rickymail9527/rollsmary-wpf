SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSummary_PaymentSolutionDtl] (
	@pAgentCodeIn VARCHAR(14) 	
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCreditControlContact AS (
		SELECT RowID, wDate, wIOUOverdue, wPenalty, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wResponse, wSolution,
		wUpdBy, wUpdDt, wAgentCodeIn FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wDate, wIOUOverdue, wPenalty, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wResponse, wSolution,
		wUpdBy, wUpdDt, wAgentCodeIn FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	), cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	)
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
		,SUBSTRING((SELECT ',' + lu.wTitle FROM cteAllCreditControlContactDtl cccd
		INNER JOIN mLookUp lu
		ON cccd.wLabel = lu.wCode AND lu.wType = 'CCCONTACTLABEL'
		WHERE wContactRID = ccc.RowID FOR XML PATH('')),2,1000) AS wLabel
	FROM cteAllCreditControlContact ccc
	INNER JOIN dbo.mAgent ag
		ON ccc.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mUsr usr
		ON ccc.wUpdBy = usr.RowID
	WHERE ccc.wAgentCodeIn = @pAgentCodeIn
	ORDER BY wDate desc
END
GO
