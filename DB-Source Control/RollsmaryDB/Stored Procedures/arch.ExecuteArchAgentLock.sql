SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchAgentLock]
    /*
		eAgentLock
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

    PRINT 'eAgentLock';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eAgentLock';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentLock ON;
        INSERT INTO RollsMaryArch.dbo.eAgentLock
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wAgentCodeIn,
            wActionCode,
            wToken,
            wExt,
            wFailCnt,
            wStatus,
            wReqLock,
            wUpdBy,
            wUpdDt,
            wHasIVR,
            wIVRInputPwd,
            wIVRAgentCodeIn,
            wMacAddr,
            wExpireDateTime,
            wAuthID,
            wRemark,
            wMachineName,
            wFinalAuthID
        )
        SELECT eal.RowID,
               eal.wCompNo,
               eal.wCageCodeIn,
               eal.wCurDateTime,
               eal.wAgentCodeIn,
               eal.wActionCode,
               eal.wToken,
               eal.wExt,
               eal.wFailCnt,
               eal.wStatus,
               eal.wReqLock,
               eal.wUpdBy,
               eal.wUpdDt,
               eal.wHasIVR,
               eal.wIVRInputPwd,
               eal.wIVRAgentCodeIn,
               eal.wMacAddr,
               eal.wExpireDateTime,
               eal.wAuthID,
               eal.wRemark,
               eal.wMachineName,
               eal.wFinalAuthID
        FROM RollsMary.dbo.eAgentLock AS eal
            LEFT JOIN RollsMaryArch.dbo.eAgentLock yeal
                ON eal.RowID = yeal.RowID
        WHERE eal.wCurDateTime < @pCutOffDate
              AND yeal.RowID IS NULL;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentLock OFF;

        DELETE FROM RollsMary.dbo.eAgentLock
        WHERE wCurDateTime < @pCutOffDate;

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
