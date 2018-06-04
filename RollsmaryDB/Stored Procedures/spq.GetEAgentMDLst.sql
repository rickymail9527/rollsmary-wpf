SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--EXEC [spq].[GetEAgentMDLst] '1000010180','','','','','','','','',''
CREATE PROCEDURE [spq].[GetEAgentMDLst]
(
	@pRefNo			varchar(30),
	@pAgentCodeIn	varchar(14),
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
	
	SELECT 
		eam.RowID, 
		eam.wRefNo, 
		eam.wAgentCodeIn,
		eam.wDeptRid,
		eam.wTeamRid,
		eam.wFollowBy,
		eam.wCurDateTime,
	    eam.wStatus,
		eam.wUpdBy,
		eam.wUpdDt,
		eam.wAuthBy,
		eam.wAuthDt,
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wCName ELSE ma.wCName END AS wCName,
		ma.wCreateDate,
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wBirthDate ELSE ma.wBirthDate END AS wBirthDate, 
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wSex ELSE ma.wSex END AS wSex, 
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wNationality ELSE ma.wNationality END AS wNationality, 
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wAgentType ELSE ma.wAgentType END AS wAgentType, 
		mae.wMarketLevelType, 
		mu.wCName AS wFollowByCName, 
		mt.wName AS wTeamName, 
		eam.wEditCount, 
		'Y' AS wIsMDAgent,--ma.wStatus,
		mu.wUsrId,
		mu.wTitle,
		eam.wFollowDt, 
		mu.wPrivateTelCountryCode, 
		mu.wPrivateTel,
		CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN mc2.wCName ELSE mc.wCName END AS wNationalityName, 
		ma.wAgentCode_Display, 
		ma.wAgentCode_Old, 
		ma.wAgentLevel,
		eam.wIDNo
	FROM dbo.eAgentMD eam
	LEFT JOIN dbo.eAgentMDInfo eami ON eami.wRefRID = eam.RowID
	LEFT JOIN dbo.mAgent ma ON eam.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu ON eam.wFollowBy = mu.RowID
	LEFT JOIN dbo.mTeam mt ON mt.RowID = eam.wTeamRid AND mt.wYearMth = ''
	LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = ma.wNationality
	LEFT JOIN dbo.mCountry mc2 ON mc2.wCountryCode = eami.wNationality
	WHERE eam.wRefNo LIKE '%'+@pRefNo+'%'
	AND (eam.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND (eam.wTeamRid = @pTeamRid OR ISNULL(@pTeamRid,0) = 0)
	AND (eam.wFollowBy = @pUsrRid OR ISNULL(@pUsrRid,0) = 0)
	AND (eam.wIDNo = @pIDNo OR ISNULL(@pIDNo,'') = '')
	AND (@pIsAgent = '' OR (@pIsAgent = 'Y' AND ISNULL(eam.wAgentCodeIn,'') <> '') OR (@pIsAgent = 'N' AND ISNULL(eam.wAgentCodeIn,'') = ''))
	AND eam.wStatus <> 'D'
	ORDER BY eam.wUpdDt DESC
	--AND (ma.wAgentType = @pAgentType OR @pAgentType = '')
	--AND (mae.wMarketLevelType = @pMarketLevelType OR @pMarketLevelType = '')
	--AND (ma.wNationality = @pNationality OR @pNationality = '')
	--AND (ma.wSex = @pSex OR @pSex = '')
	
END


GO
