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
	),
	  cteAllRollTranDtlWithIOURefNo AS
	(
	  Select rtd.RowID ,rtd.wCompNo ,rtd.wCageCodeIn ,rtd.wTranNo ,rtd.wSeqNo ,rtd.wDate ,rtd.wShift ,rtd.wPeriodCodeIn ,rtd.wRollDateTime ,rtd.wCashType ,rtd.wRolling,
		rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtdi.wIOURefNo, rtd.wSettleInstantTranNo, 
		rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy, 
		rtd.wFxRateChip, rtd.wRollingHKD, rtd.wTelbSessionID 
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
	cteAllRollTranDtlWithIOURefNoV2 AS
	(
	    Select DISTINCT rtd.RowID ,rtd.wCompNo ,rtd.wCageCodeIn ,rtd.wTranNo ,rtd.wSeqNo ,rtd.wDate ,rtd.wShift ,rtd.wPeriodCodeIn ,rtd.wRollDateTime ,rtd.wCashType ,rtd.wRolling,
		rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
		wIOURefNo=STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, ''),
		rtd.wSettleInstantTranNo,rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy, 
		rtd.wFxRateChip, rtd.wRollingHKD, rtd.wTelbSessionID 
		FROM cteAllRollTranDtlWithIOURefNo AS rtd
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
	  FROM cteAllRollTranDtlWithIOURefNoV2
	  WHERE RowID = @pRowID;
END

GO
