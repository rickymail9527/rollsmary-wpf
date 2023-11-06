SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSpecialSMS]
    /*
		eSpecialSMS
	*/

    -- Add the parameters for the stored procedure here
    @pCutOffDate DATETIME2,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS OFF;

    ----------------------------------------

    DECLARE @sContext_info VARBINARY(128),
            @sTableName VARCHAR(50),
            @sBeginTranCount INT = 0;

    SET @sContext_info = CAST('skipLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    SET @sContext_info = CAST('skiptableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    ----------------------------------------

    PRINT 'eSpecialSMS';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSpecialSMS';


        INSERT INTO RollsMaryArch.dbo.eSpecialSMS
        (
            RowID,
            wDate,
            wSMSType,
            wSMSGrp,
            wUserType,
            wAgentCodeIn,
            wMessage,
            wSendDateTime,
            wStatus,
            wUpdBy,
            wUpdDt,
            wCurrDateTime
        )
        SELECT ert.RowID,
               ert.wDate,
               ert.wSMSType,
               ert.wSMSGrp,
               ert.wUserType,
               ert.wAgentCodeIn,
               ert.wMessage,
               ert.wSendDateTime,
               ert.wStatus,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wCurrDateTime
        FROM RollsMary.dbo.eSpecialSMS ert
            LEFT JOIN RollsMaryArch.dbo.eSpecialSMS yert
                ON ert.RowID = yert.RowID
        WHERE ert.wDate < @pCutOffDate
              AND yert.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eSpecialSMS
        WHERE wDate < @pCutOffDate;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @xstate INT;

        SELECT @pErrCode = ERROR_NUMBER(),
               @pErrMsg = CONCAT(@pErrMsg, CHAR(10), @sTableName, ' - ', '(', ERROR_NUMBER(), ') ', ERROR_MESSAGE()),
               @xstate = XACT_STATE();

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
    END CATCH;
END;




GO
