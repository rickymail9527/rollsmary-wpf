SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentListForSMS_Follow]
(
	/*
		SUN CRM 1.23 GetAgentListForSMS
	*/

	@pSearchKeyword AS		NVARCHAR(20),
	@pUsrId AS VARCHAR(15),
	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'   --OP#15851 GetAgentListForSMS isAllowWildcardSearch : "Y" /"N"  這個值是用來判斷這次search 時, 是否允使用 "*" 作為 widecard 符號來做search.
)
AS
--DECLARE
--@pSearchKeyword AS		NVARCHAR(20) = 'JJ7634',
--	@pUsrId AS VARCHAR(15) = '',
--	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'
BEGIN

	DECLARE @sAgentLst TABLE ( [wAgentCodeIn] varchar(14), [wAgentCode_Display] nvarchar(30), [wCName] nvarchar(50), [wMDBOSS_CName] nvarchar(30), [wIsResponsibleAgent] CHAR(1) )

	INSERT INTO @sAgentLst
	EXEC apiGet.SUNCRM_GetAgentCodeIn @pSearchParam = @pSearchKeyword,@pUsrId = @pUsrId, @pIsAllowWildcardSearch = @pIsAllowWildcardSearch -- nvarchar(20)

	--SELECT * FROM @sAgentLst
	-- Exclude V line Agent by Luis 2018-07-05
	DELETE sal
	--SELECT * 
	FROM @sAgentLst sal
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sal.wAgentCodeIn
	WHERE ma.wLineGrp = 'V'

	SELECT al.wAgentCodeIn,
	md.RowID AS wDeptRID,
	ISNULL(md.wCName,'') AS wDeptCName,
	mt.RowID AS wTeamRID,
	ISNULL(mt.wName,'') AS wTeamCName,
	mu.RowID AS wUsrRID,
	ISNULL(mu.wCName,'') AS wUsrCName,
	mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS wTel
	FROM @sAgentLst al
	INNER JOIN dbo.mAgentFollow maf WITH (NOLOCK)
	ON maf.wYearMth = ''
	AND maf.wStatus = 'A'
	AND maf.wAgentCodeIn = al.wAgentCodeIn	
	LEFT JOIN dbo.mTeam mt WITH (NOLOCK)
	ON mt.wYearMth = ''
	AND mt.wStatus = 'A'
	AND mt.wOrgRID = maf.wTeamRid
	LEFT JOIN dbo.mDepartment md WITH (NOLOCK)
	ON md.RowID = maf.wDeptRid
	INNER JOIN dbo.mAgentFollowDtl mafd
	ON mafd.wYearMth = ''
	AND mafd.wStatus = 'A'
	AND mafd.wAgentFollowRid = maf.wOrgRID
	AND mafd.wIsMainInCharge = 'Y'
	LEFT JOIN dbo.mUsr mu WITH (NOLOCK)
	ON mu.RowID = mafd.wUsrRid

END
GO
