SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerBetLimitSetByLocationGrp]
    (
		@pLocationGrp VARCHAR(14)		
	)
AS 
    BEGIN	  	
		SELECT pbls.RowID AS PokerBetLimitSetRID,
               pbls.CompNo,
               pbls.CageCodeIn,
               pbls.CurrCode,
               pbls.BigBlind,
               pbls.SmallBlind,
               pbls.MinCapital,
               pbls.EffectDT,
               pbls.RecStatus,            
               pbls.UpdDT ,             
               pbls.CrtTimestamp
		 FROM dbo.PokerBetLimitSet pbls
		 INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pbls.CompNo
		 WHERE mc.wLocationGrp=@pLocationGrp 
    END;





GO
