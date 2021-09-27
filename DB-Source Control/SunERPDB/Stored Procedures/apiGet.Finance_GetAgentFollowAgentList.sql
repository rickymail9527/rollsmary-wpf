SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentFollowAgentList]
(
/*
	EXEC [apiGet].[Finance_GetAgentFollowAgentList] @pRowID = '34000000010004'
*/
	@pRowID    BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	   
	SELECT
		ma.wAgentCodeIn AS wUserCodeIn, 
		ma.wAgentCode_Old,
		ma.wCName,
		ma.wType,
		ma.wAuthIdentity
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
	INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A' AND af.wDeptRid IN (22, 27) -- 22 DEVELOP 市場拓展部(MD), 27 HOUSEKEEPER 貴賓服務及客戶關係發展部(VIP)
	INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn OR af.wAgentCodeIn = ma.wUpLvlAgentCodeIn) AND ma.wStatus = 'A'
	WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = @pRowID 
	
END
GO
