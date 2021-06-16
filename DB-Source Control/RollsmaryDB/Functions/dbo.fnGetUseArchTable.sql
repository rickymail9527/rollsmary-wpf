SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetUseArchTable] (
	--Y = Load Arch View
	--N = SKIP Arch View
	@pTable VARCHAR(50),
	@pDateTime VARCHAR(20),
	@pUseArch VARCHAR(1)
)
RETURNS varchar(1)
AS
BEGIN

	SET	@pUseArch = 'Y';
	DECLARE @sDateTime DATETIME2 

	    --Check Input value
    IF (ISDATE(@pDateTime) = 1)
    BEGIN
        SET @sDateTime = @pDateTime;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM RollsMary.dbo.eArchTable
        WHERE wDatabase = 'RollsMary'
              AND wSchema = 'dbo'
              AND wTable = @pTable
              AND wArchDate < @sDateTime
    )
	BEGIN
        SET @pUseArch = 'N';
    END;
	
	RETURN @pUseArch;
END
GO
