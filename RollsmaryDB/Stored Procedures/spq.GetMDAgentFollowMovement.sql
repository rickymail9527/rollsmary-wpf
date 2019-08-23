SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetMDAgentFollowMovement] (
/*
版面:新代理跟進管理
	EXEC [spq].[GetMDAgentFollowMovement] '','','HOUSEKEEPER',20,1
*/
    @pUsrRid BIGINT , --預留, 用於Check是否有權限
    @pLineGrp NVARCHAR(10) , --預留, 用於Check是否有權限Get
	@pDeptCode VARCHAR(20)='',
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;



	WITH cteAllAgentFollowMovement
	AS (
		SELECT RowID, wCreateDate, wCreateBy, wStatus, wApproveStatus, wExportPDFVersion, wExportPDFDate, wExportPDFBy, wUpdDt, wUpdBy
		FROM dbo.eAgentFollowMovement AS afm WITH (nolock)
		UNION ALL
		SELECT RowID, wCreateDate, wCreateBy, wStatus, wApproveStatus, wExportPDFVersion, wExportPDFDate, wExportPDFBy, wUpdDt, wUpdBy
		FROM arch.vwAgentFollowMovement AS afmd WITH (nolock) 
	), 
	
	cteTeam AS (
		SELECT distinct cd.RowID, dp.wCode AS wDeptCode
		FROM cteAllAgentFollowMovement cd
		INNER JOIN dbo.eAgentFollowMovementDtl dtl
		ON cd.RowID = dtl.wAgentFollowMovementRid 
		INNER JOIN dbo.mTeam tm	ON tm.RowID = CASE WHEN dtl.wTeamRid IS NULL THEN dtl.wTeamRid_org ELSE dtl.wTeamRid END              
		INNER JOIN dbo.mDepartment dp	ON  dp.RowID =  tm.wDeptRID		
	),
	cteData AS (
		SELECT afm.RowID, afm.wCreateDate, afm.wCreateBy,uc.wCName AS wCreateCName, afm.wStatus, afm.wApproveStatus, afm.wExportPDFVersion, afm.wExportPDFDate, 
				afm.wExportPDFBy,ue.wCName AS wExportPDFByCName, afm.wUpdDt, afm.wUpdBy, u.wCName AS wUpdCName
		FROM cteAllAgentFollowMovement afm 
			INNER JOIN cteTeam tm
			ON tm.RowID = afm.RowID
			LEFT OUTER JOIN
			dbo.mUsr AS uc ON afm.wCreateBy = uc.RowID  LEFT OUTER JOIN
			dbo.mUsr AS ue ON afm.wExportPDFBy = ue.RowID  LEFT OUTER JOIN
			dbo.mUsr AS u ON afm.wUpdBy = u.RowID
		WHERE wDeptCode = @pDeptCode OR @pDeptCode = ''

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
