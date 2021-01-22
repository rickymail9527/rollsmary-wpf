CREATE PROCEDURE [spq].[GetCreditControlPenaltyProblem_ByRowID]
(
@pRowID			BIGINT


)
AS
BEGIN
	SET NOCOUNT ON;
	
	
	SELECT 
		
		cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		
	FROM 
		dbo.eCreditControlPenaltyProblem cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.RowID = @pRowID
	
    
END