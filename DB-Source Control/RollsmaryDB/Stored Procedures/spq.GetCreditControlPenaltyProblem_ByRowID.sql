SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlPenaltyProblem_ByRowID]
(
@pRowID			BIGINT


)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteAllCreditControlPenaltyProblem AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wInputDate, 
		wPenaltyProblem, wRemark, wUpdBy, wUpdDt 
		FROM dbo.eCreditControlPenaltyProblem AS eccn WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wInputDate, 
		wPenaltyProblem, wRemark, wUpdBy, wUpdDt 
		FROM arch.vwCreditControlPenaltyProblem AS vccn WITH (nolock)
	)
	SELECT 
		
		cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		
	FROM 
		cteAllCreditControlPenaltyProblem cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.RowID = @pRowID
	
    
END

GO
