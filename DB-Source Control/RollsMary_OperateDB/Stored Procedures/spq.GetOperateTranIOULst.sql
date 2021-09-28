SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranIOULst]
/*
	版面:	運營管理Dtl
	Remark: 		@LoadOpTranIOU  function
*/

(
	@pOperateTranDtlRID  AS  BIGINT,
	@pSort			AS  varchar(200) =''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort,'');

	WITH cteData
	AS(
       SELECT RowID,wOperateTranDtlRID,wSPIOURID,wSPIOURefNo,wIOURID,wIOUType,wIOURefNo,wUpdBy,wUpdDt
	   FROM [dbo].[eOperateTranIOU]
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
	ORDER BY wUpdDt DESC        
END

GO
