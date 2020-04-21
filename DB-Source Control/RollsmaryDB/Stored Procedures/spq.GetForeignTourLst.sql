SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTourLst]
/*
		版面:	海外圍管理
		Remark:			Run_ListViewExportAllCommand;LoadData ;Run_ListViewExportAllCommand		@function 
		exec   [spq].[GetForeignTourLst]  '','','','',null,null,'',1,20
*/
	@pGameSite		VARCHAR(30),
	@pTourType		VARCHAR(10),
	@pForeignTourNo	VARCHAR(20),
	@pAgentCodeIn	AS VARCHAR(14) = NULL,
	@pBeginForeignStartDate   AS DATETIME,
	@pEndForeignStartDate	  AS DATETIME,
	@pLineGrp		AS NVARCHAR(10),			--20170522  R#31791  加上wLineGrp處理
	@pPageNum		INT = 1,
	@pPageSize		INT = 20
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllForeignTran AS (
	   SELECT wForeignTourNo FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT wForeignTourNo FROM arch.vwForeignTran AS vft
	),
	cteView
	AS(
		Select ft.RowID,ft.wCageCodeIn,ft.wCompNo,ft.wAgentCodeIn, m.wAgentCode_Display, 
			   m.wCName as wAgentCName,m.wLineGrp,m.wViewGrp, ft.wTourType, ft.wForeignTourNo, ft.wDate, ft.wGameSite, l.wTitle as wGameSiteName, ft.wStartDate, ft.wRemark,
			   ft.wStatus, ft.wTerminatedDateTime, ft.wUpdBy, p.wCName as wCName, ft.wUpdDt, 
			   (CASE WHEN fta.wForeignTourNo is null THEN 'N' ELSE 'Y' END) as wForeignTranExist --Y for 全團客戶開單,N for 個別客戶開單
		From mForeignTour ft
			LEFT JOIN mUsr p ON p.RowId = ft.wUpdBy
			LEFT JOIN mLookup l ON ft.wGameSite = l.wCode and l.wType = 'F_GAMESITE'
			LEFT JOIN mAgent m ON m.wAgentCodeIn = ft.wAgentCodeIn
			LEFT JOIN (Select distinct wForeignTourNo From cteAllForeignTran) fta on fta.wForeignTourNo = ft.wForeignTourNo
	),cteData
	AS(
		SELECT * FROM 
		cteView
		WHERE (ISNULL(@pGameSite,'') = '' OR wGameSite = @pGameSite) AND
			  (ISNULL(@pTourType,'') = '' OR wTourType = @pTourType) AND
			  (ISNULL(@pForeignTourNo,'') = '' OR wForeignTourNo Like '%' + @pForeignTourNo + '%') AND
			  (ISNULL(@pAgentCodeIn,'') = '' OR  wAgentCodeIn= @pAgentCodeIn) AND
			  ((@pBeginForeignStartDate IS NULL OR wStartDate >= @pBeginForeignStartDate ) AND (@pEndForeignStartDate IS NULL OR wStartDate <= @pEndForeignStartDate)) AND
              (@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp )		--20170522  R#31791  加上wLineGrp處理

	),cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
		FROM cteData
	)
	SELECT *
	FROM cteData,cteCnt
	ORDER BY wDate DESC, wForeignTourNo DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END

GO
