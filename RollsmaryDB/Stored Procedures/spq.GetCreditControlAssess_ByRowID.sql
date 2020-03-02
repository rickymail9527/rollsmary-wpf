SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAssess_ByRowID]
(
	@pRowID			BIGINT

)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteAllCreditControlAccess AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, wUpdDt, wStatus, wAssessors, wLocation FROM dbo.eCreditControlAssess AS ecca WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, wUpdDt, wStatus, wAssessors, wLocation FROM arch.vwCreditControlAssess AS vcca WITH (nolock)
	)
	SELECT cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		,Ext.wStopM
	FROM 
		cteAllCreditControlAccess cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN 
		dbo.mAgentExt ext 
		ON cca.wAgentCodeIn = ext.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.RowID = @pRowID


    
END


GO
