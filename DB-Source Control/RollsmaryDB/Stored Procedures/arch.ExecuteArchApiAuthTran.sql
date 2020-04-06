SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchApiAuthTran]
    /*
		eApiAuthTran
		eApiAuthTranDtl		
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

    PRINT 'eApiAuthTran, eApiAuthTranDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eApiAuthTranDtl';

        INSERT INTO RollsMaryArch.dbo.eApiAuthTranDtl
        (
            RowID,
            wRefRowID,
            wProcessID,
            wStartDateTime,
            wQueryStr
        )
        SELECT eaatd.RowID,
               eaatd.wRefRowID,
               eaatd.wProcessID,
               eaatd.wStartDateTime,
               eaatd.wQueryStr
        FROM RollsMary.dbo.eApiAuthTranDtl eaatd
            INNER JOIN RollsMary.dbo.eApiAuthTran eaat
                ON eaat.RowID = eaatd.wRefRowID
            LEFT JOIN RollsMaryArch.dbo.eApiAuthTranDtl yeaatd
                ON eaatd.RowID = yeaatd.RowID
        WHERE eaat.wCurDateTime < @pCutOffDate
              AND yeaatd.RowID IS NULL;

        SET @sTableName = 'eApiAuthTran';

        INSERT INTO RollsMaryArch.dbo.eApiAuthTran
        (
            RowID,
            wType,
            wProcessType,
            wAgentCodeIn,
            wAgentCodeIn_Auth,
            wCurDateTime,
            wReferGuid,
            wGuid,
            wOneTimePassword,
            wStatus,
            wFailCnt,
            wIVRFailCnt,
            wSysFailCnt,
            wResetOTPCnt
        )
        SELECT eaat.RowID,
               eaat.wType,
               eaat.wProcessType,
               eaat.wAgentCodeIn,
               eaat.wAgentCodeIn_Auth,
               eaat.wCurDateTime,
               eaat.wReferGuid,
               eaat.wGuid,
               eaat.wOneTimePassword,
               eaat.wStatus,
               eaat.wFailCnt,
               eaat.wIVRFailCnt,
               eaat.wSysFailCnt,
               eaat.wResetOTPCnt
        FROM RollsMary.dbo.eApiAuthTran eaat
            LEFT JOIN RollsMaryArch.dbo.eApiAuthTran yeaat
                ON eaat.RowID = yeaat.RowID
        WHERE eaat.wCurDateTime < @pCutOffDate
              AND yeaat.RowID IS NULL;

        SET @sTableName = 'eApiAuthTranDtl';

        DELETE eaatd
        FROM RollsMary.dbo.eApiAuthTranDtl eaatd
            INNER JOIN RollsMary.dbo.eApiAuthTran eaat
                ON eaat.RowID = eaatd.wRefRowID
        WHERE eaat.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eApiAuthTran';

        DELETE eaat
        FROM RollsMary.dbo.eApiAuthTran eaat
        WHERE eaat.wCurDateTime < @pCutOffDate;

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
