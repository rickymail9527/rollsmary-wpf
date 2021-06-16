SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtl_ByGuid]
(
/*
	EXEC spq.GetRollTranDtl_ByGuid ''
*/
    @pGuid AS VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ertd.RowID,
           ertd.wCompNo,
           ertd.wCageCodeIn,
           ertd.wTranNo,
           ertd.wSeqNo,
           ertd.wDate,
           ertd.wShift,
           ertd.wPeriodCodeIn,
           ertd.wRollDateTime,
           ertd.wCashType,
           ertd.wRolling,
           ertd.wDailyBal,
           ertd.wMthBal,
           ertd.wRemark,
           ertd.wSetType,
           ertd.wUpdBy,
           ertd.wUpdDt,
           ertd.wPrtPage,
           ertd.wPrtRow,
           ertd.wRollTranBal,
           ertd.wIOURefNo,
           ertd.wSettleInstantTranNo,
           ertd.wYear,
           ertd.wMonth,
           ertd.wAgentCodeIn,
           ertd.wCageDailyBal,
           ertd.wCageMthBal,
           ertd.wCurrCode,
           ertd.wFxRate,
           ertd.wIsMthInterestRoll,
           ertd.wIsLocalCapital,
           ertd.wAuthBy,
           ertd.wFxRateChip,
           ertd.wRollingHKD,
           ertd.wTelbSessionID,
           ertd.wRollSource,
           ertd.wGuid,
           ertd.wArchive,
           ertd.wSettleCurrCode,
           ertd.wSettleInstantRefNo,
           ertd.wPlaceUpdBy
    FROM dbo.eRollTranDtl AS ertd
    WHERE ertd.wGuid = @pGuid;
END;



GO
