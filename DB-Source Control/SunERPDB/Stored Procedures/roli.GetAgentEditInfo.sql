SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAgentEditInfo]
/*
	Description:
	************
	This SP gets the info for Agent edit in Rolipad V2

	Remarks: 
	********
	
	Example Execution:
	******************
	[roli].[GetAgentEditInfo] '1000010180'

	*/
    @pAgentCodeIn		VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
	
	DECLARE 
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	
	/*
	DECLARE @sResult TABLE
	(
		AgentCodeIn VARCHAR(14),
		Occupation  NVARCHAR(50),     --  職業
		Post  NVARCHAR(50),           -- 職位
		AssetsReport NVARCHAR(100),   -- 資產總值 (港幣) (string for frontend)
		AgentCreateAmt  NVARCHAR(20), -- 開戶金額  (string for frontend)
		County  NVARCHAR(50),         -- 常居地區 (全球)
		City NVARCHAR(20),            -- 常居城市 (全球)
		IsNameCardProvided CHAR(1),   -- 提供卡片
		ExpAutoPay CHAR(1),			  -- 消費自動轉帳
		IsNewsSubscripted CHAR(1),	  -- 關注太陽城訂閱號
		IsIntroSunChat CHAR(1),       -- 介紹SunChat
		IsOnDontDisturbList CHAR(1),  -- 不打擾名單
		Relation NVARCHAR(50),        -- 關係
		RelativeName NVARCHAR(30),    -- 姓名
		RelativeDepartment NVARCHAR(50),  -- 部門
		IsUploadedForm  CHAR(1), -- Upload 申請表 FLAG -- added on 03/01/2020
		ProfessionCode VARCHAR(30), -- 職業  -- added on 30/09/2020 (OP 40782)
		ProfessionRemark NVARCHAR(1000), -- 職業 ->備註 -- added on 30/09/2020 (OP 40782)
		ProfessionPosition NVARCHAR(100), -- 職位   -- added on 30/09/2020 (OP 40782)
		SourceOfFundCode VARCHAR(30), -- 資金來源 -- added on 30/09/2020 (OP 40782)
		SourceOfFundRemark NVARCHAR(1000) -- 資金來源->備註  -- added on 30/09/2020 (OP 40782)
	)
	*/

	;WITH cteUploadFormCount AS (
		SELECT 
		@sAgentCodeIn AS AgentCodeIn,
		COUNT(*) AS UploadCount
		FROM RollsMary_Doc.dbo.eDocument ed
		WHERE 
		ed.wType = 'DOC' 
		AND 
		ed.wCategory = 'AGENT'
		AND
		ed.wRefTable = 'mAgent'
		AND
		ed.wSysRemark = N'開戶表' -- addewd on 14/02/2020
		AND
		ed.wRefRID = CAST(@sAgentCodeIn AS BIGINT)
		AND 
		ed.wStatus = 'A'
		GROUP BY wRefRID
	)
	SELECT 
	ma.wAgentCodeIn AS AgentCodeIn,
	ISNULL(ma.wOccupation, N'') AS Occupation,
	ISNULL(ma.wPost, N'') AS Post,
	ISNULL(ma.wAssetsReport, N'') AS AssetsReport,
	ISNULL(ma.wAgentCreateAmt, N'') AS AgentCreateAmt,
	ISNULL(ma.wCounty, N'') AS County,
	ISNULL(ma.wCity, N'') AS City,
	ISNULL(ma.wIsNameCardProvided, 'N') AS IsNameCardProvided,
	mae.wExpAutoPay AS ExpAutoPay,
	mae.wIsNewsSubscripted AS IsNewsSubscripted,
	mae.wIsIntroSunChat AS IsIntroSunChat,
	mae.wIsOnDontDisturbList AS IsOnDontDisturbList,
	ISNULL(ma.wRelation, N'') AS Relation,
	ISNULL(ma.wRelativeName, N'') AS RelativeName,
	ISNULL(ma.wRelativeDepartment, N'') AS RelativeDepartment,
	CASE WHEN ISNULL(cufc.UploadCount, 0) > 0 OR aaftl.AgentCodeIn IS NULL THEN 'Y' ELSE 'N' END AS IsUploadedForm,
	mae.wProfessionCode AS ProfessionCode,
	mae.wProfessionRemark AS ProfessionRemark,
	mae.wProfessionPosition AS ProfessionPosition,
	mae.wSourceOfFundCode AS SourceOfFundCode,
	mae.wSourceOfFundRemark AS SourceOfFundRemark
	FROM 
	RollsMary.dbo.mAgent ma
	INNER JOIN
	RollsMary.dbo.mAgentExt mae
	ON ma.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN cteUploadFormCount cufc
	ON cufc.AgentCodeIn = ma.wAgentCodeIn
	Left JOIN dbo.AgentAccFormTranLog aaftl
		ON aaftl.AgentCodeIn = ma.wAgentCodeIn
	WHERE 
	ma.wAgentCodeIn = @sAgentCodeIn
	AND
    ma.wStatus <> 'T'
END
GO
