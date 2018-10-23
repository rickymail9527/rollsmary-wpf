SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantCardSetLst]

	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3
		版面:即出卡管理 Get Data
		--------------------------------------------------------
		Sample:	
		
		EXEC [spq].[GetSettleInstantCardSetLst] '',''
	*/

	@pAgentCodeIn			AS varchar(14),
	@pType					AS varchar(20)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--dbml

	 -- DECLARE @rtn TABLE (
		--RowID BIGINT, 
		--wCompNo INT, 
		--wCompanyCName NVARCHAR(30),
		--wCageCodeIn VARCHAR(14), 
		--wCageCName NVARCHAR(30),
		--wType VARCHAR(20), 
		--wLevel INT, 
		--wInstantCodeIn VARCHAR(14), 
		--wInstantAgentCode_Display NVARCHAR(30),
		--wDesc NVARCHAR(300), 
		--wLineGrp NVARCHAR(10), 
		--wLvlAgentCodeIn VARCHAR(14), 
		--wLvlAgentCode_Display NVARCHAR(30),
		--wCustomerRID BIGINT, 
		--wCustomerCName NVARCHAR(30),
		--wValue VARCHAR(20), 
		--wStatus VARCHAR(1), 
		--wUpdBy BIGINT, 
		--wUpdByCName NVARCHAR(30),
		--wUpdDt DATETIME2
	 -- );
	 -- SELECT * FROM @rtn;
	 -- RETURN;

	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wLvlAgentCodeIn ASC)

	IF ISNULL(@pAgentCodeIn,'') != ''
	BEGIN
		--------------------------------------------------------------------------------------------------------------------- 
		--Get Agent 
		INSERT INTO #tmpAgentLvl
		SELECT DISTINCT lv.wAgentCodeIn, lv.wLvlAgentCodeIn
		FROM dbo.mAgentLevel lv
		INNER JOIN dbo.mAgent ag
		ON lv.wAgentCodeIn = ag.wAgentCodeIn
		WHERE lv.wAgentCodeIn = @pAgentCodeIn
		AND lv.wExpireYearMth = ''
		---------------------------------------------------------------------------------------------------------------------
	END

	SELECT 
		sics.RowID, 
		sics.wCompNo, 
		ISNULL(c.wCName,'') AS wCompanyCName,
		sics.wCageCodeIn, 
		ISNULL(ca.wCName,'') AS wCageCName,
		sics.wType, 
		sics.wLevel, 
		sics.wInstantCodeIn, 
		ia.wAgentCode_Display AS wInstantAgentCode_Display,
		sics.wDesc, 
		sics.wLineGrp, 
		sics.wLvlAgentCodeIn,
		ua.wAgentCode_Display AS wLvlAgentCode_Display,
		sics.wCustomerRID, 
		ISNULL(mc.wCustCName,'') AS wCustomerCName,
		sics.wValue, 
		sics.wStatus, 
		sics.wUpdBy,
		ISNULL(p.wCName,'') AS wUpdByCName, 
		sics.wUpdDt
	FROM dbo.mSettleInstantCardSet AS sics 
	LEFT JOIN dbo.mAgent ia
		ON ia.wAgentCodeIn = sics.wInstantCodeIn
	LEFT JOIN dbo.mAgent ua
		ON ua.wAgentCodeIn = sics.wLvlAgentCodeIn
	LEFT JOIN dbo.mUsr AS p 
		ON p.RowID = sics.wUpdBy 
	LEFT JOIN dbo.mCompany AS c WITH (NOLOCK) 
		ON c.wCompNo = sics.wCompNo 
	LEFT JOIN dbo.mCage AS ca WITH (NOLOCK)
		ON ca.wCageCodeIn = sics.wCageCodeIn
	LEFT JOIN dbo.mCustomer AS mc WITH (NOLOCK)
		ON mc.RowID = sics.wCustomerRID
	LEFT JOIN dbo.mAgent AS ma WITH (NOLOCK)
		ON ma.wAgentCodeIn = @pAgentCodeIn
	LEFT JOIN #tmpAgentLvl AS tal WITH (NOLOCK)
		ON tal.wLvlAgentCodeIn = sics.wLvlAgentCodeIn
	WHERE
		(@pType = '' OR @pType = sics.wType) AND
		(@pAgentCodeIn = '' OR (sics.wLevel = 0 OR (sics.wLineGrp = ma.wLineGrp AND ISNULL(sics.wLvlAgentCodeIn,'') = '') OR (sics.wLineGrp = ma.wLineGrp AND sics.wLvlAgentCodeIn = tal.wLvlAgentCodeIn))) AND
		sics.wStatus = 'O' AND
		sics.wType != 'MIN_ROLL'
	ORDER BY sics.wLevel,sics.wType, sics.wInstantCodeIn

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl 
END
GO
