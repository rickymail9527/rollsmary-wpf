SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE PROCEDURE [spq].[GetPokerCommRateByAgentCodeIn] 
(
	@pAgentCodeIn AS		VARCHAR(14),
	@pYearMth 	  AS 	VARCHAR(6)

	/* EXEC spq.GenPokerCommRate '3500030004','201901' */
	/* EXEC spq.GenPokerCommRate '1000010180','201901' */
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	;WITH cteFilterAgent
	AS (
		SELECT wAgentCodeIn
		FROM Rollsmary.dbo.mAgentLevel
		WHERE (wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND wExpireYearMth = ''
			AND wAgentLevel = 3
		GROUP BY wAgentCodeIn
		)

	SELECT 
	       pr.RowID,	
	       pr.AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS CName,
		   pr.CommRate,	
		   pr.YearMth,
		   pr.RecStatus,
		   pr.UpdBy,
		   mu.wCName AS UpdByCName,
		   pr.UpdDT,
	       pr.CrtBy,	
		   pr.CrtTimestamp,
		   pr.DefalultDownLvlCommRate,
		  'N' AS RecordState

	FROM dbo.PokerCommSet pr
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
	INNER JOIN cteFilterAgent cfa ON cfa.wAgentCodeIn = pr.AgentCodeIn 
	LEFT JOIN RollsMary.dbo.mUsr mu on mu.RowID = pr.UpdBy
	WHERE pr.RecStatus='A' 
	AND (pr.YearMth = @pYearMth OR @pYearMth='')
	ORDER BY ma.wAgentCode_Display 
	;
END;
GO
