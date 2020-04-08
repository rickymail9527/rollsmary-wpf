SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





-- =============================================
-- Author:		<Author,,Name>
-- ALTER date: <ALTER Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [arch].[ExecuteArchAgentAccountTypeTran]
    /*
		eAgentAccountTypeTran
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

    PRINT 'eAgentAccountTypeTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eAgentAccountTypeTran';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentAccountTypeTran ON;
        INSERT INTO RollsMaryArch.dbo.eAgentAccountTypeTran
        (
            RowID,
            wBatchNo,
            wDate,
            wAgentCodeIn,
            wAccountTypeFm,
            wAccountTypeFmNum,
            wAccountTypeTo,
            wAccountTypeToNum,
            wStatus,
            wUpdBy,
            wUpdDt,
            wValidDate,
            wRolling,
            wCompNo
        )
        SELECT ert.RowID,
               ert.wBatchNo,
               ert.wDate,
               ert.wAgentCodeIn,
               ert.wAccountTypeFm,
               ert.wAccountTypeFmNum,
               ert.wAccountTypeTo,
               ert.wAccountTypeToNum,
               ert.wStatus,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wValidDate,
               ert.wRolling,
               ert.wCompNo
        FROM RollsMary.dbo.eAgentAccountTypeTran AS ert
            LEFT JOIN RollsMaryArch.dbo.eAgentAccountTypeTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wValidDate < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentAccountTypeTran OFF;

        --DELETE FROM RollsMary.dbo.eAgentAccountTypeTran
        --WHERE wValidDate < @pCutOffDate;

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
