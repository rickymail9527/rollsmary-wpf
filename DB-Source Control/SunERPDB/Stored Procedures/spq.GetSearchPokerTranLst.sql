SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSearchPokerTranLst]
   (
		@pDistrictCode VARCHAR(50),
		@pPokerGameType VARCHAR(15),
		@pCurrCode VARCHAR(3),
		@pSmallBlind NUMERIC(18, 4),
		@pBigBlind NUMERIC(18, 4),
		@pStartDT DATETIME2(7),
		@pLanguage VARCHAR(10) = 'zh-TW',
		@pPageSize INT,
		@pPageNo INT,
		@pSort VARCHAR(200)
    )
AS 
    BEGIN

	;WITH cte_countTotal AS (
		SELECT COUNT(*) TotalPokerTran
		FROM dbo.PokerTran pt
		LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
		WHERE (pt.PokerDate >= @pStartDT OR ISNULL(@pStartDT, '') = '')
			AND (mc.wLocation = @pDistrictCode OR ISNULL(@pDistrictCode, '') = '')
			AND (pt.TableType = @pPokerGameType OR ISNULL(@pPokerGameType, '') = '')
			AND (pt.CurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
			AND (pt.SmallBlind >= @pSmallBlind OR ISNULL(@pSmallBlind, 0) = 0)
			AND (pt.BigBlind <= @pBigBlind OR ISNULL(@pBigBlind, 0) = 0)
	)

	SELECT pt.RowID AS PokerTranRID,
			pt.GameType,
			pt.RefNo,
			pt.PokerDate,
			pt.TableType AS PokerGameTypeCode,
			ISNULL(lugt.Title,'') AS PokerGameType,
			8 AS TimeZone,
			pt.CurrCode,
			pt.MinCapital,
			pt.EntryFee,
			pt.SmallBlind,
			pt.BigBlind,
			pt.MinPlayer,
			pt.MaxPlayer,
			pt.StartDT,
			pt.OwnerAgentCodeIn,
			pt.CageCodeIn,
			ISNULL(lucage.wTitle,'') AS CageName,
			ISNULL(lucomp.wTitle, '') AS CompName,
			pt.TableRID,
			mtable.wTableCName AS TableName,
			mc.wLocation AS DistrictCode,
			ISNULL(lul.wTitle,'') AS District,
			pt.RecStage,
			pt.RecStatus,
			pt.CompNo,
			pt.PrivacyJoin,
			pt.PrivacyView
	FROM dbo.PokerTran pt
	LEFT JOIN RollsMary.dbo.mLookUpLang lucage ON lucage.wType='TT_CAGE' AND lucage.wCode=pt.CageCodeIn AND lucage.wLang=ISNULL(@pLanguage, 'zh-TW')
	LEFT JOIN RollsMary.dbo.mLookUpLang lucomp ON lucomp.wCode=pt.CompNo AND  lucomp.wType='TT_COMPANY' AND  lucomp.wLang= ISNULL(@pLanguage,'zh-TW')
	LEFT JOIN RollsMary.dbo.mTable mtable ON mtable.RowID = pt.TableRID
	LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
	LEFT JOIN RollsMary.dbo.mLookUpLang lul ON lul.wType='TT_LOCATION' AND lul.wCode=mc.wLocation AND lul.wLang=ISNULL(@pLanguage, 'zh-TW')
	LEFT JOIN dbo.LookUpLang lugt ON lugt.RecType = 'POKER_GAME_TYPE' AND lugt.RecCode=pt.TableType AND lugt.Lang=ISNULL(@pLanguage, 'zh-TW') AND lugt.RecStatus='A'
	WHERE (pt.PokerDate >= @pStartDT OR ISNULL(@pStartDT, '') = '')
	AND (mc.wLocation = @pDistrictCode OR ISNULL(@pDistrictCode, '') = '')
	AND (pt.TableType = @pPokerGameType OR ISNULL(@pPokerGameType, '') = '')
	AND (pt.CurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
	AND (pt.SmallBlind >= @pSmallBlind OR ISNULL(@pSmallBlind, 0) = 0)
	AND (pt.BigBlind <= @pBigBlind OR ISNULL(@pBigBlind, 0) = 0)
	ORDER BY CASE WHEN CHARINDEX('|PokerDate_DESC|', @pSort) = 1
				THEN pt.PokerDate END DESC,
			CASE WHEN CHARINDEX('|PokerDate|', @pSort) = 1
				THEN pt.PokerDate END,
			CASE WHEN CHARINDEX('|DistrictCode_DESC|', @pSort) = 1
				THEN mc.wLocation END DESC,
			CASE WHEN CHARINDEX('|DistrictCode|', @pSort) = 1
				THEN mc.wLocation END,
			CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) = 1
				THEN pt.CurrCode END DESC,
			CASE WHEN CHARINDEX('|CurrCode|', @pSort) = 1
				THEN pt.CurrCode END,
			CASE WHEN CHARINDEX('|SmallBlind_DESC|', @pSort) = 1
				THEN pt.SmallBlind END DESC,
			CASE WHEN CHARINDEX('|SmallBlind|', @pSort) = 1
				THEN pt.SmallBlind END,
			CASE WHEN CHARINDEX('|BigBlind_DESC|', @pSort) = 1
				THEN pt.BigBlind END DESC,
			CASE WHEN CHARINDEX('|BigBlind|', @pSort) = 1
				THEN pt.BigBlind END,
			CASE WHEN CHARINDEX('|PokerDate_DESC|', @pSort) > 1
				THEN pt.PokerDate END DESC,
			CASE WHEN CHARINDEX('|PokerDate|', @pSort) > 1
				THEN pt.PokerDate END,
			CASE WHEN CHARINDEX('|DistrictCode_DESC|', @pSort) > 1
				THEN mc.wLocation END DESC,
			CASE WHEN CHARINDEX('|DistrictCode|', @pSort) > 1
				THEN mc.wLocation END,
			CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) > 1
				THEN pt.CurrCode END DESC,
			CASE WHEN CHARINDEX('|CurrCode|', @pSort) > 1
				THEN pt.CurrCode END,
			CASE WHEN CHARINDEX('|SmallBlind_DESC|', @pSort) > 1
				THEN pt.SmallBlind END DESC,
			CASE WHEN CHARINDEX('|SmallBlind|', @pSort) > 1
				THEN pt.SmallBlind END,
			CASE WHEN CHARINDEX('|BigBlind_DESC|', @pSort) > 1
				THEN pt.BigBlind END DESC,
			CASE WHEN CHARINDEX('|BigBlind|', @pSort) > 1
				THEN pt.BigBlind END
	OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY OPTION ( RECOMPILE );

    END;
				







GO
