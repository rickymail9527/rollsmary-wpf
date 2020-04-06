SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





-- =============================================
-- Author:		<Author,,Name>
-- ALTER date: <ALTER Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [arch].[ExecuteArchIOUPenalty]
    /*
		eIOUPenaltySettle
		eIOUPenaltyAgentDtlTran
		eIOUPenaltyDtl
		eIOUPenalty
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

    PRINT 'eIOUPenaltySettle, eIOUPenaltyAgentDtlTran, eIOUPenaltyDtl, eIOUPenalty';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    DECLARE @sContext_info VARBINARY(128),
            @sTableName VARCHAR(50),
            @sBeginTranCount INT = 0;

    SET @sContext_info = CAST('skipLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    SET @sContext_info = CAST('skiptableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    ----------------------------------------

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eIOUPenaltySettle';

        INSERT INTO RollsMaryArch.dbo.eIOUPenaltySettle
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wPenaltyRID,
            wSettleRID,
            wCurrCode,
            wFxRate,
            wAmount,
            wAmountHKD,
            wType,
            wUpdBy,
            wUpdDt,
            wSettleInstantTranNo,
            wMType,
            wAmountOrg
        )
        SELECT eioups.RowID,
               eioups.wCompNo,
               eioups.wCageCodeIn,
               eioups.wPenaltyRID,
               eioups.wSettleRID,
               eioups.wCurrCode,
               eioups.wFxRate,
               eioups.wAmount,
               eioups.wAmountHKD,
               eioups.wType,
               eioups.wUpdBy,
               eioups.wUpdDt,
               eioups.wSettleInstantTranNo,
               eioups.wMType,
               eioups.wAmountOrg
        FROM RollsMary.dbo.eIOUPenaltySettle AS eioups
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioups.wPenaltyRID = eioup.RowID
            LEFT JOIN RollsMaryArch.dbo.eIOUPenaltySettle yeioups
                ON eioups.RowID = yeioups.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C'
              AND yeioups.RowID IS NULL;



        SET @sTableName = 'eIOUPenaltyAgentDtlTran';

        INSERT INTO RollsMaryArch.dbo.eIOUPenaltyAgentDtlTran
        (
            RowID,
            wPenaltyRID,
            wPenaltyDtlRID,
            wPenaltySettleRID,
            wAgentCodeIn,
            wCurDateTime,
            wFreezeRate,
            wCurrCode,
            wFxRate,
            wAmount,
            wAmountHKD,
            wType,
            wStatus,
            wTotSettleAmt,
            wTotSettleAmtHKD,
            wUpdBy,
            wUpdDt,
            wFreezeDtlRID
        )
        SELECT eioupadt.RowID,
               eioupadt.wPenaltyRID,
               eioupadt.wPenaltyDtlRID,
               eioupadt.wPenaltySettleRID,
               eioupadt.wAgentCodeIn,
               eioupadt.wCurDateTime,
               eioupadt.wFreezeRate,
               eioupadt.wCurrCode,
               eioupadt.wFxRate,
               eioupadt.wAmount,
               eioupadt.wAmountHKD,
               eioupadt.wType,
               eioupadt.wStatus,
               eioupadt.wTotSettleAmt,
               eioupadt.wTotSettleAmtHKD,
               eioupadt.wUpdBy,
               eioupadt.wUpdDt,
               eioupadt.wFreezeDtlRID
        FROM RollsMary.dbo.eIOUPenaltyAgentDtlTran AS eioupadt
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioupadt.wPenaltyRID = eioup.RowID
            LEFT JOIN RollsMaryArch.dbo.eIOUPenaltyAgentDtlTran yeioupadt
                ON eioupadt.RowID = yeioupadt.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C'
              AND yeioupadt.RowID IS NULL;



        SET @sTableName = 'eIOUPenaltyDtl';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUPenaltyDtl ON;
        INSERT INTO RollsMaryArch.dbo.eIOUPenaltyDtl
        (
            RowID,
            wPenaltyRID,
            wYearMth,
            wDate,
            wIOURid,
            wBFRemain,
            wRtnAmt,
            wRtnDate,
            wPenaltyDays,
            wPenaltyRate,
            wCurPenalty,
            wRemainAmt,
            wStatus,
            wUpdBy,
            wUpdDt,
            wType,
            wMType,
            wCurrCode,
            wFxRate,
            wBFRemainHKD,
            wRtnAmtHKD,
            wCurPenaltyHKD,
            wRemainAmtHKD,
            wCurPenaltyRtn
        )
        SELECT eioupd.RowID,
               eioupd.wPenaltyRID,
               eioupd.wYearMth,
               eioupd.wDate,
               eioupd.wIOURid,
               eioupd.wBFRemain,
               eioupd.wRtnAmt,
               eioupd.wRtnDate,
               eioupd.wPenaltyDays,
               eioupd.wPenaltyRate,
               eioupd.wCurPenalty,
               eioupd.wRemainAmt,
               eioupd.wStatus,
               eioupd.wUpdBy,
               eioupd.wUpdDt,
               eioupd.wType,
               eioupd.wMType,
               eioupd.wCurrCode,
               eioupd.wFxRate,
               eioupd.wBFRemainHKD,
               eioupd.wRtnAmtHKD,
               eioupd.wCurPenaltyHKD,
               eioupd.wRemainAmtHKD,
               eioupd.wCurPenaltyRtn
        FROM RollsMary.dbo.eIOUPenaltyDtl AS eioupd
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioupd.wPenaltyRID = eioup.RowID
            LEFT JOIN RollsMaryArch.dbo.eIOUPenaltyDtl yeioupd
                ON eioupd.RowID = yeioupd.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C'
              AND yeioupd.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUPenaltyDtl OFF;
        SET @sTableName = 'eIOUPenalty';

        INSERT INTO RollsMaryArch.dbo.eIOUPenalty
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wShift,
            wCurDateTime,
            wPeriodCodeIn,
            wTranNo,
            wAgentCodeIn,
            wInAmt,
            wOutAmt,
            wSettleTranNo,
            wTotSettleAmt,
            wItemType,
            wRemark,
            wUpdBy,
            wUpdDt,
            wRefNo,
            wIOURid,
            wCreateDate,
            wAmount,
            wCreditDays,
            wPenaltyStartDate,
            wBFRemain,
            wRtnAmt,
            wRtnDate,
            wPenaltyDays,
            wPenaltyRate,
            wCurPenalty,
            wRemainAmt,
            wDisable_Permanent,
            wDisable_Current,
            wStatus,
            wActionType,
            wLastSettleDate,
            wPenaltyRID,
            wSystem,
            wYearMth,
            wLastGenDate,
            wSettleInstantTranNo,
            wMType,
            wSettleType,
            wCurrCode,
            wFxRate,
            wInAmtHKD,
            wOutAmtHKD,
            wTotSettleAmtHKD,
            wAmountHKD,
            wBFRemainHKD,
            wRtnAmtHKD,
            wCurPenaltyHKD,
            wRemainAmtHKD,
            wGuid,
            wDisable_Penalty
        )
        SELECT eioup.RowID,
               eioup.wCompNo,
               eioup.wCageCodeIn,
               eioup.wDate,
               eioup.wShift,
               eioup.wCurDateTime,
               eioup.wPeriodCodeIn,
               eioup.wTranNo,
               eioup.wAgentCodeIn,
               eioup.wInAmt,
               eioup.wOutAmt,
               eioup.wSettleTranNo,
               eioup.wTotSettleAmt,
               eioup.wItemType,
               eioup.wRemark,
               eioup.wUpdBy,
               eioup.wUpdDt,
               eioup.wRefNo,
               eioup.wIOURid,
               eioup.wCreateDate,
               eioup.wAmount,
               eioup.wCreditDays,
               eioup.wPenaltyStartDate,
               eioup.wBFRemain,
               eioup.wRtnAmt,
               eioup.wRtnDate,
               eioup.wPenaltyDays,
               eioup.wPenaltyRate,
               eioup.wCurPenalty,
               eioup.wRemainAmt,
               eioup.wDisable_Permanent,
               eioup.wDisable_Current,
               eioup.wStatus,
               eioup.wActionType,
               eioup.wLastSettleDate,
               eioup.wPenaltyRID,
               eioup.wSystem,
               eioup.wYearMth,
               eioup.wLastGenDate,
               eioup.wSettleInstantTranNo,
               eioup.wMType,
               eioup.wSettleType,
               eioup.wCurrCode,
               eioup.wFxRate,
               eioup.wInAmtHKD,
               eioup.wOutAmtHKD,
               eioup.wTotSettleAmtHKD,
               eioup.wAmountHKD,
               eioup.wBFRemainHKD,
               eioup.wRtnAmtHKD,
               eioup.wCurPenaltyHKD,
               eioup.wRemainAmtHKD,
               eioup.wGuid,
               eioup.wDisable_Penalty
        FROM RollsMary.dbo.eIOUPenalty eioup
            LEFT JOIN RollsMaryArch.dbo.eIOUPenalty yeioup
                ON eioup.RowID = yeioup.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C'
              AND yeioup.RowID IS NULL;

        SET @sTableName = 'eIOUPenaltySettle';

        DELETE FROM eioups
        FROM RollsMary.dbo.eIOUPenaltySettle AS eioups
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioups.wPenaltyRID = eioup.RowID
        WHERE wCurDateTime < @pCutOffDate
              AND wStatus = 'C';

        SET @sTableName = 'eIOUPenaltyAgentDtlTran';

        DELETE FROM eioupadt
        FROM RollsMary.dbo.eIOUPenaltyAgentDtlTran AS eioupadt
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioupadt.wPenaltyRID = eioup.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C';

        SET @sTableName = 'eIOUPenaltyDtl';

        DELETE FROM eioupd
        FROM RollsMary.dbo.eIOUPenaltyDtl AS eioupd
            INNER JOIN RollsMary.dbo.eIOUPenalty eioup
                ON eioupd.wPenaltyRID = eioup.RowID
        WHERE eioup.wCurDateTime < @pCutOffDate
              AND eioup.wStatus = 'C';

        SET @sTableName = 'eIOUPenaltyDtl';

        DELETE FROM RollsMary.dbo.eIOUPenalty
        WHERE wCurDateTime < @pCutOffDate
              AND wStatus = 'C';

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
