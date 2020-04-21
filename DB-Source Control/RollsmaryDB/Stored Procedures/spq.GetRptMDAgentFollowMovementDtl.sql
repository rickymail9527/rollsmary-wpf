SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDAgentFollowMovementDtl] (
/*
版面:新代理跟進管理Export PDF
注:匯出時生成版本號 ()
	EXEC [spq].[GetRptMDAgentFollowMovementDtl] '10000000010002','','','','',''
*/
	@pAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
    @pExportPDFBy BIGINT ,
    @pLineGrp NVARCHAR(10),  --預留, 用於Check是否有權限Get,
	@pOutExportPDFVersion VARCHAR(20) OUTPUT,--Export 版本號
	@pOutExportPDFDate  DATETIME OUTPUT,--Export時間 
	@pOutExportPDFByCName  NVARCHAR(30) OUTPUT --Export By
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCurrentVersion INT = 0,
			@sExportPDFVersion VARCHAR(20);
	SET @pOutExportPDFDate = GETDATE();

	SELECT @sExportPDFVersion = wExportPDFVersion FROM dbo.eAgentFollowMovement WHERE RowID = @pAgentFollowMovementRid;

	IF ISNULL(@sExportPDFVersion,'') = ''
	BEGIN
		SET @sCurrentVersion = 0;
	END
	ELSE
	BEGIN
		SET @sCurrentVersion = CONVERT(INT,@sExportPDFVersion);
	END


	 
	UPDATE dbo.eAgentFollowMovement
		SET wExportPDFVersion =CONVERT (VARCHAR,@sCurrentVersion + 1),wExportPDFDate = @pOutExportPDFDate, wExportPDFBy = @pExportPDFBy
	WHERE RowID = @pAgentFollowMovementRid;

	SELECT @pOutExportPDFByCName = wCName FROM dbo.mUsr  WHERE RowID = @pExportPDFBy;			

	SELECT @pOutExportPDFVersion =  wExportPDFVersion FROM dbo.eAgentFollowMovement WHERE RowID = @pAgentFollowMovementRid;

	WITH cteAllAgentFollowMovementDtl
	AS (
		SELECT  RowID, wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wAction, wUpdDt, wUpdBy
		FROM dbo.eAgentFollowMovementDtl AS eafmd WITH (nolock)
		UNION ALL
		SELECT  RowID, wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wAction, wUpdDt, wUpdBy
		FROM arch.vwAgentFollowMovementDtl AS vafmd WITH (nolock) 
	), 
	cteData AS (
		SELECT afmd.RowID, afmd.wAgentFollowMovementRid, afmd.wAgentFollowDtlRid, afmd.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName AS wAgentCName,
				afmd.wTeamRid_org, mt_org.wName AS wTeamName_org, afmd.wUsrRid_org,  uf_org.wCName AS wUsrCName_org,afmd.wIsMainInCharge_org,
				 afmd.wAction, afmd.wTeamRid, 
				mt.wName AS wTeamName, afmd.wUsrRid, uf.wCName AS wUsrCName,afmd.wIsMainInCharge,				
			afmd.wUpdDt
		FROM cteAllAgentFollowMovementDtl afmd INNER JOIN 
			dbo.mAgent ma ON ma.wAgentCodeIn = afmd.wAgentCodeIn LEFT JOIN 
			dbo.mTeam mt_org ON mt_org.RowID = afmd.wTeamRid_org LEFT OUTER JOIN
			dbo.mUsr AS uf_org ON afmd.wUsrRid_org = uf_org.RowID LEFT JOIN 
			dbo.mTeam mt ON mt.RowID = afmd.wTeamRid LEFT OUTER JOIN
			dbo.mUsr AS uf ON afmd.wUsrRid = uf.RowID
		WHERE afmd.wAgentFollowMovementRid = @pAgentFollowMovementRid 
	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wAgentCode_Display, wTeamName_org, wUsrCName_org,wTeamName,wUsrCName  
END
GO
