CREATE PROCEDURE [spq].[GetAgentJunket_ByRowID]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
	   RowID
      ,wCompNo
      ,wAgentCodeIn
      ,wJunketID
      ,wJoinDate
      ,wCredit
      ,wCapital
      ,wMthInterest
      ,wTerminateDate
      ,wStatus
      ,wUpdBy
      ,wUpdDt
	FROM [dbo].[eAgentJunket]
	WHERE RowID = @pRowID
END
