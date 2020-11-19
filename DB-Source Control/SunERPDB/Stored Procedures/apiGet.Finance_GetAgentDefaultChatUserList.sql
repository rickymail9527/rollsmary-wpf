SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentDefaultChatUserList]
(
/*
	EXEC [apiGet].[Finance_GetAgentDefaultChatUserList] @pAgentCodeIn = '5000031418'
*/
	@pAgentCodeIn    VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		'' AS wAgentCode_Old,
		usr.wCageCodeIn AS wUserCodeIn, 
		usr.wCName AS wCName, 
		afd.wIsMainInCharge AS wIsMainInCharge,
		CASE WHEN af.wDeptRid = 22 THEN 'MD' WHEN af.wDeptRid = 27 THEN 'VIP' ELSE '' END AS wType,
		'' AS wAuthIdentity
	FROM Rollsmary.dbo.mAgentFollow af
	INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON af.RowID = afd.wAgentFollowRid
	INNER JOIN Rollsmary.dbo.mUsr usr ON afd.wUsrRid = usr.RowID
	WHERE af.wAgentCodeIn = @pAgentCodeIn 
	AND af.wDeptRid IN (22, 27) -- 22 DEVELOP 市場拓展部(MD), 27 HOUSEKEEPER 貴賓服務及客戶關係發展部(VIP)
	AND af.wStatus = 'A' AND afd.wStatus = 'A' AND usr.wStatus = 'ACTIVE'
	AND afd.wYearMth = '' -- Empty = current following
	
	UNION
	
	--Get Lower Level Agent/Auth
	SELECT	ma.wAgentCode_Old,
			ma.wAgentCodeIn, 
			ma.wCName,
			'' AS wIsMainInCharge,
			ma.wType,
			CASE WHEN ma.wAuthIdentity IS NULL THEN '' ELSE ma.wAuthIdentity END AS wAuthIdentity
	FROM  Rollsmary.dbo.mAgent ma 
	WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn
	AND ma.wType IN ('AUTH', 'AGENT')
	AND ma.wStatus = 'A'
	
	UNION
	
	--Get Upper Level Agent
	SELECT  pma.wAgentCode_Old,
			pma.wAgentCodeIn, 
			pma.wCName,
			'' AS wIsMainInCharge,
			pma.wType,
			CASE WHEN pma.wAuthIdentity IS NULL THEN '' ELSE pma.wAuthIdentity END AS wAuthIdentity
	FROM  Rollsmary.dbo.mAgent ma 
	INNER JOIN Rollsmary.dbo.mAgent pma ON pma.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	AND pma.wType IN ('AUTH', 'AGENT')
	AND ma.wStatus = 'A'
	
END
GO
