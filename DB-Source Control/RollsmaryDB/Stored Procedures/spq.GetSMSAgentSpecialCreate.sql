SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentSpecialCreate]
(
	/*
		版面：2018-07-23 OP#20576,會計開戶條件，特批開戶

		用途：獲取SMS的內容

		exec [spq].[GetSMSAgentSpecialCreate] '1000010181'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT md.wCName AS wSpecialCreateDeptCName, mlu.wTitle AS wSpecialCreateContentTitle, mauplvl.wAgentCodeIn AS wUpLvlAgentCodeIn,
		   mauplvl.wAgentCode AS wUpLvlAgentCode, mauplvl.wAgentCode_Display AS wUpLvlAgentCode_Display, mauplvl.wCName AS wUpLvlAgentCName,
		   mauplvl.wNickName AS wUpLvlNickName, maupmd.wAgentCodeIn AS wUpLvlMDBOSS_AgentCodeIn, maupmd.wCName AS wUpLvlMDBOSS_CName,
		   maupmd.wNickName AS wUpLvlMDBOSS_NickName, ma.wAgentCodeIn, ma.wAgentCode, ma.wAgentCode_Display, ma.wCName AS wAgentCName,
		   ma.wNickName, IIF(mucrt.RowID IS NULL,muupd.wCName,mucrt.wCName) AS wCrtByCName, IIF(mucrt.RowID IS NULL,muupd.wUsrId,mucrt.wUsrId) AS wCrtByUsrId
	FROM dbo.mAgent ma WITH (NOLOCK)
	LEFT JOIN dbo.mAgentExt mae WITH (NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mDepartment md WITH (NOLOCK) ON md.wCode = mae.wSpecialCreateDept
	LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wCode = mae.wSpecialCreateContent AND mlu.wType = 'SPECCRT_CONTENT' AND mlu.wActive = 'Y'
	LEFT JOIN dbo.mAgent mauplvl WITH (NOLOCK) ON mauplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN dbo.mAgent maupmd WITH (NOLOCK) ON maupmd.wType = 'AUTH' AND maupmd.wAuthIdentity = 'MDBOSS' AND mauplvl.wAgentCodeIn = maupmd.wUpLvlAgentCodeIn AND maupmd.wStatus = 'A' --上線幕後老闆
	LEFT JOIN dbo.mUsr mucrt WITH (NOLOCK) ON mucrt.RowID = ma.wCrtby --因為存在很多wCrtBy為NULL，所以用wUpdBy
	LEFT JOIN dbo.mUsr muupd WITH (NOLOCK) ON muupd.RowID = ma.wUpdBy
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

END
GO
