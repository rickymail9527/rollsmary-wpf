SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentProfileConditionSetMarkerReturnDay](   
/*
	版面:  call api: 1.1.8 SetRequestIDV2 for  SET_AG_CONDITIONSET 後call sp: [apiSet].[SUN_SetAgentProfileConditionSet] 後發SMS,
				     1.1.16 SetRequestIDV2 for  SET_AG_DOWN_CONDITIONSET 後call sp: [apiSet].[SUN_SetAgentProfileDownConditionSet] 後發SMS,
					 或者React取消申請的時候發
	Remark: R#61423, OP#32467，股東下線設定 - 個人設天期 SMS
	exec [spq].[GetSMSAgentProfileConditionSetMarkerReturnDay] 99000000010079,15,20,'201909'
	exec [spq].[GetSMSAgentProfileConditionSetMarkerReturnDay] 99000000010080,20,30,'201909'
*/
	@pRowID BIGINT, --SUNERP.dbo.AgentProfileConditionSet.RowID
	@pFromMarkerReturnDay INT, --改之前的回M數期
	@pToMarkerReturnDay INT, --改之後的回M數期
	@pYearMth VARCHAR(6) --年月
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentFollowStr NVARCHAR(200)

	DECLARE @sRtn TABLE(
		RowID BIGINT NOT NULL,
		wFromMarkerReturnDay INT,
		wToMarkerReturnDay INT,
		wProfileTranType VARCHAR(5),
		wShareAgentCodeIn VARCHAR(14),
		wShareAgentCode_Display NVARCHAR(30),
		wShareAgentCName NVARCHAR(50),
		wDownLvlAgentCodeIn VARCHAR(14),
		wDownLvlAgentCode_Display NVARCHAR(30),
		wDownLvlAgentCName NVARCHAR(50),
		wAgentFollowStr NVARCHAR(200),
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wUpdDt DATETIME2(7) NOT NULL
	)

	INSERT INTO @sRtn
	(
	    RowID,
	    wFromMarkerReturnDay,
	    wToMarkerReturnDay,
	    wProfileTranType,
	    wShareAgentCodeIn,
	    wShareAgentCode_Display,
	    wShareAgentCName,
	    wDownLvlAgentCodeIn,
	    wDownLvlAgentCode_Display,
	    wDownLvlAgentCName,
	    wAgentFollowStr,
	    wYear,
	    wMonth,
	    wUpdDt
	)
	SELECT apcs.RowID,
		@pFromMarkerReturnDay,
		@pToMarkerReturnDay,
		apcs.ProfileTranType,
		IIF(apcs.ProfileTranType = 'D',apcs.AgentCodeIn,mauplvl.wAgentCodeIn),
		IIF(apcs.ProfileTranType = 'D',ma.wAgentCode_Display,mauplvl.wAgentCode_Display),
		IIF(apcs.ProfileTranType = 'D',ma.wCName,mauplvl.wCName),
		IIF(apcs.ProfileTranType = 'D',N'',ma.wAgentCodeIn),
		IIF(apcs.ProfileTranType = 'D',N'',ma.wAgentCode_Display),
		IIF(apcs.ProfileTranType = 'D',N'',ma.wCName),
		N'',
		LEFT(@pYearMth,4),
		RIGHT(@pYearMth,2),
		apcs.UpdDT
	FROM SUNERP.dbo.AgentProfileConditionSet apcs WITH(NOLOCK)
	LEFT JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = apcs.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent mauplvl WITH(NOLOCK) ON mauplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE apcs.RowID = @pRowID

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT ROW_NUMBER() OVER(ORDER BY mu.wDept, mt.wName, mu.wCName) AS wRowNum, 
			   CONCAT(mt.wName,'-',mu.wCName,IIF(mu.wDept = 'DEVELOP','(MD)','(VIP)')) AS wAgentFollowStr
		FROM @sRtn sr
		INNER JOIN dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.wShareAgentCodeIn
		INNER JOIN dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		WHERE maf.wStatus = 'A' AND
			mafd.wStatus = 'A'  AND		
			mu.wDept IN ('DEVELOP', 'HOUSEKEEPER') AND
			mafd.wIsMainInCharge = 'Y' AND
			maf.wYearMth = '' 
	)
	SELECT @sAgentFollowStr = CONCAT(@sAgentFollowStr,IIF(wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),caf.wAgentFollowStr)
	FROM cteAgentFollow caf
	ORDER BY caf.wRowNum

	UPDATE @sRtn
	SET wAgentFollowStr = ISNULL(@sAgentFollowStr,'')

	SELECT *
	FROM @sRtn

END
GO
