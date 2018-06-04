SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentContactMethod]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	-- PRINT dbo.fnGetAllFieldNameInTable('mAgentContactMethod', 'acd', 'N', 'N', 'N', '')
	SELECT
		acd.RowID, acd.wAgentCodeIn, acd.wPriority, acd.wType, acd.wValue, acd.wRemark, acd.wStatus, acd.wCrtDt, acd.wCrtBy, acd.wUpdDt, acd.wUpdBy
	FROM
		dbo.mAgentContactMethod acd
	WHERE
		 acd.RowID = @pRowID
END
GO
