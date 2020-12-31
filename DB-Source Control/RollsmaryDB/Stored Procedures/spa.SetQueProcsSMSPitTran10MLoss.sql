SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsSMSPitTran10MLoss]
(
    @pRowID AS	BIGINT,
	@pUUID AS  VARCHAR(30)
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

	SET @sSpParam = '@pRowID=''' + CAST(@pRowID AS VARCHAR(30)) + ''', @pUUID='''+ @pUUID + '''';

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
        wUpdBy,
		wPriority
    )
    SELECT @sRowID,
           99,
           'SMSPITTRAN_10MLOSS',
           '',
           @sSpParam,
           'O',
           @sNow,
           1000000000,
           @sNow,
           1000000000,
		   6;
END;



GO
