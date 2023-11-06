SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetCheckUserSpecRight_SUNPPL]
(
	@pUsrRid		BIGINT = 0,
	@pUsrId			VARCHAR(15) = '',
	@pAgentCodeIn	VARCHAR(14) = ''
)
AS
BEGIN
	/*
	DECLARE @Result TABLE (
		AgentCodeIn		VARCHAR(14),
		UsrRid			BIGINT,
		Dept			VARCHAR(15),
		HasRight		VARCHAR(1),
		IsResp			VARCHAR(1)
	)
	--*/

	DECLARE
		@sUsrRid		BIGINT		= @pUsrRid,
		@sUsrId			VARCHAR(15) = @pUsrId,
		@sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn,
		@sDept			VARCHAR(15) = '',
		@sRoleCd		VARCHAR(15) = ''


	SELECT 
		@sDept = mu.wDept,
		@sUsrRid = mu.RowID,
		@sUsrId = mu.wUsrId,
		@sRoleCd = mu.wRoleCd
	FROM Rollsmary.dbo.mUsr mu
	WHERE 
		mu.RowID = @sUsrRid
		OR mu.wUsrId = @sUsrId


	;WITH cteAgent AS (
		SELECT 
			ma.wAgentCodeIn AS AgentCodeIn, 
			ma.wLineGrp, 
			ma.wShareGrp,
			@sUsrRid AS UsrRid,
			@sRoleCd AS RoleCd,
			@sDept AS Dept
		FROM Rollsmary.dbo.mAgent ma
		WHERE
			ma.wStatus IN ('A', 'I')
			AND ma.wType = 'AGENT'
			AND ma.wAgentCodeIn = @sAgentCodeIn
	),
	cteAgentFollow AS (
		SELECT 
			DISTINCT 
			maf.wAgentCodeIn 
		FROM Rollsmary.dbo.mAgentFollow maf
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl mafd
			ON mafd.wAgentFollowRid = maf.RowID
		LEFT JOIN Rollsmary.dbo.mUsr AS mu 
			ON mu.RowID = mafd.wUsrRid
		WHERE 
			maf.wStatus = 'A' 
			AND ISNULL(maf.wYearMth, '') = ''
			AND mafd.wStatus = 'A' AND ISNULL(mafd.wYearMth, '') = ''
			AND mu.RowID = @sUsrRid
	)
	SELECT 
		DISTINCT
		ca.AgentCodeIn,
        ca.UsrRid,
        ca.Dept,
		CASE 
			WHEN ca.AgentCodeIn IN ('1000010180') AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_SPECIALAGENTVIEW' THEN 'N'
			WHEN ca.AgentCodeIn IN ('1000010180') AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_SPECIALAGENTVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
			WHEN ca.Dept = 'DEVELOP' AND ca.wLineGrp IN ('F', 'Q','V') AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_MDVIEW' THEN 'N'
			WHEN ca.Dept = 'DEVELOP' AND ca.wLineGrp IN ('F', 'Q','V') AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_MDVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
			WHEN ca.Dept = 'DEVELOP' AND ca.wLineGrp = 'O' AND ca.wShareGrp = 'OJ' AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_MDVIEW'  THEN 'N'
			WHEN ca.Dept = 'DEVELOP' AND ca.wLineGrp = 'O' AND ca.wShareGrp = 'OJ' AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_MDVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
		ELSE 'Y' 
		END AS HasRight,
		CASE WHEN caf.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END AS IsResp
	FROM cteAgent ca
	LEFT JOIN cteAgentFollow AS caf
		ON caf.wAgentCodeIn = ca.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mRoleFunction mrf
		ON ca.RoleCd = mrf.wRoleCd
		AND mrf.wFunctionCd IN ('SUNPPL_MDVIEW', 'SUNPPL_SPECIALAGENTVIEW')

END
GO
