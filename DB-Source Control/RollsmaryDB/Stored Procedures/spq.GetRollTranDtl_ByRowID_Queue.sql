SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtl_ByRowID_Queue]
(
	/*Get所有Field  eRollTranDtl*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼 eRollTranDtl _eRollTranDtl = pDb.eRollTranDtl.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
     */
	WITH cteAllRollTranDtl AS
	(
		Select RowID ,wCompNo ,wCageCodeIn ,wTranNo ,wSeqNo ,wDate ,wShift ,wPeriodCodeIn ,wRollDateTime ,wCashType ,wRolling,
		wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, 
		wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, 
		wFxRateChip, wRollingHKD, wTelbSessionID
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID ,wCompNo ,wCageCodeIn ,wTranNo ,wSeqNo ,wDate ,wShift ,wPeriodCodeIn ,wRollDateTime ,wCashType ,wRolling,
		wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, 
		wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, 
		wFxRateChip, wRollingHKD, wTelbSessionID 
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT [RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wTranNo]
		  ,[wSeqNo]
		  ,[wDate]
		  ,[wShift]
		  ,[wPeriodCodeIn]
		  ,[wRollDateTime]
		  ,[wCashType]
		  ,[wRolling]
		  ,[wDailyBal]
		  ,[wMthBal]
		  ,[wRemark]
		  ,[wSetType]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wPrtPage]
		  ,[wPrtRow]
		  ,[wRollTranBal]
		  ,[wIOURefNo]
		  ,[wSettleInstantTranNo]
		  ,[wYear]
		  ,[wMonth]
		  ,[wAgentCodeIn]
		  ,[wCageDailyBal]
		  ,[wCageMthBal]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wIsMthInterestRoll]
		  ,[wIsLocalCapital]
		  ,[wAuthBy]
		  ,[wFxRateChip]
		  ,[wRollingHKD]
		  ,[wTelbSessionID]
	  FROM cteAllRollTranDtl
	  WHERE RowID = @pRowID;
END
GO
