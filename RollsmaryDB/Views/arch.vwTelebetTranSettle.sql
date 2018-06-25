SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwTelebetTranSettle]
AS
SELECT
	  tts.RowID, 
	  tts.wCompNo, 
	  tts.wCageCodeIn, 
	  tts.wCurDateTime, 
	  tts.wType, 
	  tts.wSessionID, 
	  tts.wYearMth,
	  tts.wAgentCodeIn, 
	  tts.wSettleCurrCode, 
	  tts.wRollTypeCode, 
	  tts.wRollingAmt, 
	  tts.wCommRate, 
	  tts.wDrinkRate,
	  tts.wSettleCommission, 
	  tts.wSettleDrink, 
	  tts.wSettleInstantTranNo
FROM [RollsMary].[dbo].[eTelebetTranSettle] AS tts
WHERE 1 = 0;










GO
