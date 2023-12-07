SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckAgentAccAppFormVisibility]
	@pAgentCodeIn	VARCHAR(14) = ''
AS
BEGIN
     SET NOCOUNT ON;

	DECLARE
		@sAccAppFormVisibility VARCHAR(1) = 'N'

	SELECT @sAccAppFormVisibility = CASE WHEN ISNULL(mae.wAccAppFormData, '') = '' THEN 'N' ELSE 'Y' END 
	FROM dbo.mAgentExt mae
	WHERE mae.wAgentCodeIn = @pAgentCodeIn
	AND ISNULL(mae.wAccAppFormData, '') <> ''


	SELECT @sAccAppFormVisibility = CASE WHEN COUNT(aaft.RowID) > 0 THEN 'Y' ELSE 'N' END 
	FROM sunerp.dbo.AgentAccFormTran aaft
	INNER JOIN RollsMary_Doc.dbo.eDocument ed
		ON ed.wRefRID = aaft.AgentCodeIn
		AND ed.wRefTable = 'mAgent'
		AND ed.wType = 'DOC'
		AND ed.wDesc = N'太陽城貴賓會申請表'
		AND ed.wStatus = 'A'
	WHERE aaft.AgentCodeIn = @pAgentCodeIn
	AND aaft.AgentType = 'AGENT'
	AND aaft.RecStatus = 'C'

	SELECT @sAccAppFormVisibility AS wAccAppFormVisibility

END
GO
