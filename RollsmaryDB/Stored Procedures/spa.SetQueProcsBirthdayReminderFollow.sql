SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsBirthdayReminderFollow]
(
    @pCurDateTime AS  DATETIME2,
    @pDaysBeforeBD AS INT = 1
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRowID BIGINT,
            @sSpParam NVARCHAR(MAX);

    EXEC spa.GetRowID @pCompNo = 99,
                      @pTableName = 'eQueProcs',
                      @pReturnRID = @sRowID OUTPUT;

    SET @sSpParam = N'@pCurDateTime=''' + CAST(@pCurDateTime AS VARCHAR(10)) + N'''';
    SET @sSpParam += N', @pDaysBeforeBD=''' + CAST(@pDaysBeforeBD AS VARCHAR(10)) + N'''';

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
           'BDREMINDERFOLLOWSMS',
           '',
           @sSpParam,
           'O',
           GETDATE(),
           1000000000,
           GETDATE(),
           1000000000;
END;



GO
