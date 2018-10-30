create PROCEDURE [spq].[GetForeignTourByTourNo]
	@pForeignTourNo			varchar(25)
AS
BEGIN
	SET NOCOUNT ON;

    SELECT 
	  ft.RowID,
       ft.wCageCodeIn,
       ft.wCompNo,
       ft.wAgentCodeIn,
       m.wAgentCode_Display,
       m.wCName AS wAgentCName,
       ft.wTourType,
       ft.wForeignTourNo,
       ft.wDate,
       ft.wGameSite,
       l.wTitle AS wGameSiteName,
       ft.wStartDate,
       ft.wRemark,
       ft.wStatus,
       ft.wTerminatedDateTime,
       ft.wUpdBy,
       p.wCName AS wCName,
       ft.wUpdDt,
       (CASE WHEN fta.wForeignTourNo IS NULL THEN 'N'
            ELSE 'Y'
        END) AS wForeignTranExist --Y for 全團客戶開單,N for 個別客戶開單
    FROM
       mForeignTour ft 
    LEFT JOIN mUsr p
       ON p.RowId = ft.wUpdBy
    LEFT JOIN mLookup l
       ON ft.wGameSite = l.wCode
      AND l.wType = 'F_GAMESITE'
    LEFT JOIN mAgent m
       ON m.wAgentCodeIn = ft.wAgentCodeIn
    LEFT JOIN (SELECT DISTINCT wForeignTourNo FROM eForeignTran)fta
       ON fta.wForeignTourNo = ft.wForeignTourNo
    WHERE 
	   ft.wForeignTourNo = @pForeignTourNo
END