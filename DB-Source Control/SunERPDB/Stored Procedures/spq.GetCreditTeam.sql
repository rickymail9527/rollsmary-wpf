SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditTeam]
	-- EXEC spq.GetCreditTeam
AS
BEGIN
	
	SET NOCOUNT ON;
	/*
		Create @result Table(
			RowID BIGINT,
			TeamName nvarchar(100)
		)
	*/
	
	SELECT RowID, TeamName FROM dbo.CreditTeam WHERE RecStatus = 'A' 

END



				
GO
