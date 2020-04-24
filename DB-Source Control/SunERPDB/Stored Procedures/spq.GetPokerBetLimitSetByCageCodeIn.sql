SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerBetLimitSetByCageCodeIn]
    (
		@pCageCodeIn VARCHAR(14)		
	)
AS 
    BEGIN	  	
		SELECT pbls.RowID,
               pbls.CompNo,
               pbls.CageCodeIn,
               pbls.CurrCode,
               pbls.BigBlind,
               pbls.SmallBlind,
               pbls.MinCapital,
               pbls.EffectDT,
               pbls.RecStatus,
               pbls.UpdBy,
               pbls.UpdDT,
               pbls.CrtBy,
               pbls.CrtTimestamp
		 FROM dbo.PokerBetLimitSet pbls
		 WHERE (pbls.CageCodeIn=@pCageCodeIn OR ISNULL(@pCageCodeIn,'')='')
		
    END;




GO
