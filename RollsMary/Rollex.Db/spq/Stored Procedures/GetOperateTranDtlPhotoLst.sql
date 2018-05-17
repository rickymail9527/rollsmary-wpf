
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

	WITH cteData
	AS(
       SELECT RowID, wOperateTranDtlRID, wSeqNo, wPhoto, wStatus, wUpdBy, wUpdDt, wImportRID, wGameSet, wTableName
       FROM [dbo].[eOperateTranDtlPhoto] 
       WHERE wOperateTranDtlRID = @pOperateTranDtlRID
	),
	cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
			 FROM cteData
		)
		SELECT cd.*,cc.wCnt FROM
			cteData cd,
			cteCnt cc
		ORDER BY RowID       
END