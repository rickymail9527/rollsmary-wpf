SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_ActionDeptRequestRoom]
    @pXML           XML,
    @pActionType    CHAR(1), -- I/D
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------------------
        -- DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY, wRequestNo VARCHAR(30));

        -- SELECT * FROM @vResult;
        ----------------------------------------------------------------

        IF @pActionType = 'I'
        BEGIN
            EXEC apiSet.SUNTrip_SetDeptRequsetRoom @pXML            = @pXML,
                                                   @pActionType     = 'I',
                                                   @pReturnResult   = @pReturnResult,
                                                   @pTestMode       = @pTestMode,
                                                   @pErrCode        = @pErrCode OUTPUT,
                                                   @pErrMsg         = @pErrMsg OUTPUT;
        END
        ELSE IF @pActionType = 'U'
        BEGIN
            EXEC apiSet.SUNTrip_UpdateDeptRequsetRoom @pXML         = @pXML,
                                                      @pActionType  = 'U',
                                                      @pReturnResult = @pReturnResult,
                                                      @pTestMode    = @pTestMode,
                                                      @pErrCode     = @pErrCode OUTPUT,
                                                      @pErrMsg      = @pErrMsg OUTPUT;
        END
        ELSE
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = N'Unsupport ActionType';
        END
    END
GO
