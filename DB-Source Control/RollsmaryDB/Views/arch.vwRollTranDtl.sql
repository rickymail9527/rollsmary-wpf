SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [arch].[vwRollTranDtl]
AS
SELECT 
	arc.RowID ,
	arc.wCompNo ,
	arc.wCageCodeIn ,
	arc.wTranNo ,
	arc.wSeqNo ,
	arc.wDate ,
	arc.wShift ,
	arc.wPeriodCodeIn ,
	arc.wRollDateTime ,
	arc.wCashType ,
	arc.wRolling ,
	arc.wDailyBal ,
	arc.wMthBal ,
	arc.wRemark ,
	arc.wSetType ,
	arc.wUpdBy ,
	arc.wUpdDt ,
	arc.wPrtPage ,
	arc.wPrtRow ,
	arc.wRollTranBal ,
	arc.wIOURefNo ,
	arc.wSettleInstantTranNo ,
	arc.wYear ,
	arc.wMonth ,
	arc.wAgentCodeIn ,
	arc.wCageDailyBal ,
	arc.wCageMthBal ,
	arc.wCurrCode ,
	arc.wFxRate ,
	arc.wIsMthInterestRoll ,
	arc.wIsLocalCapital ,
	arc.wAuthBy ,
	arc.wFxRateChip ,
	arc.wRollingHKD ,
	arc.wTelbSessionID ,
	arc.wRollSource ,
	arc.wGuid ,
	arc.wArchive,
	arc.wSettleCurrCode,
	arc.wPlaceUpdBy, 
	arc.wSection
FROM [RollsMary].[dbo].eRollTranDtl AS arc
WHERE 1 = 0;





GO
