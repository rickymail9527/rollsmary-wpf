SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditTeam_ByRowID]
	-- EXEC spq.GetCreditTeam_ByRowID 10000000010008
	@pRowID		BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	/*
		Create @result Table(
			RowID BIGINT, 
			CrtTimestamp DATETIME2(7), 
			RecStatus CHAR(1), 
			TeamName NVARCHAR(100), 
			UpdBy BIGINT, 
			UpdDT DATETIME2(7), 
			GroupID VARCHAR(20)
		)
	--*/

	DECLARE @sRowID		BIGINT = @pRowID
	
	SELECT
		ct.RowID,
        ct.CrtTimestamp,
        ct.RecStatus,
        ct.TeamName,
        ct.UpdBy,
        ct.UpdDT,
        ct.GroupID
	FROM dbo.CreditTeam ct 
	WHERE ct.RowID = @sRowID

END



				
GO
