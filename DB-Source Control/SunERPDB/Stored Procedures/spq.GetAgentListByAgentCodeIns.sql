SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentListByAgentCodeIns]
(
    @pAgentCodeIns AS VARCHAR(4000)
)
AS
BEGIN
    SET NOCOUNT ON
    /****** Script for SelectTopNRows command from SSMS  ******/
	DECLARE @sAgentCodeIns VARCHAR(20)
	SET @sAgentCodeIns = ISNULL(@pAgentCodeIns, '')
	DECLARE @selecteAgentCodeIns TABLE(
		AgentCodeIn VARCHAR(14)
	)
	IF @sAgentCodeIns <> ''
	BEGIN
	INSERT INTO
		@selecteAgentCodeIns
	SELECT item FROM dbo.fnSplit(@pAgentCodeIns,'|') WHERE item <> ''
	END
    
     SELECT 
		   ma.wAgentCodeIn AS AgentCodeIn,
		   ma.wWrittenLang AS WrittenLang,
		   ma.wAgentLevel AS AgentLevel,
		   ma.wLineGrp AS LineGrp,
           ma.wCName AS AgentCName,
           ma.wEName AS AgentEName,
           ma.wAgentCode AS AgentCode
    FROM 
		RollsMary.dbo.mAgent    AS ma
	INNER JOIN
		@selecteAgentCodeIns sacins
	ON 
		ma.wAgentCodeIn = sacins.AgentCodeIn
END;
GO
