SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create  PROCEDURE [spq].[GetAgentCategory_COMPACC] 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sLastYearMth varchar(6) 

	SELECT TOP 1 @sLastYearMth = wYearMth FROM Rollsmary.dbo.mAgentCategory WHERE wType = 'COMP_ACC' ORDER BY wYearMth desc

	SELECT mac.RowID,
           mac.wType,
           mac.wValue,
           mac.wYearMth
	FROM Rollsmary.dbo.mAgentCategory mac WHERE mac.wYearMth = @sLastYearMth AND mac.wType = 'COMP_ACC'
END

GO
