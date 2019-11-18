SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsMDMonitorLstSMS]
(@pCurDateTime AS DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRowID BIGINT,
			@sSpParam NVARCHAR(MAX);

    EXEC spa.GetRowID @pCompNo = 99,
                      @pTableName = 'eQueProcs',
                      @pReturnRID = @sRowID OUTPUT;

	SET @sSpParam = '@pDateTime=''' + CAST(@pCurDateTime AS VARCHAR(10)) + '''';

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
           'MDMONITORLSTSMS',
           '',
           @sSpParam,
           'O',
           GETDATE(),
           1000000000,
           GETDATE(),
           1000000000;
END;


GO
