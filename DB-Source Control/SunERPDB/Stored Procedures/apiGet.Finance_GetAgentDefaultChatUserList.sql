SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentDefaultChatUserList]
(
/*
	EXEC [apiGet].[Finance_GetAgentDefaultChatUserList] @pAgentCodeIn = '1000031235'
	EXEC [apiGet].[Finance_GetAgentDefaultChatUserList] @pAgentCodeIn = '97000000010084'
*/
	@pAgentCodeIn    VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sType VARCHAR(10) = '', @sAuthIdentity VARCHAR(50) = '';
	DECLARE @sRtn TABLE (
		wAgentCode_Old  NVARCHAR(20),
		wUserCodeIn     VARCHAR(50),
		wCName          NVARCHAR(50),
		wIsMainInCharge CHAR(1),
		wType           VARCHAR(50),
		wAuthIdentity   VARCHAR(10)
	); 

	-- DBML
	IF 1 = 0 BEGIN
		SELECT * FROM @sRtn
	END

	SELECT TOP(1)
		@sType = wType,
		@sAuthIdentity = wAuthIdentity
	FROM Rollsmary.dbo.mAgent ma 
	WHERE wAgentCodeIn = @pAgentCodeIn
	AND ma.wStatus = 'A'

	IF @sType = 'AGENT' OR (@sType = 'AUTH' AND @sAuthIdentity = 'OWNER') BEGIN  --AGENT
	;WITH cteAgentFollow AS(
		SELECT 
			'' AS wAgentCode_Old,
			CONVERT(varchar(50), usr.RowID) AS wUserCodeIn, 
			usr.wCName AS wCName, 
			afd.wIsMainInCharge AS wIsMainInCharge,
			CASE WHEN af.wDeptRid = 22 THEN 'MD' WHEN af.wDeptRid = 27 THEN 'VIP' ELSE '' END AS wType,
			'' AS wAuthIdentity,
			afd.RowID
		FROM Rollsmary.dbo.mAgentFollow af
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON af.RowID = afd.wAgentFollowRid
		INNER JOIN Rollsmary.dbo.mUsr usr ON afd.wUsrRid = usr.RowID
		WHERE af.wAgentCodeIn = @pAgentCodeIn 
		AND af.wDeptRid IN (22, 27) -- 22 DEVELOP 市場拓展部(MD), 27 HOUSEKEEPER 貴賓服務及客戶關係發展部(VIP)
		AND af.wStatus = 'A' AND afd.wStatus = 'A' AND usr.wStatus = 'ACTIVE'
		AND afd.wYearMth = '' -- Empty = current following
	)

		SELECT ma.wAgentCode_Old,	-- Get Lower Level Auth
			   ma.wAgentCodeIn AS wUserCodeIn, 
			   ma.wCName,
			   '' AS wIsMainInCharge,
			   ma.wType,
		       ISNULL(wAuthIdentity, '') AS wAuthIdentity
		FROM Rollsmary.dbo.mAgent ma 
		WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn
		AND ma.wType IN ('AUTH')
		AND ma.wStatus = 'A'
		UNION ALL
		SELECT wAgentCode_Old,
			   wUserCodeIn,
			   wCName,
			   wIsMainInCharge,
			   wType,
			   wAuthIdentity
		FROM cteAgentFollow af1
		WHERE NOT EXISTS( SELECT 1 FROM cteAgentFollow af2 WHERE af1.wUserCodeIn = af2.wUserCodeIn AND af2.RowID > af1.RowID)
		ORDER BY wType DESC
	END
	ELSE IF @sType = 'AUTH' BEGIN
		DECLARE @sUpLvlAgentCodeIn VARCHAR(14) = ''
		SELECT TOP (1)
			@sUpLvlAgentCodeIn = wUpLvlAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wStatus = 'A'

		;WITH cteAgentFollow AS(
			SELECT 
				'' AS wAgentCode_Old,
				CONVERT(varchar(50), usr.RowID) AS wUserCodeIn, 
				usr.wCName AS wCName, 
				afd.wIsMainInCharge AS wIsMainInCharge,
				CASE WHEN af.wDeptRid = 22 THEN 'MD' WHEN af.wDeptRid = 27 THEN 'VIP' ELSE '' END AS wType,
				'' AS wAuthIdentity,
				afd.RowID
			FROM Rollsmary.dbo.mAgentFollow af
			INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON af.RowID = afd.wAgentFollowRid
			INNER JOIN Rollsmary.dbo.mUsr usr ON afd.wUsrRid = usr.RowID
			WHERE af.wAgentCodeIn = @sUpLvlAgentCodeIn 
			AND af.wDeptRid IN (22, 27) -- 22 DEVELOP 市場拓展部(MD), 27 HOUSEKEEPER 貴賓服務及客戶關係發展部(VIP)
			AND af.wStatus = 'A' AND afd.wStatus = 'A' AND usr.wStatus = 'ACTIVE'
			AND afd.wYearMth = '' -- Empty = current following
		)

		SELECT wAgentCode_Old,	--Get Upper Level Agent
		       wAgentCodeIn AS wUserCodeIn, 
		       wCName,
		       '' AS wIsMainInCharge,
		       wType,
		       ISNULL(wAuthIdentity, '') AS wAuthIdentity
		FROM Rollsmary.dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = @sUpLvlAgentCodeIn
		AND wType IN ('AGENT')
		UNION ALL
		SELECT wAgentCode_Old,
			   wUserCodeIn,
			   wCName,
			   wIsMainInCharge,
			   wType,
			   wAuthIdentity
		FROM cteAgentFollow af1
		WHERE NOT EXISTS( SELECT 1 FROM cteAgentFollow af2 WHERE af1.wUserCodeIn = af2.wUserCodeIn AND af2.RowID > af1.RowID)
		ORDER BY wType DESC
	END
END
GO
