SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranDtlPhotoLst]
(
	/*
		版面:		營運管理Dtl
		Remark:		加載圖片		@LoadOpTranDtlPhoto,  function
	*/
	@pOperateTranDtlRID  AS  BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllOperateTranDtlPhoto AS (
	   SELECT eotdp.RowID, eotdp.wOperateTranDtlRID, eotdp.wSeqNo, eotdp.wPhoto, eotdp.wStatus, eotdp.wUpdBy, eotdp.wUpdDt, eotdp.wImportRID, eotdp.wGameSet, eotdp.wTableName 
	   FROM dbo.eOperateTranDtlPhoto AS eotdp
	--    UNION ALL
	--    SELECT votdp.RowID, votdp.wOperateTranDtlRID, votdp.wSeqNo, votdp.wPhoto, votdp.wStatus, votdp.wUpdBy, votdp.wUpdDt, votdp.wImportRID, votdp.wGameSet, votdp.wTableName 
	--    FROM arch.vwOperateTranDtlPhoto AS votdp
	),
	cteData
	AS(
       SELECT otdp.RowID, otdp.wOperateTranDtlRID, otdp.wSeqNo, otdp.wPhoto, otdp.wStatus, otdp.wUpdBy, otdp.wUpdDt, otdp.wImportRID, otdp.wGameSet, otdp.wTableName
       FROM cteAllOperateTranDtlPhoto as otdp
       WHERE otdp.wOperateTranDtlRID = @pOperateTranDtlRID
	),
	cteCnt
		AS(
			SELECT COUNT(cteData.RowID) AS wCnt
			 FROM cteData
		)
		SELECT cd.*,cc.wCnt FROM
			cteData cd,
			cteCnt cc
		ORDER BY cd.RowID       
END
GO
