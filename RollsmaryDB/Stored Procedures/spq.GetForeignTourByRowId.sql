SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTourByRowId]
	@pRowID			BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pRowID = ISNULL(@pRowID,-1);
	WITH cteAllForeignTran AS (
	   SELECT wForeignTourNo FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT wForeignTourNo FROM arch.vwForeignTran AS vft
	),
	cteView
	AS(
		Select ft.RowID,ft.wCageCodeIn,ft.wCompNo,ft.wAgentCodeIn, m.wAgentCode_Display, 
		   m.wCName as wAgentCName, ft.wTourType, ft.wForeignTourNo, ft.wDate, ft.wGameSite, l.wTitle as wGameSiteName, ft.wStartDate, ft.wRemark,
		   ft.wStatus, ft.wTerminatedDateTime, ft.wUpdBy, p.wCName as wCName, ft.wUpdDt, 
		   (CASE WHEN fta.wForeignTourNo is null THEN 'N' ELSE 'Y' END) as wForeignTranExist --Y for 全團客戶開單,N for 個別客戶開單
		From mForeignTour ft
		LEFT JOIN mUsr p ON p.RowId = ft.wUpdBy
		LEFT JOIN mLookup l ON ft.wGameSite = l.wCode and l.wType = 'F_GAMESITE'
		LEFT JOIN mAgent m ON m.wAgentCodeIn = ft.wAgentCodeIn
		LEFT JOIN (Select distinct wForeignTourNo From cteAllForeignTran) fta on fta.wForeignTourNo = ft.wForeignTourNo
	)
	SELECT * FROM
	cteView
	WHERE RowID = @pRowID
END
GO
