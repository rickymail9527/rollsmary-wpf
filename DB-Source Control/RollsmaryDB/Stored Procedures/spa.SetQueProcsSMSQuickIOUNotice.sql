SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsSMSQuickIOUNotice]
(   @pAgentCodeIn VARCHAR(14),
    @pRollTranNo  VARCHAR(14),
	@pPitTranRID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRowID   BIGINT,
            @sNow     DATETIME2   = GETDATE(),
            @sSpParam VARCHAR(500);

    EXEC spa.GetRowID @pCompNo = 99,
                      @pTableName = 'eQueProcs',
                      @pReturnRID = @sRowID OUTPUT;

    SET @sSpParam = CONCAT('@pAgentCodeIn=', '''', @pAgentCodeIn, ''',', '@pRollTranNo=', '''', @pRollTranNo, ''',', '@pPitTranRID=', '''', CAST(@pPitTranRID AS  VARCHAR(14)), ''',', '@pErrCode=@pErrCode OUTPUT,@pErrMsg=@pErrMsg OUTPUT');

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
           'SMSQUICKIOUNOTICE',
           'SUNERP.spa.SetSMSQueProcsQuickIOUNotice_Pit',
           @sSpParam,
           'O',
           @sNow,
           1000000000,
           @sNow,
           1000000000;
END;



GO
