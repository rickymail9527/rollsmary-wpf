SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranDtlPhotoLst]
/*
	版面:	運營管理Dtl
	Remark: 		@LoadOpTranDtlPhoto  function
*/
(
	@pOperateTranDtlRID  AS  BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS(
       SELECT RowID, wOperateTranDtlRID, wSeqNo, wPhoto, wStatus, wUpdBy, wUpdDt, wImportRID, wGameSet, wTableName
       FROM [dbo].[eOperateTranDtlPhoto] 
       WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
	         wStatus = 'O'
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

GO
