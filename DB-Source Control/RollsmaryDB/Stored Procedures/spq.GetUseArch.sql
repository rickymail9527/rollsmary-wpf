SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUseArch]
    -- Add the parameters for the stored procedure here
    @pTable VARCHAR(50),
    @pDateTime VARCHAR(20),
    @pUseArch VARCHAR(1) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    SET @pUseArch = 'Y';
    DECLARE @sDateTime DATETIME2;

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
END;


GO
