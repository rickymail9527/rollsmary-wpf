SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchBPlaySettleItemSet]
    /*
		eBPlaySettleItemSet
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

    PRINT 'eBPlaySettleItemSet';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eBPlaySettleItemSet';

        INSERT INTO RollsMaryArch.dbo.eBPlaySettleItemSet
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wAgentCodeIn,
            wLineGrp,
            wRatio,
            wType,
            wCurrCode,
            wChipCode,
            wPlayType,
            wCustType,
            wCapitalType,
            wStatus,
            wEffectYearMth,
            wExpireYearMth,
            wSettleCurrCode,
            wCompCodeIn,
            wAgentCodeIn01,
            wAgentCodeIn02,
            wAgentCodeIn03,
            wAgentCodeIn04,
            wAgentCodeIn05,
            wAgentCodeIn06,
            wAgentCodeIn07,
            wAgentCodeIn08,
            wAgentCodeIn09,
            wAgentCodeIn10,
            wIntroducerCodeIn01,
            wIntroducerCodeIn02,
            wCompCommRate,
            wCommRate01,
            wCommRate02,
            wCommRate03,
            wCommRate04,
            wCommRate05,
            wCommRate06,
            wCommRate07,
            wCommRate08,
            wCommRate09,
            wCommRate10,
            wIntroCommRate01,
            wIntroCommRate02,
            wCompDrinkRate,
            wDrinkRate01,
            wDrinkRate02,
            wDrinkRate03,
            wDrinkRate04,
            wDrinkRate05,
            wDrinkRate06,
            wDrinkRate07,
            wDrinkRate08,
            wDrinkRate09,
            wDrinkRate10,
            wIntroDrinkRate01,
            wIntroDrinkRate02,
            wDrinkToCashRate,
            wDrinkToCashRate_Share,
            wAgentLevel01,
            wAgentLevel02,
            wAgentLevel03,
            wAgentLevel04,
            wAgentLevel05,
            wAgentLevel06,
            wAgentLevel07,
            wAgentLevel08,
            wAgentLevel09,
            wAgentLevel10,
            wUpdBy,
            wUpdDt,
            wRemark
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wAgentCodeIn,
               ert.wLineGrp,
               ert.wRatio,
               ert.wType,
               ert.wCurrCode,
               ert.wChipCode,
               ert.wPlayType,
               ert.wCustType,
               ert.wCapitalType,
               ert.wStatus,
               ert.wEffectYearMth,
               ert.wExpireYearMth,
               ert.wSettleCurrCode,
               ert.wCompCodeIn,
               ert.wAgentCodeIn01,
               ert.wAgentCodeIn02,
               ert.wAgentCodeIn03,
               ert.wAgentCodeIn04,
               ert.wAgentCodeIn05,
               ert.wAgentCodeIn06,
               ert.wAgentCodeIn07,
               ert.wAgentCodeIn08,
               ert.wAgentCodeIn09,
               ert.wAgentCodeIn10,
               ert.wIntroducerCodeIn01,
               ert.wIntroducerCodeIn02,
               ert.wCompCommRate,
               ert.wCommRate01,
               ert.wCommRate02,
               ert.wCommRate03,
               ert.wCommRate04,
               ert.wCommRate05,
               ert.wCommRate06,
               ert.wCommRate07,
               ert.wCommRate08,
               ert.wCommRate09,
               ert.wCommRate10,
               ert.wIntroCommRate01,
               ert.wIntroCommRate02,
               ert.wCompDrinkRate,
               ert.wDrinkRate01,
               ert.wDrinkRate02,
               ert.wDrinkRate03,
               ert.wDrinkRate04,
               ert.wDrinkRate05,
               ert.wDrinkRate06,
               ert.wDrinkRate07,
               ert.wDrinkRate08,
               ert.wDrinkRate09,
               ert.wDrinkRate10,
               ert.wIntroDrinkRate01,
               ert.wIntroDrinkRate02,
               ert.wDrinkToCashRate,
               ert.wDrinkToCashRate_Share,
               ert.wAgentLevel01,
               ert.wAgentLevel02,
               ert.wAgentLevel03,
               ert.wAgentLevel04,
               ert.wAgentLevel05,
               ert.wAgentLevel06,
               ert.wAgentLevel07,
               ert.wAgentLevel08,
               ert.wAgentLevel09,
               ert.wAgentLevel10,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wRemark
        FROM RollsMary.dbo.eBPlaySettleItemSet AS ert
            LEFT JOIN RollsMaryArch.dbo.eBPlaySettleItemSet yert
                ON ert.RowID = yert.RowID
        WHERE ert.wExpireYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eBPlaySettleItemSet
        WHERE wExpireYearMth < @pCutOffDate;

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
