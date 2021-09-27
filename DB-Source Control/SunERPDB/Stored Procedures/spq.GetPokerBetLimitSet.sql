SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerBetLimitSet]
    (
		@pRowID BIGINT,
		@pRecStatus VARCHAR(1)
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
               pbls.UpdBy,
               pbls.UpdDT,
               pbls.CrtBy,
               pbls.CrtTimestamp
		 FROM dbo.PokerBetLimitSet pbls
		 WHERE (pbls.RowID=@pRowID OR ISNULL(@pRowID,0)=0)
		 AND (pbls.RecStatus=@pRecStatus OR ISNULL(@pRecStatus,'')='')
		
    END;




GO
