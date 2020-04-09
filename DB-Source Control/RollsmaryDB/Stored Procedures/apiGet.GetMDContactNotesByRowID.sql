SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetMDContactNotesByRowID] (
/*

	exec [apiGet].[GetMDContactNotesByRowID] 10000000010000

*/
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllMDContactNotes AS (
		SELECT RowID, wRollTranNo, wAgentType, wContactRemark, wOnSiteContactBy, wFollowBy, wUpdBy, wUpdDt, wOnSiteRemark 
		FROM dbo.eMDContactNotes
		UNION
		SELECT RowID, wRollTranNo, wAgentType, wContactRemark, wOnSiteContactBy, wFollowBy, wUpdBy, wUpdDt, wOnSiteRemark  
		FROM arch.vwMDContactNotes
	)
	SELECT md.RowID ,md.wRollTranNo,md.wAgentType,md.wContactRemark,md.wOnSiteContactBy,mu.wCName AS wOnSiteContactByCName,md.wFollowBy,mu2.wCName AS wFollowByCName,md.wUpdBy,mu3.wCName AS wUpdByCName,md.wUpdDt,md.wOnSiteRemark
	FROM cteAllMDContactNotes AS md	
	LEFT OUTER JOIN dbo.mUsr mu 
		ON mu.RowID = md.wOnSiteContactBy
	LEFT OUTER JOIN dbo.mUsr mu2
		ON mu2.RowID = md.wFollowBy
	LEFT OUTER JOIN dbo.mUsr mu3 
		ON mu3.RowID = md.wUpdBy
	WHERE md.RowID = @pRowID
	


	
END










GO
