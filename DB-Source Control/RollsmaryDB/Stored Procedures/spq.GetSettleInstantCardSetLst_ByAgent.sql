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

	@pAgentCodeIn			VARCHAR(14) = '',
	@pLocationGrp			VARCHAR(15) = '',
	@pSettleType			VARCHAR(10) = ''
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	/* dbml
	DECLARE @rtn TABLE (
		RowID BIGINT, 
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wType VARCHAR(20), 
		wLevel INT, 
		wInstantCodeIn VARCHAR(14), 
		wInstantAgentCode_Display NVARCHAR(30),
		wInstantAgentName	NVARCHAR(30),
		wDesc NVARCHAR(300), 
		wLineGrp NVARCHAR(10), 
		wLvlAgentCodeIn VARCHAR(14), 
		wCustomerRID BIGINT, 
		wValue VARCHAR(100),
		wStatus VARCHAR(1), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2
	);
	SELECT * FROM @rtn;
	RETURN;
	--*/

	CREATE TABLE #sInstantSetLst (
		RowID BIGINT, 
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wType VARCHAR(20), 
		wLevel INT, 
		wInstantCodeIn VARCHAR(14), 
		wInstantAgentCode_Display NVARCHAR(30),
		wInstantAgentName	NVARCHAR(30),
		wDesc NVARCHAR(300), 
		wLineGrp NVARCHAR(10), 
		wLvlAgentCodeIn VARCHAR(14), 
		wCustomerRID BIGINT, 
		wValue VARCHAR(100),
		wStatus VARCHAR(1), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2
	);

	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wLvlAgentCodeIn ASC)

	IF ISNULL(@pSettleType, '') IN ('', 'I', 'MI')
	BEGIN
		DECLARE 
			@sMthInstantCount	INT = 0,
			@sHavePointCount	INT = 0

		--------------------------------------------------------------------------------------------------------------------- 
		--Get Upper Level Agent 
		INSERT INTO #tmpAgentLvl ( wAgentCodeIn, wLvlAgentCodeIn )		
		SELECT lv.wAgentCodeIn, lv.wLvlAgentCodeIn
		FROM dbo.mAgentLevel lv
		INNER JOIN dbo.mAgent ag
		ON lv.wAgentCodeIn = ag.wAgentCodeIn
		WHERE lv.wAgentCodeIn = @pAgentCodeIn
		AND lv.wExpireYearMth = ''
		GROUP BY lv.wAgentCodeIn, lv.wLvlAgentCodeIn

		---------------------------------------------------------------------------------------------------------------------
		-- 拎其他卡既Setting
		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
		SELECT 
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
		INNER JOIN dbo.mAgent ia
			ON ia.wAgentCodeIn = sics.wInstantCodeIn		
		WHERE			
			sics.wStatus = 'O' 
			AND	sics.wType IN ('BFEXP_CARD', 'BPLAY_CARD', 'EXP_CARD2')

		-- 拎Agent相關既上線即出卡
		;WITH cteCardList AS (
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY sics.wType ORDER BY sics.wLevel DESC, sics.wValue desc, sics.wUpdDt DESC) AS wRowOrder, 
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
			INNER JOIN dbo.mAgent ia
				ON ia.wAgentCodeIn = sics.wInstantCodeIn
			INNER JOIN dbo.mAgent AS ma WITH (NOLOCK)
				ON ma.wAgentCodeIn = @pAgentCodeIn
			LEFT JOIN #tmpAgentLvl AS tal WITH (NOLOCK)
				ON tal.wLvlAgentCodeIn = sics.wLvlAgentCodeIn
			WHERE
				(((sics.wLineGrp = ma.wLineGrp AND ISNULL(sics.wLvlAgentCodeIn,'') = '') OR (sics.wLineGrp = ma.wLineGrp AND sics.wLvlAgentCodeIn = tal.wLvlAgentCodeIn))) 
				AND	sics.wStatus = 'O' 
				AND	sics.wType IN ('INST_CARD')
				AND (sics.wValue = @pLocationGrp OR sics.wValue = '')
		)
		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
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
			c.wValue, 
			c.wStatus, 
			c.wUpdBy,
			c.wUpdDt
		FROM cteCardList c where wRowOrder = 1

		-- 如果拎唔到即出卡的話, 拎返公司預設即出卡 (ZZ 202)
		IF (SELECT COUNT(1) FROM #sInstantSetLst sisl WHERE sisl.wType = 'INST_CARD') = 0
		BEGIN
			INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
			SELECT 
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
			INNER JOIN dbo.mAgent ia
				ON ia.wAgentCodeIn = sics.wInstantCodeIn		
			WHERE
				sics.wStatus = 'O' 
				AND	sics.wType IN ('INST_CARD')
				AND sics.wLineGrp = ''
				AND sics.wLvlAgentCodeIn = ''
		END

		---------------------------------------------------------------------------------------------------------------------
		-- 拎其他Setting
		SELECT @sMthInstantCount = COUNT(*)
		FROM dbo.eSettleInstantCommSet esics
		WHERE esics.wType = 'I'
		AND esics.wStatus = 'O'
		AND esics.wAgentCodeIn = @pAgentCodeIn
		AND esics.wHaveMthInstant = 'Y'

		SELECT @sHavePointCount = COUNT(*)
		FROM dbo.eSettleInstantCommSet esics
		WHERE esics.wType = 'I'
		AND esics.wStatus = 'O'
		AND esics.wAgentCodeIn = @pAgentCodeIn
		AND esics.wHavePoint = 'Y'

		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
		SELECT 
			0 AS RowID, 
			0 AS wCompNo, 
			'' AS wCageCodeIn,
			'MTH_INSTANT',
			0 AS wLevel,
			'' AS wInstantCodeIn,
			'' AS wInstantAgentCode_Display,
			'' AS wInstantAgentName,
			N'是否開月結即出' AS wDesc,
			'' AS wLineGrp,
			'' AS wLvlAgentCodeIn,
			0 AS wCustomerRID,
			CASE WHEN @sMthInstantCount > 0 THEN 'Y' ELSE 'N' END AS wValue,
			'O' AS wStatus,
			1000000000 AS wUpdBy,
			dbo.fnUTC8Now() AS wUpdDt


		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
		SELECT 
			0 AS RowID, 
			0 AS wCompNo, 
			'' AS wCageCodeIn,
			'HAVE_POINT',
			0 AS wLevel,
			'' AS wInstantCodeIn,
			'' AS wInstantAgentCode_Display,
			'' AS wInstantAgentName,
			N'是否開有積分' AS wDesc,
			'' AS wLineGrp,
			'' AS wLvlAgentCodeIn,
			0 AS wCustomerRID,
			CASE WHEN @sHavePointCount > 0 THEN 'Y' ELSE 'N' END AS wValue,
			'O' AS wStatus,
			1000000000 AS wUpdBy,
			dbo.fnUTC8Now() AS wUpdDt

		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
		SELECT
			0 AS RowID, 
			0 AS wCompNo, 
			'' AS wCageCodeIn,
			'HAVE_PROGRAM',
			0 AS wLevel,
			'' AS wInstantCodeIn,
			'' AS wInstantAgentCode_Display,
			'' AS wInstantAgentName,
			N'是否有PROGRAM' AS wDesc,
			'' AS wLineGrp,
			'' AS wLvlAgentCodeIn,
			0 AS wCustomerRID,
			CASE WHEN COUNT(pc.RowID) > 0 THEN 'Y' ELSE 'N' END AS wValue,
			'O' AS wStatus,
			1000000000 AS wUpdBy,
			dbo.fnUTC8Now() AS wUpdDt
		FROM SUNERP.dbo.ProgramCentre pc
		WHERE 
			pc.AgentCodeIn = @pAgentCodeIn
			AND pc.RecStatus IN ('A', 'S')
	END
	ELSE IF ISNULL(@pSettleType, '') = 'RI'
	BEGIN
		-- 拎其他卡既Setting
		INSERT INTO #sInstantSetLst
				( RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName,
					wDesc, wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt )
		SELECT 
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
		INNER JOIN dbo.mAgent ia
			ON ia.wAgentCodeIn = sics.wInstantCodeIn		
		WHERE			
			sics.wStatus = 'O' 
			AND	sics.wType IN ('BFEXP_CARD', 'EXP_CARD2', 'RC_INST_CARD')
	END


	SELECT 
		sisl.RowID, sisl.wCompNo, sisl.wCageCodeIn, sisl.wType, sisl.wLevel, sisl.wInstantCodeIn,
		sisl.wInstantAgentCode_Display, sisl.wInstantAgentName, sisl.wDesc, sisl.wLineGrp, sisl.wLvlAgentCodeIn,
		sisl.wCustomerRID, sisl.wValue, sisl.wStatus, sisl.wUpdBy, sisl.wUpdDt 
	FROM #sInstantSetLst sisl

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl 
	IF object_id('tempdb..#sInstantSetLst') IS NOT NULL
		DROP TABLE #sInstantSetLst 
END
GO
