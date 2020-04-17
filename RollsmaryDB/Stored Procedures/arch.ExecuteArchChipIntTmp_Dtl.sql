SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchChipIntTmp_Dtl]
    /*
		eChipIntTmp_Dtl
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

    PRINT 'eChipIntTmp_Dtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eChipIntTmp_Dtl';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eChipIntTmp_Dtl ON;
        INSERT INTO RollsMaryArch.dbo.eChipIntTmp_Dtl
        (
            RowID,
            wPeriod,
            wAgentCodeIn,
            wDate,
            wShift1_Open,
            wShift1_Close,
            wShift2_Open,
            wShift2_Close,
            wShift3_Open,
            wShift3_Close,
            wShift1_Interest,
            wShift2_Interest,
            wShift3_Interest,
            wShift1_OverDueIOUAmt,
            wShift2_OverDueIOUAmt,
            wShift3_OverDueIOUAmt,
            wShift1_IOUAmt,
            wShift2_IOUAmt,
            wShift3_IOUAmt,
            wTotalInterest,
            wTotalInterestOverDueDeduct,
            wTotalRealInterest,
            wLocationGrp,
            wCurrCode,
            wFxRate,
            wUserLineGrp
        )
        SELECT ert.RowID,
               ert.wPeriod,
               ert.wAgentCodeIn,
               ert.wDate,
               ert.wShift1_Open,
               ert.wShift1_Close,
               ert.wShift2_Open,
               ert.wShift2_Close,
               ert.wShift3_Open,
               ert.wShift3_Close,
               ert.wShift1_Interest,
               ert.wShift2_Interest,
               ert.wShift3_Interest,
               ert.wShift1_OverDueIOUAmt,
               ert.wShift2_OverDueIOUAmt,
               ert.wShift3_OverDueIOUAmt,
               ert.wShift1_IOUAmt,
               ert.wShift2_IOUAmt,
               ert.wShift3_IOUAmt,
               ert.wTotalInterest,
               ert.wTotalInterestOverDueDeduct,
               ert.wTotalRealInterest,
               ert.wLocationGrp,
               ert.wCurrCode,
               ert.wFxRate,
               ert.wUserLineGrp
        FROM RollsMary.dbo.eChipIntTmp_Dtl AS ert
            LEFT JOIN RollsMaryArch.dbo.eChipIntTmp_Dtl yert
                ON ert.RowID = yert.RowID
        WHERE ert.wDate < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eChipIntTmp_Dtl OFF;

        DELETE FROM RollsMary.dbo.eChipIntTmp_Dtl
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
