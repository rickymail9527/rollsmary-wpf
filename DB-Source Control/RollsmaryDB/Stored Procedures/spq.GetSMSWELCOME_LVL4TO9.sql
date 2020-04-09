SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSWELCOME_LVL4TO9] 
( 
	/* 
		版面：新開戶代理及股東下線（4-9層） 訊息 
 
		EXEC [spq].[GetSMSWELCOME_LVL4TO9] '1000010180' 
	*/ 
	@pAgentCodeIn   VARCHAR(14) 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
     
	DECLARE @sUpLvlVIPAgentFollowStr NVARCHAR(500), 
			@sUpLvlAgentCodeIn VARCHAR(14) 
 
	DECLARE @sAgentFollowTemp TABLE( 
		wRowNum INT, 
		wMsg NVARCHAR(200) 
	) 
 
	SELECT @sUpLvlAgentCodeIn = wUpLvlAgentCodeIn 
	FROM dbo.mAgent 
	WHERE wAgentCodeIn = @pAgentCodeIn 
 
	;WITH cteAllTeamMembers AS ( 
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock) 
		UNION ALL 
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock) 
	) 
	INSERT INTO @sAgentFollowTemp(wRowNum, wMsg) 
	SELECT 
		ROW_NUMBER() OVER(ORDER BY mafd.wIsMainInCharge DESC, mt.wName, md.wCName),CONCAT(mt.wName,' ',mu.wCName,IIF(ISNULL(mu.wPrivateTel,'') = '','',CONCAT(' ',mu.wPrivateTel)),IIF(mafd.wIsMainInCharge = 'Y',N' (主)','')) 
	FROM 
		dbo.mAgentFollow maf 
	INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth 
	INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid 
	INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = '' 
	INNER JOIN dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = '' 
	INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid 
	WHERE 
		maf.wAgentCodeIn = @sUpLvlAgentCodeIn AND 
		maf.wStatus = 'A' AND 
		mafd.wStatus = 'A' AND 
		mu.wDept = 'HOUSEKEEPER' AND 
		maf.wYearMth = ''  
 
	SELECT @sUpLvlVIPAgentFollowStr = CONCAT(@sUpLvlVIPAgentFollowStr,CHAR(13),CHAR(10),'   ',cd.wMsg) 
	FROM @sAgentFollowTemp cd 
	ORDER BY cd.wRowNum 
 
	SELECT ma.wAgentCodeIn, ma.wUpLvlAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Old,  
		   uplvl.wCName AS wUpLvlAgentCName, uplvl.wAgentCode_Old AS wUpLvlAgentCode_Old,  
		   @sUpLvlVIPAgentFollowStr AS wUpLvlVIPAgentFollowStr, ma.wAgentLevel, ma.wCreateDate 
	FROM dbo.mAgent ma 
	LEFT JOIN dbo.mAgent uplvl ON uplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn 
END 
 
GO
