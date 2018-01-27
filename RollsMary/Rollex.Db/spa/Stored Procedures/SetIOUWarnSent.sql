-- Stored Procedure

CREATE PROCEDURE [spa].[SetIOUWarnSent]
(
	@pRowID				AS			bigint

)
AS
BEGIN
	SET NOCOUNT ON	
	
	UPDATE dbo.eIOUWarn
	SET
		dbo.eIOUWarn.wStatus = 'C'
	WHERE dbo.eIOUWarn.RowID = @pRowID
	
	SELECT @pRowID;
END