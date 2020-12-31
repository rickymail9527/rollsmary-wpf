SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateGameSiteLst]
	/*
	版面:運營管理Dtl	
	Remark: 用於初始化數據 		@Preload   function
	*/
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteOperateGameSite AS(
		SELECT
		lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle, lu.wDescr, lu.wActive, lu.wUpdBy, lu.wUpdDt, lu.wUserLineGrp, wParentCode,
		0 AS wHaveStaff 
		--wHaveStaff = ISNULL(c.wHavePlaceStaff, 0)
		FROM
		mLookUp lu WITH (NOLOCK)
		--LEFT JOIN
		--mCompany c WITH (NOLOCK) ON lu.wCode = c.wCompNo AND c.wStatus = 'A'
		WHERE
		wType = 'OPERATESITE'
		AND
		lu.wActive = 'Y'
	)
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wHaveStaff
    FROM cteOperateGameSite
	ORDER BY wHaveStaff DESC,wTitle
END

GO
