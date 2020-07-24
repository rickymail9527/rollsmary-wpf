SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[OP_GetOperateGameSiteLst]
/*
	exec  [apiGet].[OP_GetOperateGameSiteLst]
*/
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteOperateGameSite AS(
		SELECT
		lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle, lu.wDescr, lu.wActive, lu.wUpdBy, lu.wUpdDt, lu.wUserLineGrp, wParentCode,
		wHaveStaff = ISNULL(c.wHavePlaceStaff, 0),CAST(NULL AS BIGINT) AS wLocationGrpRid
		FROM
		mLookUp lu WITH (NOLOCK)
		LEFT JOIN
		mCompany c WITH (NOLOCK) ON lu.wCode = c.wCompNo AND c.wStatus = 'A'
		WHERE
		wType = 'OPERATESITE'
		AND
		lu.wActive = 'Y'
	)
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wHaveStaff,wLocationGrpRid
    FROM cteOperateGameSite
	ORDER BY wHaveStaff DESC,wTitle
END

GO
