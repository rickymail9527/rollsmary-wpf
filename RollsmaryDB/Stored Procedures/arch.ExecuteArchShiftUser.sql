SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchShiftUser]
    /*
		eShiftUser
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

    PRINT 'eShiftUser';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eShiftUser';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eShiftUser ON;
        INSERT INTO RollsMaryArch.dbo.eShiftUser
        (
            RowID,
            wCompNo,
            wDeptCode,
            wCageCodeIn,
            wLineGrp,
            wDutyCompNo,
            wDutyCageCodeIn,
            wDate,
            wShift,
            wUserRID,
            wStartDt,
            wEndDt,
            wUpdBy,
            wUpdDt,
            wGuid,
            wType,
            wOperateLocationGrp
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wDeptCode,
               ert.wCageCodeIn,
               ert.wLineGrp,
               ert.wDutyCompNo,
               ert.wDutyCageCodeIn,
               ert.wDate,
               ert.wShift,
               ert.wUserRID,
               ert.wStartDt,
               ert.wEndDt,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wGuid,
               ert.wType,
               ert.wOperateLocationGrp
        FROM RollsMary.dbo.eShiftUser ert
            LEFT JOIN RollsMaryArch.dbo.eShiftUser yert
                ON ert.RowID = yert.RowID
        WHERE ert.wEndDt < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eShiftUser OFF;

        DELETE FROM RollsMary.dbo.eShiftUser
        WHERE wEndDt < @pCutOffDate;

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
