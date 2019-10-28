SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantCardSetLst_ByAgent]

	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3
		版面:即出V3 - 即出卡Setting
		--------------------------------------------------------
		Sample:	
		
		EXEC [spq].[GetSettleInstantCardSetLst_ByAgent] '1000010180'
	*/

	@pAgentCodeIn			AS varchar(14)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--dbml

	 -- DECLARE @rtn TABLE (
		--RowID BIGINT, 
		--wCompNo INT, 
		--wCageCodeIn VARCHAR(14), 
		--wType VARCHAR(20), 
		--wLevel INT, 
		--wInstantCodeIn VARCHAR(14), 
		--wInstantAgentCode_Display NVARCHAR(30),
		--wInstantAgentName	NVARCHAR(30),
		--wDesc NVARCHAR(300), 
		--wLineGrp NVARCHAR(10), 
		--wLvlAgentCodeIn VARCHAR(14), 
		--wCustomerRID BIGINT, 
		--wStatus VARCHAR(1), 
		--wUpdBy BIGINT, 
		--wUpdDt DATETIME2
	 -- );
	 -- SELECT * FROM @rtn;
	 -- RETURN;

	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wLvlAgentCodeIn ASC)

	--------------------------------------------------------------------------------------------------------------------- 
	--Get Upper Level Agent 
	INSERT INTO #tmpAgentLvl
	SELECT DISTINCT lv.wAgentCodeIn, lv.wLvlAgentCodeIn
	FROM dbo.mAgentLevel lv
	INNER JOIN dbo.mAgent ag
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wAgentCodeIn = @pAgentCodeIn
	AND lv.wExpireYearMth = ''
	---------------------------------------------------------------------------------------------------------------------
	;WITH cteCardList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY sics.wType ORDER BY sics.wLevel DESC, sics.wUpdDt DESC) AS wRowOrder, 
			sics.RowID, 
			sics.wCompNo, 
			sics.wCageCodeIn, 
			sics.wType, 
			sics.wLevel, 
			sics.wInstantCodeIn, 
			ia.wAgentCode_Display AS wInstantAgentCode_Display,
			ia.wCName AS wInstantAgentName,
			sics.wDesc, 
			sics.wLineGrp, 
			sics.wLvlAgentCodeIn,
			sics.wCustomerRID, 
			sics.wValue, 
			sics.wStatus, 
			sics.wUpdBy,
			sics.wUpdDt
		FROM dbo.mSettleInstantCardSet AS sics 
		LEFT JOIN dbo.mAgent ia
			ON ia.wAgentCodeIn = sics.wInstantCodeIn
		LEFT JOIN dbo.mAgent ua
			ON ua.wAgentCodeIn = sics.wLvlAgentCodeIn
		LEFT JOIN dbo.mCustomer AS mc WITH (NOLOCK)
			ON mc.RowID = sics.wCustomerRID
		LEFT JOIN dbo.mAgent AS ma WITH (NOLOCK)
			ON ma.wAgentCodeIn = @pAgentCodeIn
		LEFT JOIN #tmpAgentLvl AS tal WITH (NOLOCK)
			ON tal.wLvlAgentCodeIn = sics.wLvlAgentCodeIn
		WHERE
			((sics.wLevel = 0 OR (sics.wLineGrp = ma.wLineGrp AND ISNULL(sics.wLvlAgentCodeIn,'') = '') OR (sics.wLineGrp = ma.wLineGrp AND sics.wLvlAgentCodeIn = tal.wLvlAgentCodeIn))) AND
			sics.wStatus = 'O' AND
			sics.wType != 'MIN_ROLL'
	)
	SELECT 
		c.RowID, 
		c.wCompNo, 
		c.wCageCodeIn, 
		c.wType, 
		c.wLevel, 
		c.wInstantCodeIn, 
		c.wInstantAgentCode_Display,
		c.wInstantAgentName,
		c.wDesc, 
		c.wLineGrp, 
		c.wLvlAgentCodeIn,
		c.wCustomerRID, 
		c.wStatus, 
		c.wUpdBy,
		c.wUpdDt
	FROM cteCardList c where wRowOrder = 1

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl 
END
GO
