SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleInstantCommSetProcess]
(
	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3 - 即出佣金管理 (Update)
		更新佣金，將舊Record Terminate (wStatus O -> T) & Insert 新Record
		--------------------------------------------------------
		Sample:
		DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
		SET @xml = CONVERT(XML,N'<DataSet><Record RowID= "601" wCompNo= "10" wCageCodeIn= "1000000001" wLineGrp= "" wAgentCodeIn= "1000010877" wSettleType= "I" wCurrCode= "CNY" wChipCode= "HKD" wPlayType= "" wCommRate_C= "190" 
		wCommRate_S= "0" wCommRate_I= "0" wCommRate_CI= "0" wCommRate_MI= "190" wDrinkRate_C= "0" wDrinkRate_S= "0" wDrinkRate_I= "0" wDrinkRate_CI= "0" wDrinkRate_MI= "0" 
		wType= "I" wStatus= "O" wHaveMthInstant= "Y" wHavePoint= "Y" wUpdBy= "1000000000" wUpdDt="1900-01-01T00:00:00" /></DataSet>')
		EXEC [spa].[SetSettleInstantCommSetProcess] @xml,0,@pErrCode output,@pErrMsg output

		SELECt @pErrCode, @pErrMsg
	*/
	@pXML		    XML,
	@pMainCompNo	INT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sXML					XML,
	    	@sBeginTranCount		INT = 0,
	        @sDocHandle				INT,
			@sCompNo				INT,
			@sCageCodeIn			VARCHAR(14),
			@sLocationGrp			VARCHAR(15),
			@sSettleSetCopyTo		VARCHAR(100),
			@sUpdBy					BIGINT,
			@sUpdDt					DATETIME2(7)


	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--SELECT RowID FROM @sReturnRowID
	--RETURN;

	CREATE TABLE #sInstantCommSet (
	    RowID BIGINT, 
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wLineGrp NVARCHAR(10), 
		wAgentCodeIn VARCHAR(14), 
		wSettleType VARCHAR(5), 
		wCurrCode VARCHAR(3), 
		wChipCode VARCHAR(10), 
		wPlayType VARCHAR(10), 
		wCommRate_C NUMERIC, 
		wCommRate_S NUMERIC, 
		wCommRate_I NUMERIC, 
		wCommRate_CI NUMERIC, 
		wCommRate_MI NUMERIC, 
		wDrinkRate_C NUMERIC, 
		wDrinkRate_S NUMERIC, 
		wDrinkRate_I NUMERIC, 
		wDrinkRate_CI NUMERIC, 
		wDrinkRate_MI NUMERIC, 
		wType VARCHAR(1), 
		wStatus VARCHAR(1), 
		wHaveMthInstant VARCHAR(1), 
		wHavePoint VARCHAR(1), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2,
		wRecordState VARCHAR(1)
	)

	CREATE TABLE #sCompSet (
		wCompNo INT,
		wCageCodeIn	VARCHAR(14)
	)
	        	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	SELECT
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wLineGrp NVARCHAR(10), wAgentCodeIn VARCHAR(14), wSettleType VARCHAR(5), wCurrCode VARCHAR(3), wChipCode VARCHAR(10), 
		wPlayType VARCHAR(10), wCommRate_C NUMERIC, wCommRate_S NUMERIC, wCommRate_I NUMERIC, wCommRate_CI NUMERIC, wCommRate_MI NUMERIC, wDrinkRate_C NUMERIC, wDrinkRate_S NUMERIC, 
		wDrinkRate_I NUMERIC, wDrinkRate_CI NUMERIC, wDrinkRate_MI NUMERIC, wType VARCHAR(1), wStatus VARCHAR(1), wHaveMthInstant VARCHAR(1), wHavePoint VARCHAR(1), wUpdBy BIGINT, 
		wUpdDt DATETIME2, RecordState VARCHAR(1)
	)

	    
	BEGIN TRY	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END	

		UPDATE sds SET sds.RecordState = 'I' FROM #sDataSet sds WHERE sds.RecordState = 'N'
		SELECT TOP 1 @sCompNo = sds.wCompNo, @sCageCodeIn = sds.wCageCodeIn, @sUpdBy = sds.wUpdBy, @sUpdDt = sds.wUpdDt FROM #sDataSet sds
		SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @sCompNo

		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 			
			0 AS RowID, 
			mc.wCompNo, 
			mc2.wCageCodeIn, 
			ds.wLineGrp, 
			ds.wAgentCodeIn, 
			ds.wSettleType, 
			ds.wCurrCode, 
			ds.wChipCode, 
			ds.wPlayType, 
			ds.wCommRate_C, 
			ds.wCommRate_S, 
			ds.wCommRate_I, 
			ds.wCommRate_CI, 
			ds.wCommRate_MI, 
			ds.wDrinkRate_C, 
			ds.wDrinkRate_S, 
			ds.wDrinkRate_I, 
			ds.wDrinkRate_CI,
			ds.wDrinkRate_MI, 
			ds.wType, 
			'O' AS wStatus, 
			ds.wHaveMthInstant,
			ds.wHavePoint,
			ds.wUpdBy, 
			ds.wUpdDt,
			'I' AS wRecordState
		FROM dbo.mCompany mc				
		INNER JOIN dbo.mCage mc2
			ON mc2.wCompNo = mc.wCompNo
		LEFT OUTER JOIN #sDataSet ds
			ON ds.wCompNo = mc2.wCompNo
			AND ds.wCageCodeIn = mc2.wCageCodeIn
		LEFT JOIN dbo.eSettleInstantCommSet esics
			ON esics.wCompNo = mc2.wCompNo
			AND esics.wCageCodeIn = mc2.wCageCodeIn
			AND esics.wChipCode = ds.wChipCode
			AND esics.wCurrCode = ds.wCurrCode
			AND esics.wLineGrp = ds.wLineGrp
			AND esics.wPlayType = ds.wPlayType
			AND esics.wAgentCodeIn = ds.wAgentCodeIn
			AND esics.wSettleType = ds.wSettleType
			AND esics.wType = ds.wType
		WHERE
			mc.wLocationGrp = @sLocationGrp
			AND ds.wType IN ('I', 'D')
			AND ds.wSettleType = 'I'
			AND esics.RowID IS NULL

		-- Terminate 現時open既Setting, 重新開1條, Keep History
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			ds.RowID,
			ds.wCompNo, 
			ds.wCageCodeIn, 
			ds.wLineGrp, 
			ds.wAgentCodeIn, 
			ds.wSettleType, 
			ds.wCurrCode, 
			ds.wChipCode, 
			ds.wPlayType, 
			ds.wCommRate_C, 
			ds.wCommRate_S, 
			ds.wCommRate_I, 
			ds.wCommRate_CI, 
			ds.wCommRate_MI, 
			ds.wDrinkRate_C, 
			ds.wDrinkRate_S, 
			ds.wDrinkRate_I, 
			ds.wDrinkRate_CI,
			ds.wDrinkRate_MI, 
			ds.wType, 
			'T' AS wStatus, 
			ds.wHaveMthInstant,
			ds.wHavePoint,
			ds.wUpdBy, 
			ds.wUpdDt, 
			'U' AS wRecordState
		FROM #sDataSet ds
		WHERE 
			ds.RecordState = 'U'

		-- New Update Record
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			0 AS RowID,
			ds.wCompNo, 
			ds.wCageCodeIn, 
			ds.wLineGrp, 
			ds.wAgentCodeIn, 
			ds.wSettleType, 
			ds.wCurrCode, 
			ds.wChipCode, 
			ds.wPlayType, 
			ds.wCommRate_C, 
			ds.wCommRate_S, 
			ds.wCommRate_I, 
			ds.wCommRate_CI, 
			ds.wCommRate_MI, 
			ds.wDrinkRate_C, 
			ds.wDrinkRate_S, 
			ds.wDrinkRate_I, 
			ds.wDrinkRate_CI,
			ds.wDrinkRate_MI, 
			ds.wType, 
			'O' AS wStatus, 
			ds.wHaveMthInstant,
			ds.wHavePoint,
			ds.wUpdBy, 
			ds.wUpdDt, 
			'I' AS wRecordState
		FROM #sDataSet ds
		WHERE 
			ds.RecordState = 'U'
				
		-- Check現時修改的場館是否Copy Setting場館
		SELECT TOP 1 
			@sSettleSetCopyTo = wSettleSetCopyTo
		FROM mCompanyLineGrp mclg
		WHERE mclg.wLineGrp = ''
			AND mclg.wCompNo = @sCompNo
			AND mclg.wExpireYearMth = ''

		-- 如果係Copy既場館, 就落Temp Table做insert
		IF (@sSettleSetCopyTo <> '') BEGIN
			INSERT INTO #sCompSet ( wCompNo, wCageCodeIn )
			SELECT item, mc.wCageCodeIn
			FROM dbo.fnSplit(@sSettleSetCopyTo, ',')
			INNER JOIN dbo.mCage mc
				ON mc.wCompNo = item

			INSERT INTO #sCompSet ( wCompNo, wCageCodeIn )
			SELECT @sCompNo, @sCageCodeIn


			INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
			SELECT 
				esics.RowID, 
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
				'T' AS wStatus, 
				esics.wHaveMthInstant, 
				esics.wHavePoint,
				@sUpdBy AS wUpdBy, 
				@sUpdDt AS wUpdDt,
				'U' AS wRecordState
			FROM dbo.eSettleInstantCommSet esics
			INNER JOIN #sCompSet scs
				ON scs.wCompNo = esics.wCompNo
			INNER JOIN #sDataSet sds
				ON sds.wAgentCodeIn = esics.wAgentCodeIn
				AND sds.wChipCode = esics.wChipCode
				AND sds.wCurrCode = esics.wCurrCode
				AND sds.wPlayType = esics.wPlayType
				AND sds.wLineGrp = esics.wLineGrp
				AND sds.wSettleType = esics.wSettleType
				AND sds.wType = esics.wType
			WHERE
				sds.RowID <> esics.RowID
				AND esics.wStatus = 'O'

					
			INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
			SELECT 
				0 AS RowID, 
				scs.wCompNo, 
				scs.wCageCodeIn, 
				sds.wLineGrp, 
				sds.wAgentCodeIn, 
				sds.wSettleType,
				sds.wCurrCode, 
				sds.wChipCode, 
				sds.wPlayType, 
				sds.wCommRate_C, 
				sds.wCommRate_S, 
				sds.wCommRate_I,
				sds.wCommRate_CI, 
				sds.wCommRate_MI, 
				sds.wDrinkRate_C, 
				sds.wDrinkRate_S, 
				sds.wDrinkRate_I,
				sds.wDrinkRate_CI, 
				sds.wDrinkRate_MI, 
				sds.wType, 
				'O' AS wStatus, 
				sds.wHaveMthInstant, 
				sds.wHavePoint,
				@sUpdBy AS wUpdBy, 
				@sUpdDt AS wUpdDt,
				'I' AS wRecordState
			FROM #sCompSet scs, #sDataSet sds
			WHERE 
				scs.wCompNo <> sds.wCompNo
				AND scs.wCageCodeIn <> sds.wCageCodeIn
				
			END
	
		-- Update Agent Related Record while wHaveMthInstant OR wHavePoint Changed
		-- 如果揀左永久即出月結佣, update返其他同Agent既record
		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHaveMthInstant = 'Y'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			0 AS RowID, 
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
			'O' AS wStatus, 
			'Y' AS wHaveMthInstant, 
			esics.wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'I' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wHaveMthInstant <> 'Y'
			AND sics.RowID IS NULL

		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHaveMthInstant = 'Y'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			esics.RowID, 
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
			'T' AS wStatus, 
			esics.wHaveMthInstant, 
			esics.wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'U' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wHaveMthInstant <> 'Y'
			AND sics.RowID IS NULL

		-- 如果唔揀左永久即出月結佣, update返其他同Agent既record
		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHaveMthInstant = 'N'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			0 AS RowID, 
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
			'O' AS wStatus, 
			'N' AS wHaveMthInstant, 
			esics.wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'I' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wHaveMthInstant = 'Y'
			AND sics.RowID IS NULL

		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHaveMthInstant = 'N'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			esics.RowID, 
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
			'T' AS wStatus, 
			esics.wHaveMthInstant, 
			esics.wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'U' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wHaveMthInstant = 'Y'
			AND sics.RowID IS NULL

		-- 自動產生MI data
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			0 AS RowID, 
			ds.wCompNo, 
			ds.wCageCodeIn, 
			ds.wLineGrp, 
			ds.wAgentCodeIn, 
			'MI' AS wSettleType, 
			ds.wCurrCode, 
			ds.wChipCode, 
			ds.wPlayType, 
			ISNULL(dmi.wCommRate_C,0),
			ISNULL(dmi.wCommRate_S,0), 
			ISNULL(dmi.wCommRate_I,0), 
			ISNULL(dmi.wCommRate_CI,0), 
			ISNULL(dmi.wCommRate_MI,0), 
			ISNULL(dmi.wDrinkRate_C,0),
			ISNULL(dmi.wDrinkRate_S,0),
			ISNULL(dmi.wDrinkRate_I,0),
			ISNULL(dmi.wDrinkRate_CI,0),
			ISNULL(dmi.wDrinkRate_MI,0),
			ds.wType, 
			'O' AS wStatus, 
			ds.wHaveMthInstant,
			ds.wHavePoint,
			ds.wUpdBy, 
			ds.wUpdDt,
			'I' AS wRecordState
		FROM #sInstantCommSet ds
		LEFT JOIN eSettleInstantCommSet mi ON
							mi.wAgentCodeIn = ds.wAgentCodeIn
							AND mi.wCompNo = ds.wCompNo
							AND mi.wCageCodeIn = ds.wCageCodeIn
							AND mi.wCurrCode =  ds.wCurrCode
							AND mi.wChipCode = ds.wChipCode
							AND mi.wPlayType = ds.wPlayType
							AND mi.wSettleType = 'MI'
							AND mi.wType = ds.wType
							AND mi.wStatus = 'O'
		LEFT JOIN eSettleInstantCommSet dmi ON
							dmi.wCompNo = ds.wCompNo
							AND dmi.wCageCodeIn = ds.wCageCodeIn
							AND dmi.wCurrCode =  ds.wCurrCode
							AND dmi.wChipCode = ds.wChipCode
							AND dmi.wPlayType = ds.wPlayType
							AND dmi.wAgentCodeIn = ''
							AND dmi.wLineGrp = ''
							AND dmi.wSettleType = 'MI'
							AND dmi.wType = 'D'
							AND dmi.wStatus = 'O'
		WHERE 
			ds.RowID = 0
			AND mi.RowID IS NULL
			AND ds.wHaveMthInstant = 'Y'

		-- 如果揀左永久即出月結佣, update返其他同Agent既record
		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHavePoint = 'Y'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			0 AS RowID, 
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
			'O' AS wStatus, 
			esics.wHaveMthInstant, 
			'Y' AS wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'I' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wType = 'MI'
			AND esics.wHavePoint <> 'Y'
			AND sics.RowID IS NULL

		;WITH cteMthEndAgent AS (
			SELECT DISTINCT sds.wAgentCodeIn FROM #sDataSet sds
			WHERE sds.wHavePoint = 'Y'
		)
		INSERT INTO #sInstantCommSet
				( RowID, wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C,
					wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I,
					wDrinkRate_CI, wDrinkRate_MI, wType, wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt, wRecordState )
		SELECT 
			esics.RowID, 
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
			'T' AS wStatus, 
			esics.wHaveMthInstant, 
			esics.wHavePoint,
			@sUpdBy AS wUpdBy, 
			@sUpdDt AS wUpdDt,
			'I' AS wRecordState
		FROM dbo.eSettleInstantCommSet esics
		INNER JOIN cteMthEndAgent cm
			ON cm.wAgentCodeIn = esics.wAgentCodeIn
		LEFT JOIN #sInstantCommSet sics
			ON sics.RowID = esics.RowID
		WHERE 
			esics.wStatus = 'O'
			AND esics.wType = 'MI'
			AND esics.wHavePoint <> 'Y'
			AND sics.RowID IS NULL


		--SELECT * FROM #sInstantCommSet ORDER BY RowID

		SET @sXML = (
			SELECT
				RowID, 
				wCompNo, 
				wCageCodeIn, 
				wLineGrp, 
				wAgentCodeIn, 
				wSettleType, 
				wCurrCode, 
				wChipCode, 
				wPlayType, 
				wCommRate_C, 
				wCommRate_S, 
				wCommRate_I, 
				wCommRate_CI, 
				wCommRate_MI, 
				wDrinkRate_C, 
				wDrinkRate_S, 
				wDrinkRate_I, 
				wDrinkRate_CI,
				wDrinkRate_MI, 
				wType, 
				wStatus, 
				wHaveMthInstant,
				wHavePoint,
				wUpdBy, 
				wUpdDt,
				wRecordState
			FROM #sInstantCommSet
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		EXEC [spa].[SetSettleInstantCommSet] @sXML, 0,'', @pErrCode OUTPUT, @pErrMsg OUTPUT

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sInstantCommSet') IS NOT NULL
		DROP TABLE #sInstantCommSet

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet

	IF OBJECT_ID('tempdb..#sCompSet') IS NOT NULL
		DROP TABLE #sCompSet
END
GO
