SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTableLstByFilter]
(
    @pTableName VARCHAR(50),
    @pLanguage VARCHAR(10),
    @pCageCodeIn VARCHAR(14) = '',
    @pCompNo INT = 0,
    @pPageSize INT = 20,
    @pPageNo INT = 1
)
AS
BEGIN

    ;WITH cteGameType
     AS
     (
         SELECT wSeqNo  AS RowID,
                wTitle  AS wCName,
                wCode   AS wName,
                wActive AS wStatus,
                wUpdDt  AS wCreateTime,
                wUpdDt,
                wUpdBy
         FROM RollsMary.dbo.mLookUp
         WHERE wType = 'GameType'
               AND wActive = 'Y'
               AND wTitle = 'POKER'
     )
    SELECT mt.RowID                   AS TableRID,
           mt.wCageCodeIn             AS CageCodeIn,
           mt.wRoomCName              AS RoomCName,
           ISNULL(mt.wRoomEName, '')  AS RoomEName,
           mt.wTableCName             AS TableCName,
           ISNULL(mt.wTableEName, '') AS TableEName,
           mt.wCompNo                 AS CompNo,
           ISNULL(lul.Title, '')      AS PokerGameType
    FROM RollsMary.dbo.mTable mt
    INNER JOIN cteGameType    ctegt ON ctegt.RowID = mt.wGameRid
    LEFT JOIN dbo.LookUpLang  lul ON RecType = 'POKER_GAME_TYPE'
                                     AND RecCode = 'texas'
                                     AND
                                     (
                                         lul.Lang = @pLanguage
                                         OR
                                         (
                                             lul.Lang = 'zh-TW'
                                             AND ISNULL(@pLanguage, '') = ''
                                         )
                                     )
    WHERE (
              mt.wCompNo = @pCompNo
              OR @pCompNo = 0
          )
          AND
          (
              mt.wCageCodeIn = @pCageCodeIn
              OR @pCageCodeIn = ''
          )
          AND mt.wStatus = 'O'
          AND mt.wTableCName <> 'pk2623'
          AND mt.wTableCName LIKE '%' + @pTableName + '%'
    ORDER BY TableRID OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;

GO
