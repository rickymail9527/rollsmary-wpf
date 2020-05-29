SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerRoom]
(
    @pPokerRoomName VARCHAR(50) = '',
    @pLanguage VARCHAR(10),
    @pCageCodeIn VARCHAR(14) = '',
    @pCompNo INT = 0,
	@pDistrictCode VARCHAR(50),
    @pPageSize INT = 20,
    @pPageNo INT = 0
)
AS
BEGIN

    SELECT DISTINCT c.RowID AS CageRID,
			mlul.wTitle AS Title,
			comp.wLocation AS DistrictCode,
			locmlul.wTitle AS Distict,
			compmlul.wTitle AS CompName,
			8 AS Timezone,
			c.wCageCodeIn AS CageCodeIn,
			comp.wCompNo AS CompNo
    FROM RollsMary.dbo.mCage c
    INNER JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'GameType' AND mlu.wActive = 'Y' AND mlu.wTitle = 'POKER'
	INNER JOIN RollsMary.dbo.mTable t ON t.wGameRid = mlu.wSeqNo AND t.wCageCodeIn = c.wCageCodeIn
	INNER JOIN RollsMary.dbo.mCompany comp ON comp.wCompNo = c.wCompNo
	INNER JOIN RollsMary.dbo.mLookUpLang locmlul ON locmlul.wType = 'TT_LOCATION' AND locmlul.wCode = comp.wLocation
	INNER JOIN RollsMary.dbo.mLookUpLang compmlul ON compmlul.wType = 'TT_COMPANY' AND compmlul.wCode = comp.wCompNo
	LEFT JOIN RollsMary.dbo.mLookUpLang mlul ON mlul.wType = 'TT_CAGE' AND mlul.wCode = c.wCageCodeIn
    WHERE (
              c.wCompNo = @pCompNo
              OR ISNULL(@pCompNo, 0) = 0
          )
          AND
          (
              c.wCageCodeIn = @pCageCodeIn
              OR ISNULL(@pCageCodeIn,'') = ''
          )
          AND c.wStatus = 'A'
          AND mlul.wTitle LIKE '%' + ISNULL(@pPokerRoomName, '') + '%'
		  AND ((locmlul.wLang = @pLanguage AND compmlul.wLang = @pLanguage AND mlul.wLang = @pLanguage) 
			OR (ISNULL(@pLanguage, '')='' AND locmlul.wLang = 'zh-TW' AND compmlul.wLang = 'zh-TW' AND mlul.wLang = 'zh-TW'))
		  AND (comp.wLocation = @pDistrictCode OR ISNULL(@pDistrictCode, '') = '')
    ORDER BY CageCodeIn OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;

GO
