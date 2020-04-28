SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranCustHisLst]
/*
	版面:	運營管理Dtl
	Remark:  用於初始化數據		@LoadOpTranCustHis   function
*/
(
	@pOperateTranRID  AS  BIGINT,
	@pSort			  AS  varchar(200) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort,'');

	WITH cteData
	AS(
       SELECT RowID, wOperateTranRID, wOperateTranDate, wCapitalHKD, wRollingHKD, wWinLossHKD, wUpdBy, wUpdDt, wAddCapital
	   FROM [dbo].[eOperateTranCustHis]
       WHERE wOperateTranRID = @pOperateTranRID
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
