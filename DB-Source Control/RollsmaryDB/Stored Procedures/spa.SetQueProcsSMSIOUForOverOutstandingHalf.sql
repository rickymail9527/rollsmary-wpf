SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsSMSIOUForOverOutstandingHalf]
(
    @pGuid AS  VARCHAR(30), 
	@pIsSpecial BIT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRowID BIGINT,
            @sNow DATETIME2 = GETDATE(), 
			@sSpParam VARCHAR(500);

    EXEC spa.GetRowID @pCompNo = 99,
                      @pTableName = 'eQueProcs',
                      @pReturnRID = @sRowID OUTPUT;

	SET @sSpParam = '@pGuid=''' + @pGuid + ''', @pIsSpecial='''+CAST(@pIsSpecial AS VARCHAR(1)) + '''';

    INSERT INTO dbo.eQueProcs
    (
        RowID,
        wCompNo,
        wProcsType,
        wSpName,
        wSpParam,
        wStatus,
        wCrtDt,
        wCrtBy,
        wUpdDt,
        wUpdBy
    )
    SELECT @sRowID,
           99,
           'SMSIOUFOROVEROUTSTANDINGHALF',
           '',
           @sSpParam,
           'O',
           @sNow,
           1000000000,
           @sNow,
           1000000000;
END;



GO
