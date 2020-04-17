SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQRCodeToken]
(
    @pAgentCodeIn NVARCHAR(14),
    @pCreatedDateTime DATETIME2(7),
    @pGuid VARCHAR(30),
    @pRequestId BIGINT,
    @pActionType CHAR(1), -- I/U
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RtnResult TABLE
    (
        RowID BIGINT NOT NULL
    );

    DECLARE @sBeginTranCount INT = 0,
            @sMainCompNo INT = 99;
    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF @pActionType = 'I'
        BEGIN
            INSERT INTO dbo.eQRCodeToken
            (
                wAgentCodeIn,
                wCreatedDateTime,
				wGuid,
				wRequestId
            )
            VALUES
            (@pAgentCodeIn, @pCreatedDateTime,@pGuid,@pRequestId);
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            UPDATE dbo.eQRCodeToken
            SET wRequestId = @pRequestId
            WHERE wGuid = @pGuid 
			AND wAgentCodeIn = @pAgentCodeIn;
        END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        IF @pErrMsg <> @sCatchErrorMessage
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF (
               @sBeginTranCount = 0
               AND @@trancount > 0
           )
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
        SELECT *
        FROM @RtnResult;
        -- Write Log
        EXEC spa.WriteErrorLog @sMainCompNo,
                               @sMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;
END;

GO
