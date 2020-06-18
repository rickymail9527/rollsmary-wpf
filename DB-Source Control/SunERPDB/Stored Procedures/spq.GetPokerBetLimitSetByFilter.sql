SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerBetLimitSetByFilter]
    (
		@pCurrCode VARCHAR(3),
		@pRecStatus CHAR(1),
		@pIsEffectDTOnly BINARY = 0,
		@pDistrict VARCHAR(50),
		@pPageSize INT,
		@pPageNo INT,
		@pSort VARCHAR(200)
	)
AS 
    BEGIN
		;WITH cte_countTotal AS (
			SELECT COUNT(*) TotalPokerBetLimitSet
			FROM dbo.PokerBetLimitSet pbls
			INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pbls.CompNo
			WHERE (pbls.CurrCode = @pCurrCode OR ISNULL(@pCurrCode, '')='')
			 AND (mc.wLocation = @pDistrict OR ISNULL(@pDistrict, '')='')
			 AND (pbls.RecStatus = @pRecStatus OR ISNULL(@pRecStatus, '')='')
			 AND (pbls.EffectDT <= SYSDATETIME() OR ISNULL(@pIsEffectDTOnly, 0)=0)
		)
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
               pbls.CrtTimestamp,
			   mc.wLocation AS District,
			   total.TotalPokerBetLimitSet
		 FROM cte_countTotal total, dbo.PokerBetLimitSet pbls
		 INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pbls.CompNo
		 WHERE (pbls.CurrCode = @pCurrCode OR ISNULL(@pCurrCode, '')='')
		 AND (mc.wLocation = @pDistrict OR ISNULL(@pDistrict, '')='')
		 AND (pbls.RecStatus = @pRecStatus OR ISNULL(@pRecStatus, '')='' OR (@pRecStatus = 'A' AND pbls.RecStatus <> 'T'))
		 AND (pbls.EffectDT <= SYSDATETIME() OR ISNULL(@pIsEffectDTOnly, 0)=0)
		 ORDER BY CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) = 1
				THEN pbls.CurrCode END DESC,
			CASE WHEN CHARINDEX('|CurrCode|', @pSort) = 1
				THEN pbls.CurrCode END,
			CASE WHEN CHARINDEX('|SmallBlind_DESC|', @pSort) = 1
				THEN pbls.SmallBlind END DESC,
			CASE WHEN CHARINDEX('|SmallBlind|', @pSort) = 1
				THEN pbls.SmallBlind END,
			CASE WHEN CHARINDEX('|BigBlind_DESC|', @pSort) = 1
				THEN pbls.BigBlind END DESC,
			CASE WHEN CHARINDEX('|BigBlind|', @pSort) = 1
				THEN pbls.BigBlind END,
			CASE WHEN CHARINDEX('|EffectDT_DESC|', @pSort) = 1
				THEN pbls.EffectDT END DESC,
			CASE WHEN CHARINDEX('|EffectDT|', @pSort) = 1
				THEN pbls.EffectDT END,
			CASE WHEN CHARINDEX('|CrtTimestamp_DESC|', @pSort) = 1
				THEN pbls.CrtTimestamp END DESC,
			CASE WHEN CHARINDEX('|CrtTimestamp|', @pSort) = 1
				THEN pbls.CrtTimestamp END,
			CASE WHEN CHARINDEX('|UpdDT_DESC|', @pSort) = 1
				THEN pbls.UpdDT END DESC,
			CASE WHEN CHARINDEX('|UpdDT|', @pSort) = 1
				THEN pbls.UpdDT END,
			CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) > 1
				THEN pbls.CurrCode END DESC,
			CASE WHEN CHARINDEX('|CurrCode|', @pSort) > 1
				THEN pbls.CurrCode END,
			CASE WHEN CHARINDEX('|SmallBlind_DESC|', @pSort) > 1
				THEN pbls.SmallBlind END DESC,
			CASE WHEN CHARINDEX('|SmallBlind|', @pSort) > 1
				THEN pbls.SmallBlind END,
			CASE WHEN CHARINDEX('|BigBlind_DESC|', @pSort) > 1
				THEN pbls.BigBlind END DESC,
			CASE WHEN CHARINDEX('|BigBlind|', @pSort) > 1
				THEN pbls.BigBlind END,
			CASE WHEN CHARINDEX('|EffectDT_DESC|', @pSort) > 1
				THEN pbls.EffectDT END DESC,
			CASE WHEN CHARINDEX('|EffectDT|', @pSort) > 1
				THEN pbls.EffectDT END,
			CASE WHEN CHARINDEX('|CrtTimestamp_DESC|', @pSort) > 1
				THEN pbls.CrtTimestamp END DESC,
			CASE WHEN CHARINDEX('|CrtTimestamp|', @pSort) > 1
				THEN pbls.CrtTimestamp END,
			CASE WHEN CHARINDEX('|UpdDT_DESC|', @pSort) > 1
				THEN pbls.UpdDT END DESC,
			CASE WHEN CHARINDEX('|UpdDT|', @pSort) > 1
				THEN pbls.UpdDT END
		OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY OPTION  ( RECOMPILE );
    END;





GO
