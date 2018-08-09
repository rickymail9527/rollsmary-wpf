SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantCommSetLst]

	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3
		版面:即出佣金管理 Get Data
		--------------------------------------------------------
		Sample:	
		
		EXEC [spq].[GetSettleInstantCommSetLst] 'macau',10,'','','N','D','I','','',''
	*/
	
	@pLocation				AS varchar(50),
	@pCompNo				AS INT,
    @pCageCodeIn			AS varchar(14),	
	@pAgentCodeIn			AS nvarchar(14),
	@pIncludeDownLine		AS varchar(1),
	@pType					AS varchar(1),
	@pSettleType			AS varchar(5),
	@pCurrCode				AS varchar(3),
	@pChipCode				AS varchar(10),
	@pPlayType				AS varchar(10)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	--dbml

  --  DECLARE @rtn TABLE (
		--RowID			BIGINT, 
		--wCompNo			INT, 
		--wCompanyCName	NVARCHAR(30),
		--wCageCodeIn		VARCHAR(14), 
		--wCageCName		NVARCHAR(30),
		--wLineGrp		NVARCHAR(10), 
		--wAgentCodeIn	VARCHAR(14), 
		--wAgentCode_Display NVARCHAR(30),
		--wAgentCName		NVARCHAR(30),
		--wSettleType		VARCHAR(5),
		--wCurrCode		VARCHAR(3), 
		--wChipCode		VARCHAR(10), 
		--wPlayType		VARCHAR(10), 
		--wCommRate_C		NUMERIC(9,4), 
		--wCommRate_S		NUMERIC(9,4), 
		--wCommRate_I		NUMERIC(9,4), 
		--wCommRate_CI	NUMERIC(9,4), 
		--wCommRate_MI	NUMERIC(9,4), 
		--wDrinkRate_C	NUMERIC(9,4),
		--wDrinkRate_S	NUMERIC(9,4),
		--wDrinkRate_I	NUMERIC(9,4),
		--wDrinkRate_CI	NUMERIC(9,4),
		--wDrinkRate_MI	NUMERIC(9,4),
		--wType			VARCHAR(1), 
		--wStatus			VARCHAR(1), 
		--wHaveMthInstant	VARCHAR(1),
		--wHavePoint		VARCHAR(1),
		--wUpdBy			BIGINT, 
		--wUpdByCName		NVARCHAR(30),
		--wUpdDt			DATETIME2
  --  );
  --  SELECT * FROM @rtn;
  --  RETURN;

	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wAgentLevel ASC)

	IF ISNULL(@pAgentCodeIn,'') != ''
	BEGIN
		--------------------------------------------------------------------------------------------------------------------- 
		--Get Agent 
		INSERT INTO #tmpAgentLvl
		SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn
		FROM dbo.mAgentLevel lv
		INNER JOIN dbo.mAgent ag
		ON lv.wAgentCodeIn = ag.wAgentCodeIn
		WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn 
		AND (@pIncludeDownLine = 'Y' OR lv.wAgentCodeIn = @pAgentCodeIn)
		AND lv.wExpireYearMth = ''	
		---------------------------------------------------------------------------------------------------------------------
	END

	DECLARE @sType VARCHAR(2)

	--取得類型
	IF (@pType = 'D' AND ISNULL(@pAgentCodeIn,'') != '')
	BEGIN
		SET @sType = 'D1' --連下線
	END
	ELSE BEGIN
		SET @sType = @pType
	END

	SELECT  
		sics.RowID, 
		sics.wCompNo, 
		c.wCName AS wCompanyCName,
		sics.wCageCodeIn, 
		ca.wCName AS wCageCName,
		sics.wLineGrp,
		sics.wAgentCodeIn, 
		ISNULL(ma.wCName,'') AS wAgentCName,
		ISNULL(ma.wAgentCode_Display,'') AS wAgentCode_Display,
		sics.wSettleType, 
		sics.wCurrCode, 
		sics.wChipCode, 
		sics.wPlayType, 
		sics.wCommRate_C, 
		sics.wCommRate_S, 
		sics.wCommRate_I, 
		sics.wCommRate_CI, 
		sics.wCommRate_MI, 
		sics.wDrinkRate_C, 
		sics.wDrinkRate_S, 
		sics.wDrinkRate_I, 
		sics.wDrinkRate_CI, 
		sics.wDrinkRate_MI, 
		sics.wType, 
		sics.wStatus, 
		sics.wHaveMthInstant, 
		sics.wHavePoint, 
		sics.wUpdBy,
		p.wCName AS wUpdByCName,
		sics.wUpdDt
	FROM dbo.eSettleInstantCommSet AS sics 
	LEFT JOIN #tmpAgentLvl tal
		ON tal.wAgentCodeIn = sics.wAgentCodeIn
	LEFT JOIN dbo.mUsr AS p 
		ON p.RowID = sics.wUpdBy 
	LEFT JOIN dbo.mCompany AS c WITH (NOLOCK) 
		ON c.wCompNo = sics.wCompNo 
	LEFT JOIN dbo.mCage AS ca WITH (NOLOCK)
		ON ca.wCageCodeIn = sics.wCageCodeIn
	LEFT JOIN dbo.mAgent AS ma WITH (NOLOCK)
		ON ma.wAgentCodeIn = sics.wAgentCodeIn
	WHERE
		(ISNULL(@pAgentCodeIn,'') = '' OR (@pIncludeDownLine = 'N' AND sics.wAgentCodeIn = @pAgentCodeIn) OR (@pIncludeDownLine = 'Y' AND ISNULL(tal.wAgentCodeIn,'') != '')) AND
		(@pLocation = c.wLocation) AND
		(@pCompNo = 0 OR @pCompNo = sics.wCompNo) AND
		(@pCageCodeIn = '' OR @pCageCodeIn = sics.wCageCodeIn) AND
		(@pType = '' OR (CASE WHEN sics.wType = 'D' AND sics.wAgentCodeIn != '' THEN 'D1' ELSE sics.wType END = @sType)) AND
		(@pSettleType = sics.wSettleType) AND
		(ISNULL(@pCurrCode,'') = '' OR sics.wCurrCode = @pCurrCode) AND
		(ISNULL(@pChipCode,'') = '' OR sics.wChipCode = @pChipCode) AND
		(@pPlayType IS NULL OR sics.wPlayType = @pPlayType) AND
		sics.wStatus = 'O'
	ORDER BY sics.wType,sics.wAgentCodeIn, sics.wCageCodeIn, sics.wCurrCode, sics.wChipCode, sics.wPlayType

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl 
END
GO
