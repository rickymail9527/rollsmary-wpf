SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMDAgentFollowMovement] (
/*
版面:新代理跟進管理
	EXEC [spq].[GetMDAgentFollowMovement] '','',20,1
*/
    @pUsrRid BIGINT , --預留, 用於Check是否有權限
    @pLineGrp NVARCHAR(10) , --預留, 用於Check是否有權限Get
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;



	WITH cteAllAgentFollowMovement
	AS (
		SELECT RowID, wCreateDate, wCreateBy, wStatus, wApproveStatus, wExportPDFVersion, wExportPDFDate, wExportPDFBy, wUpdDt, wUpdBy
		FROM dbo.eAgentFollowMovement AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCreateDate, wCreateBy, wStatus, wApproveStatus, wExportPDFVersion, wExportPDFDate, wExportPDFBy, wUpdDt, wUpdBy
		FROM arch.vwAgentFollowMovement AS vcwlt WITH (nolock) 
	), 
	cteData AS (
		SELECT afm.RowID, afm.wCreateDate, afm.wCreateBy,uc.wCName AS wCreateCName, afm.wStatus, afm.wApproveStatus, afm.wExportPDFVersion, afm.wExportPDFDate, 
				afm.wExportPDFBy,ue.wCName AS wExportPDFByCName, afm.wUpdDt, afm.wUpdBy, u.wCName AS wUpdCName
		FROM cteAllAgentFollowMovement afm LEFT OUTER JOIN
			dbo.mUsr AS uc ON afm.wCreateBy = uc.RowID  LEFT OUTER JOIN
			dbo.mUsr AS ue ON afm.wExportPDFBy = ue.RowID  LEFT OUTER JOIN
			dbo.mUsr AS u ON afm.wUpdBy = u.RowID

	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wCreateDate DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

	--ORDER BY ecwlt.wDate DESC
END
GO
