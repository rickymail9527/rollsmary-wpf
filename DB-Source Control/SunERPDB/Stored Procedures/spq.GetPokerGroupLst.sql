SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerGroupLst]
(
    @pGroupTitle VARCHAR(50),
    @pGroupCode VARCHAR(50),
    @pLanguage VARCHAR(10),
	@pIsTournament BINARY, -- for mysql is is_tournament_event
    @pPageSize INT = 20,
    @pPageNo INT = 0
)
AS
BEGIN

    SELECT Title   AS PokerGroupName,
           RecCode AS PokerGroupCode
    FROM dbo.LookUpLang
    WHERE RecType = 'POKER_GROUP'
          AND (Lang = @pLanguage OR ISNULL(@pLanguage, '') = '')
          AND (RecCode = @pGroupCode OR ISNULL(@pGroupCode, '') = '')
          AND (RecType LIKE '%' + ISNULL(@pGroupTitle, '') + '%')
		  AND (@pIsTournament = 0 OR @pIsTournament IS NULL)
    ORDER BY RecCode OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;

GO
