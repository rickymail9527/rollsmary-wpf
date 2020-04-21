SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetActionCheckFailLog]
(
    @pRowID BIGINT,
    @pMachineName NVARCHAR(100),
    @pLoginID VARCHAR(15),
    @pName NVARCHAR(30),
    @pDepartment NVARCHAR(50),
    @pFailedActionCodeDateTime DATETIME2,
    @pMenuAction VARCHAR(50),
    @pActionAgentCodeIn VARCHAR(14),
    @pActionCode VARCHAR(64),
    @pCardActionCode VARCHAR(64),
    @pReason VARCHAR(100),
    @pFunctionCd VARCHAR(40),
    @pRecordState VARCHAR(1),
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pReturnResultSet CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'eActionCheckFailLog',
            @sBeginTranCount INT = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF (@pRecordState = 'I')
        BEGIN
            INSERT INTO [RollsMary_Sync].[dbo].[eActionCheckFailLog]
            (
                [wMachineName],
                [wLoginID],
                [wName],
                [wDepartment],
                [wFailedActionCodeDateTime],
                [wMenuAction],
                [wActionAgentCodeIn],
                [wActionCode],
                [wCardActionCode],
                [wReason],
                [wFunctionCd]
            )
            VALUES
            (@pMachineName, @pLoginID, @pName, @pDepartment, @pFailedActionCodeDateTime, @pMenuAction,
             @pActionAgentCodeIn, @pActionCode, @pCardActionCode, @pReason, @pFunctionCd);
        END;

        IF (@pRecordState = 'U')
        BEGIN
            UPDATE acfl_t
            SET acfl_t.wMachineName = @pMachineName,
                acfl_t.wLoginID = @pLoginID,
                acfl_t.wName = @pName,
                acfl_t.wDepartment = @pDepartment,
                acfl_t.wFailedActionCodeDateTime = @pFailedActionCodeDateTime,
                acfl_t.wMenuAction = @pMenuAction,
                acfl_t.wActionAgentCodeIn = @pActionAgentCodeIn,
                acfl_t.wActionCode = @pActionCode,
                acfl_t.wCardActionCode = @pCardActionCode,
                acfl_t.wReason = @pReason,
                acfl_t.wFunctionCd = @pFunctionCd
            FROM [RollsMary_Sync].[dbo].[eActionCheckFailLog] acfl_t
            WHERE acfl_t.RowID = @pRowID;
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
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

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 70001;
        END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate != 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;

    END CATCH;
END;
GO
