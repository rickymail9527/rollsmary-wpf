SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GenPokerCommRate] 
(
	@pAgentCodeIn AS		VARCHAR(14),
	@pYearMth 	  AS 	varchar(6),
	@pIncludeDownLv varchar(1) = 'Y'
	/* EXEC spq.GenPokerCommRate '3500030004','201901' */
	/* EXEC spq.GenPokerCommRate '1000010180','201901' */
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sSystemCName NVARCHAR(50) = (SELECT u.wCName FROM RollsMary.dbo.mUsr u WHERE u.RowID='1000000000')
	
    ;WITH cteFilterAgent
	AS (
		SELECT wAgentCodeIn
		FROM Rollsmary.dbo.mAgentLevel
		WHERE (wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND wExpireYearMth = ''
			AND wAgentLevel = 3
			AND ((@pIncludeDownLv = 'Y')
			OR (@pIncludeDownLv = 'N' AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')))
		GROUP BY wAgentCodeIn
		)
	SELECT 
	       0 AS  RowID,	
	       ma.wAgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS CName,
		   0 AS CommRate,	
		   @pYearMth AS YearMth,
		   'A' AS RecStatus,
		   0 AS UpdBy,
		    @sSystemCName  AS UpdByCName,
		   dbo.fnUTC8Now()  AS UpdDT,
	        0 AS CrtBy,	
		  dbo.fnUTC8Now()  AS CrtTimestamp,
		   'I' AS RecordState

	FROM RollsMary.dbo.mAgent ma
	INNER JOIN cteFilterAgent cgll WITH(NOLOCK) ON ma.wAgentCodeIn = cgll.wAgentCodeIn
	--INNER JOIN RollsMary.dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteAgentCommRate cacr WITH(NOLOCK) ON cgll.wAgentCodeIn = cacr.AgentCodeIn AND cacr.RecStatus = 'A'
	--LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=cacr.UpdBy
	WHERE ma.wStatus='A'OR ma.wStatus='I'
	ORDER BY ma.wAgentCode_Display desc
	;
END;
GO
