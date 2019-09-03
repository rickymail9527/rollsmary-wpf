SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSettleTranPointSum_TryRun]
    /*
		eSettleTranPointSum_TryRun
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

    PRINT 'eSettleTranPointSum_TryRun';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSettleTranPointSum_TryRun';


        INSERT INTO RollsMaryArch.dbo.eSettleTranPointSum_TryRun
        (
            RowID,
            wType,
            wRecordRid,
            wCompNo,
            wAgentCodeIn,
            wCurrCode,
            wSettleLineGrp,
            wSettleYearMth,
            wYearMth,
            wExpirePeriod,
            wFxRateLocalToHKD_Point_OrgTran,
            wFxRateLocalToHKD_Point,
            wDrinkMix_Org,
            wDrinkShare_Org,
            wDrinkNonShare_Org,
            wDrinkMix,
            wDrinkShare,
            wDrinkNonShare,
            wDrinkMixSettle,
            wDrinkShareSettle,
            wDrinkNonShareSettle,
            wDrinkShareToCash_Point,
            wDrinkShareToCash,
            wDrinkShareToCashSettle,
            wDrinkNonShareToCash_Point,
            wDrinkNonShareToCash,
            wDrinkToCashRate,
            wDrinkGrp,
            wSettleRID,
            wIsDrinkToCash,
            wAllowToDeductCardExp,
            wDrinkCurr,
            wLocationGrp,
            wCageCodeIn
        )
        SELECT estps_tr.RowID,
               estps_tr.wType,
               estps_tr.wRecordRid,
               estps_tr.wCompNo,
               estps_tr.wAgentCodeIn,
               estps_tr.wCurrCode,
               estps_tr.wSettleLineGrp,
               estps_tr.wSettleYearMth,
               estps_tr.wYearMth,
               estps_tr.wExpirePeriod,
               estps_tr.wFxRateLocalToHKD_Point_OrgTran,
               estps_tr.wFxRateLocalToHKD_Point,
               estps_tr.wDrinkMix_Org,
               estps_tr.wDrinkShare_Org,
               estps_tr.wDrinkNonShare_Org,
               estps_tr.wDrinkMix,
               estps_tr.wDrinkShare,
               estps_tr.wDrinkNonShare,
               estps_tr.wDrinkMixSettle,
               estps_tr.wDrinkShareSettle,
               estps_tr.wDrinkNonShareSettle,
               estps_tr.wDrinkShareToCash_Point,
               estps_tr.wDrinkShareToCash,
               estps_tr.wDrinkShareToCashSettle,
               estps_tr.wDrinkNonShareToCash_Point,
               estps_tr.wDrinkNonShareToCash,
               estps_tr.wDrinkToCashRate,
               estps_tr.wDrinkGrp,
               estps_tr.wSettleRID,
               estps_tr.wIsDrinkToCash,
               estps_tr.wAllowToDeductCardExp,
               estps_tr.wDrinkCurr,
               estps_tr.wLocationGrp,
               estps_tr.wCageCodeIn
        FROM RollsMary.dbo.eSettleTranPointSum_TryRun AS estps_tr
            LEFT JOIN RollsMaryArch.dbo.eSettleTranPointSum_TryRun yert
                ON estps_tr.RowID = yert.RowID
        WHERE estps_tr.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eSettleTranPointSum_TryRun
        WHERE wYearMth < @pCutOffDate;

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
