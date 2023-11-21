SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchAgentCommDrinkDtl]
    /*
		eAgentCommDrinkDtl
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

    PRINT 'eAgentCommDrinkDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eAgentCommDrinkDtl';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentCommDrinkDtl ON;
        INSERT INTO RollsMaryArch.dbo.eAgentCommDrinkDtl
        (
            RowID,
            wCompNo,
            wAgentCodeIn,
            wDnAgentCodeIn,
            wYearMth,
            wRollTypeCode,
            wTableType,
            wPlayType,
            wChipCode,
            wCurr,
            wCustType,
            wCurrCodeLocal,
            wFxRateCurrToLocal,
            wFxRateDivideCurrToLocal,
            wCommRate,
            wDrinkRate,
            wRollingOrg,
            wCommOrg,
            wDrinkShareOrg,
            wDrinkNonShareOrg,
            wRolling,
            wComm,
            wDrinkShare,
            wDrinkNonShare,
            wDrinkGrp,
            wIsBonus,
            wBonusType,
            wCondition,
            wRollTranNo,
            wSettleCurrCode,
            wFxRateCurrToHKD,
            wFxRateDivideCurrToHKD,
            wCommDeductPriority,
            wIsLocalCapital,
            wShowType,
            wIsTelbRolling,
            wIsSCGunner,
            wPointSettleType,
            wCageCodeIn
        )
        SELECT eacdd.RowID,
               eacdd.wCompNo,
               eacdd.wAgentCodeIn,
               eacdd.wDnAgentCodeIn,
               eacdd.wYearMth,
               eacdd.wRollTypeCode,
               eacdd.wTableType,
               eacdd.wPlayType,
               eacdd.wChipCode,
               eacdd.wCurr,
               eacdd.wCustType,
               eacdd.wCurrCodeLocal,
               eacdd.wFxRateCurrToLocal,
               eacdd.wFxRateDivideCurrToLocal,
               eacdd.wCommRate,
               eacdd.wDrinkRate,
               eacdd.wRollingOrg,
               eacdd.wCommOrg,
               eacdd.wDrinkShareOrg,
               eacdd.wDrinkNonShareOrg,
               eacdd.wRolling,
               eacdd.wComm,
               eacdd.wDrinkShare,
               eacdd.wDrinkNonShare,
               eacdd.wDrinkGrp,
               eacdd.wIsBonus,
               eacdd.wBonusType,
               eacdd.wCondition,
               eacdd.wRollTranNo,
               eacdd.wSettleCurrCode,
               eacdd.wFxRateCurrToHKD,
               eacdd.wFxRateDivideCurrToHKD,
               eacdd.wCommDeductPriority,
               eacdd.wIsLocalCapital,
               eacdd.wShowType,
               eacdd.wIsTelbRolling,
               eacdd.wIsSCGunner,
               eacdd.wPointSettleType,
               eacdd.wCageCodeIn
        FROM RollsMary.dbo.eAgentCommDrinkDtl AS eacdd
            LEFT JOIN RollsMaryArch.dbo.eAgentCommDrinkDtl yeacdd
                ON eacdd.RowID = yeacdd.RowID
        WHERE eacdd.wYearMth < @pCutOffDate
              AND yeacdd.RowID IS NULL;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentCommDrinkDtl OFF;
        DELETE FROM RollsMary.dbo.eAgentCommDrinkDtl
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
