SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--EXEC [spq].[GetEAgentMDLst] '1000010180','','','','','','','','',''
--EXEC [spq].[GetEAgentMDLst] '1000010180','','','','','','','','',''

CREATE PROCEDURE [spq].[GetEAgentMDLst]
(
	@pRefNo			varchar(30),
	@pAgentCodeIn	varchar(14),
	@pAgentCName	nvarchar(30),
	@pTeamRid		bigint,
	@pUsrRid		bigint,
	@pIDNo			varchar(50),
	@pIsAgent		varchar(1)
	--@pAgentType		varchar(15),
	--@pMarketLevelType varchar(20),
	--@pNationality	varchar(3),
	--@pSex			varchar(1),	
	--@pIsMDAgent		varchar(1)

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

	WITH cteAgentFollow AS (
		SELECT maf.wAgentCodeIn,
               maf.wDeptRid,
               maf.wTeamRid,
			   mafd.wUsrRid
		FROM Rollsmary.dbo.mAgentFollow AS maf
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
		WHERE maf.wStatus = 'A' AND maf.wYearMth = '' AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
	)
	SELECT
		eam.RowID, 
		eam.RefNo AS wRefNo, 
		eam.AgentCodeIn AS wAgentCodeIn,
		CAST(0 AS BIGINT) AS wDeptRid,
		CAST(0 AS BIGINT) AS wTeamRid,
		CAST(0 AS BIGINT) AS wFollowBy,
		eam.CurDateTime AS wCurDateTime,
	    eam.RecStatus AS wStatus,
		eam.UpdBy AS wUpdBy,
		eam.UpdDt AS wUpdDt,
		eam.AuthBy AS wAuthBy,
		eam.AuthDt AS wAuthDt,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN eami.CName ELSE ma.wCName END AS wCName,
		--ma.wCName,
		ma.wCreateDate,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN eami.BirthDate ELSE ma.wBirthDate END AS wBirthDate, 
		--ma.wBirthDate,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN eami.Sex ELSE ma.wSex END AS wSex, 
		--ma.wSex,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN eami.Nationality ELSE ma.wNationality END AS wNationality, 
		--ma.wNationality,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN eami.AgentType ELSE ma.wAgentType END AS wAgentType, 
		--ma.wAgentType,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end  AS wMarketLevelType, 
		STRING_AGG(CAST(mu.wCName AS NVARCHAR(MAX)), ',') AS wFollowByCName, 
		STRING_AGG(CAST(mt.wName AS NVARCHAR(MAX)), ',') AS wTeamName, 
		eam.EditCount AS wEditCount, 
		'Y' AS wIsMDAgent,--ma.wStatus,
		'' AS wUsrId, --mu.wUsrId,
		'' AS wTitle, --mu.wTitle,
		eam.FollowDt AS wFollowDt, 
		'' AS wPrivateTelCountryCode, --mu.wPrivateTelCountryCode, 
		'' AS wPrivateTel, --mu.wPrivateTel,
		CASE WHEN eam.RecStatus = '' OR eam.AgentCodeIn = '' THEN mc2.wCName ELSE mc.wCName END AS wNationalityName,
		--mc.wCName AS wNationalityName,
		ma.wAgentCode_Display, 
		ma.wAgentCode_Old, 
		ma.wAgentLevel,
		eam.IDNo AS wIDNo
	FROM SUNERP.dbo.AgentMD eam
	LEFT JOIN cteAgentFollow caf ON caf.wAgentCodeIn = eam.AgentCodeIn
	LEFT JOIN SUNERP.dbo.AgentMDInfo eami ON eami.RefRID = eam.RowID
	LEFT JOIN dbo.mAgent ma ON eam.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN dbo.mUsr mu ON caf.wUsrRid = mu.RowID
	LEFT JOIN dbo.mTeam mt ON mt.RowID = caf.wTeamRid AND mt.wYearMth = ''
	LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = ma.wNationality
	LEFT JOIN dbo.mCountry mc2 ON mc2.wCountryCode = eami.Nationality
	WHERE eam.RefNo LIKE '%'+@pRefNo+'%'
	AND (eam.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND (caf.wTeamRid = @pTeamRid OR ISNULL(@pTeamRid,0) = 0)
	AND (caf.wUsrRid = @pUsrRid OR ISNULL(@pUsrRid,0) = 0)
	AND (eam.IDNo = @pIDNo OR ISNULL(@pIDNo,'') = '')
	AND (@pIsAgent = '' OR (@pIsAgent = 'Y' AND ISNULL(eam.AgentCodeIn,'') <> '') OR (@pIsAgent = 'N' AND ISNULL(eam.AgentCodeIn,'') = ''))
	AND eam.RecStatus = 'C'
	AND (ISNULL(@pAgentCName,'') = '' OR (CASE WHEN eam.RecStatus = 'C' OR eam.AgentCodeIn = '' THEN eami.CName ELSE ma.wCName END) like '%' + @pAgentCName + '%')
	GROUP BY CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             eami.CName
             ELSE
             ma.wCName
             END,
             CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             eami.BirthDate
             ELSE
             ma.wBirthDate
             END,
             CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             eami.Sex
             ELSE
             ma.wSex
             END,
             CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             eami.Nationality
             ELSE
             ma.wNationality
             END,
             CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             eami.AgentType
             ELSE
             ma.wAgentType
             END,
             CASE
             WHEN ISNULL(mi.wValue, 'N') = 'Y' THEN
             'STAR'
             ELSE
             'EMPTY'
             END,
             CASE
             WHEN eam.RecStatus = ''
             OR eam.AgentCodeIn = '' THEN
             mc2.wCName
             ELSE
             mc.wCName
             END,
             eam.RowID,
             eam.RefNo,
             eam.AgentCodeIn,
             eam.CurDateTime,
             eam.RecStatus,
             eam.UpdBy,
             eam.UpdDt,
             eam.AuthBy,
             eam.AuthDt,
             ma.wCreateDate,
             eam.EditCount,
             eam.FollowDt,
             ma.wAgentCode_Display,
             ma.wAgentCode_Old,
             ma.wAgentLevel,
             eam.IDNo
	ORDER BY eam.UpdDt DESC
	--AND (ma.wAgentType = @pAgentType OR @pAgentType = '')
	--AND (mae.wMarketLevelType = @pMarketLevelType OR @pMarketLevelType = '')
	--AND (ma.wNationality = @pNationality OR @pNationality = '')
	--AND (ma.wSex = @pSex OR @pSex = '')
	
END


GO
