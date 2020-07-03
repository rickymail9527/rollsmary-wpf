SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetInstantCommSetGenerate]
	/*
		Generate 即出佣金率SP:
		1. 係轉碼果時做Checking, 果個Agent無就Gen
		2. 可以單獨行, 補Gen用

		@pCreateRec = 'Y' 先會insert table

	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pAgentCodeIn		varchar(14),
	@pLineGrp			NVARCHAR(10),
	@pCurrCode			VARCHAR(3),
	@pChipCode			VARCHAR(10),
	@pPlayType			VARCHAR(10),	
	@pType				VARCHAR(1) = 'I',
	@pCreateRec			VARCHAR(1) = 'N'
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sCommRate_C		NUMERIC(9,6) = 0,
		@sCommRate_S		NUMERIC(9,6) = 0,
		@sCommRate_I		NUMERIC(9,6) = 0,
		@sCommRate_CI		NUMERIC(9,6) = 0,
		@sCommRate_MI		NUMERIC(9,6) = 0,
		@sDrinkRate_C		NUMERIC(9,6) = 0,
		@sDrinkRate_S		NUMERIC(9,6) = 0,
		@sDrinkRate_I		NUMERIC(9,6) = 0,
		@sDrinkRate_CI		NUMERIC(9,6) = 0,
		@sDrinkRate_MI		NUMERIC(9,6) = 0,
		@sHaveMthInstant	VARCHAR(1) = 'N',
		@sHavePoint			VARCHAR(1) = 'N',
		@sXml				XML,
		@sUpdBy				BIGINT,
		@sUpdDt				DATETIME2,
		@pErrCode			INT,
		@pErrMsg			NVARCHAR(200)


	CREATE TABLE #sInstantCommSet (
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wLineGrp			NVARCHAR(10),
		wAgentCodeIn		VARCHAR(14),
		wSettleType			VARCHAR(5),
		wCurrCode			VARCHAR(3),
		wChipCode			VARCHAR(10),
		wPlayType			VARCHAR(10),
		wCommRate_C			NUMERIC(9,6),
		wCommRate_S			NUMERIC(9,6),
		wCommRate_I			NUMERIC(9,6),
		wCommRate_CI		NUMERIC(9,6),
		wCommRate_MI		NUMERIC(9,6),
		wDrinkRate_C		NUMERIC(9,6),
		wDrinkRate_S		NUMERIC(9,6),
		wDrinkRate_I		NUMERIC(9,6),
		wDrinkRate_CI		NUMERIC(9,6),
		wDrinkRate_MI		NUMERIC(9,6),
		wType				VARCHAR(1),
		wStatus				VARCHAR(1),
		wHaveMthInstant		VARCHAR(1),
		wHavePoint			VARCHAR(1),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2
	)


	-- 搵公司預設佣金率, Set個人佣金率用
	SELECT 
		@sCommRate_C = esics.wCommRate_C, 
		@sCommRate_S = esics.wCommRate_S, 
		@sCommRate_I = esics.wCommRate_I, 
		@sCommRate_CI = esics.wCommRate_CI, 
		@sCommRate_MI = esics.wCommRate_MI,

		@sDrinkRate_C = esics.wDrinkRate_C, 
		@sDrinkRate_S = esics.wDrinkRate_S, 
		@sDrinkRate_I = esics.wDrinkRate_I, 
		@sDrinkRate_CI = esics.wDrinkRate_CI, 
		@sDrinkRate_MI = esics.wDrinkRate_MI 
	FROM dbo.eSettleInstantCommSet esics
	WHERE 
		esics.wCompNo = @pCompNo
		AND esics.wCageCodeIn = @pCageCodeIn		
		AND esics.wLineGrp = @pLineGrp
		AND esics.wCurrCode = @pCurrCode
		AND esics.wChipCode = @pChipCode
		AND esics.wPlayType = @pPlayType
		AND esics.wSettleType = @pType
		AND esics.wType = 'D'
		AND esics.wAgentCodeIn = ''
		AND esics.wStatus = 'O'
	

	-- 搵有無實行中的記錄
	INSERT INTO #sInstantCommSet
			( wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
				wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
				wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt )
	SELECT 
		esics.wCompNo, 
		esics.wCageCodeIn, 
		esics.wLineGrp, 
		esics.wAgentCodeIn, 
		esics.wSettleType,
		esics.wCurrCode,
		esics.wChipCode, 
		esics.wPlayType, 
		esics.wCommRate_C, 
		esics.wCommRate_S,
		esics.wCommRate_I,
		esics.wCommRate_CI,
		esics.wCommRate_MI,
		esics.wDrinkRate_C, 
		esics.wDrinkRate_S,
		esics.wDrinkRate_I,
		esics.wDrinkRate_CI,
		esics.wDrinkRate_MI, 
		esics.wType, 
		esics.wStatus,
		esics.wHaveMthInstant,
		esics.wHavePoint,
		esics.wUpdBy, 
		esics.wUpdDt 
	FROM dbo.eSettleInstantCommSet esics
	WHERE 
		esics.wCompNo = @pCompNo
		AND esics.wCageCodeIn = @pCageCodeIn
		AND esics.wLineGrp = @pLineGrp
		AND esics.wAgentCodeIn = @pAgentCodeIn
		AND esics.wCurrCode = @pCurrCode
		AND esics.wChipCode = @pChipCode
		AND esics.wPlayType = @pPlayType
		AND esics.wType = @pType
		AND esics.wSettleType = 'I'
		AND esics.wStatus = 'O'


	IF (SELECT COUNT(sics.wCompNo) FROM #sInstantCommSet sics) > 0 BEGIN
		-- 有相關記錄就唔會insert, 直接完
		GOTO SPReturn
	END
	ELSE 
	BEGIN
		SELECT TOP 1 @sHaveMthInstant = esics.wHaveMthInstant FROM dbo.eSettleInstantCommSet esics
		WHERE 
			esics.wLineGrp = @pLineGrp
			AND esics.wAgentCodeIn = @pAgentCodeIn
			AND esics.wType = 'I'		
			AND esics.wStatus = 'O'

		SELECT TOP 1 @sHavePoint = esics.wHavePoint FROM dbo.eSettleInstantCommSet esics
		WHERE 
			esics.wLineGrp = @pLineGrp
			AND esics.wAgentCodeIn = @pAgentCodeIn
			AND esics.wType = 'MI'		
			AND esics.wStatus = 'O'


		-- 無相關記錄, 準備insert table
		INSERT INTO #sInstantCommSet
				( wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt )
		SELECT
			@pCompNo,
			@pCageCodeIn,
			@pLineGrp,
			@pAgentCodeIn,
			'I',
			@pCurrCode,
			@pChipCode,
			@pPlayType,
			@sCommRate_C,
			@sCommRate_S,
			@sCommRate_I,
			@sCommRate_CI,
			@sCommRate_MI,
			@sDrinkRate_C,
			@sDrinkRate_S,
			@sDrinkRate_I,
			@sDrinkRate_CI,
			@sDrinkRate_MI,
			'I',
			'O',
			@sHaveMthInstant,
			'N',
			1000000000,
			dbo.fnUTC8Now()

		IF (@sHaveMthInstant = 'Y') BEGIN
			SET @sCommRate_C = 0;
			SET @sCommRate_S = 0;
			SET @sCommRate_I = 0;
			SET @sCommRate_CI = 0;
			SET @sCommRate_MI = 0;
			
			SET @sDrinkRate_C = 0;
			SET @sDrinkRate_S = 0;
			SET @sDrinkRate_I = 0;
			SET @sDrinkRate_CI = 0;
			SET @sDrinkRate_MI = 0;	

			SELECT 
				@sCommRate_C = esics.wCommRate_C, 
				@sCommRate_S = esics.wCommRate_S, 
				@sCommRate_I = esics.wCommRate_I, 
				@sCommRate_CI = esics.wCommRate_CI, 
				@sCommRate_MI = esics.wCommRate_MI,

				@sDrinkRate_C = esics.wDrinkRate_C, 
				@sDrinkRate_S = esics.wDrinkRate_S, 
				@sDrinkRate_I = esics.wDrinkRate_I, 
				@sDrinkRate_CI = esics.wDrinkRate_CI, 
				@sDrinkRate_MI = esics.wDrinkRate_MI 
			FROM dbo.eSettleInstantCommSet esics
			WHERE 
				esics.wCompNo = @pCompNo
				AND esics.wCageCodeIn = @pCageCodeIn		
				AND esics.wLineGrp = @pLineGrp
				AND esics.wCurrCode = @pCurrCode
				AND esics.wChipCode = @pChipCode
				AND esics.wPlayType = @pPlayType
				AND esics.wSettleType = 'MI'
				AND esics.wType = 'D'
				AND esics.wAgentCodeIn = ''
				AND esics.wStatus = 'O'

			INSERT INTO #sInstantCommSet
				( wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt )
			SELECT
				@pCompNo,
				@pCageCodeIn,
				@pLineGrp,
				@pAgentCodeIn,
				'MI',
				@pCurrCode,
				@pChipCode,
				@pPlayType,
				@sCommRate_C,
				@sCommRate_S,
				@sCommRate_I,
				@sCommRate_CI,
				@sCommRate_MI,
				@sDrinkRate_C,
				@sDrinkRate_S,
				@sDrinkRate_I,
				@sDrinkRate_CI,
				@sDrinkRate_MI,
				'I',
				'O',
				@sHaveMthInstant,
				@sHavePoint,
				1000000000,
				dbo.fnUTC8Now()
		END

		-- @pCreateRec = 'Y', 確定insert, 行Set sp ...
		IF (@pCreateRec = 'Y') BEGIN
			SELECT @sXml = 
			(SELECT 
				sics.wCompNo, 
				sics.wCageCodeIn, 
				sics.wLineGrp, 
				sics.wAgentCodeIn, 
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
				sics.wUpdDt,
				'I' AS wRecordState
			FROM #sInstantCommSet sics FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetSettleInstantCommSet @pXML = @sXml, -- xml
				@pMainCompNo = 10, -- int
				@pNonceToken = NULL, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			
		END
	END

	
SPReturn:
	SELECT 
		sics.wCompNo, sics.wCageCodeIn, sics.wLineGrp, sics.wAgentCodeIn, sics.wSettleType, sics.wCurrCode,
		sics.wChipCode, sics.wPlayType, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI,
		sics.wCommRate_MI, sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI,
		sics.wDrinkRate_MI, sics.wType, sics.wStatus, sics.wHaveMthInstant, sics.wHavePoint, sics.wUpdBy, sics.wUpdDt 
	FROM #sInstantCommSet sics

	IF OBJECT_ID('tempdb..#sInstantCommSet') IS NOT NULL
		DROP TABLE #sInstantCommSet
END
GO
