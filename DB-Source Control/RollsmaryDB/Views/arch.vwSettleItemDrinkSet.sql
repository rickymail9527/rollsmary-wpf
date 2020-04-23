SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [arch].[vwSettleItemDrinkSet]
AS
    SELECT  sids.RowID ,
            sids.wCompNo ,
            sids.wCurrCode ,
            sids.wAgentCodeIn ,
            sids.wShareGrp ,
            sids.wDefaultPoint ,
			sids.wRollTypeCode,
            sids.wDefaultCommRate ,
            sids.wStatus ,
            sids.wIsDivestment ,
            sids.wCrtDt ,
            sids.wUpdBy ,
            sids.wUpdDt ,
            sids.wTerminationDate ,
            sids.wCageCodeIn
    FROM    [RollsMary].[dbo].[eSettleItemDrinkSet] AS sids
    WHERE   1 = 0;











GO
