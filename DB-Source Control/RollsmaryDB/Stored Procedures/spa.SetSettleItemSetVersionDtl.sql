SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleItemSetVersionDtl] (
	@pXML XML,
	@pMainCompNo INT,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64),
	@pReturnResultSet CHAR(1) = 'N',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------
	DECLARE @sThisTableName VARCHAR(50) = 'eSettleItemSetVersionDtl',
		@sBeginTranCount INT = 0,
		@sDocHandle INT,
		@sRecCount INT = 0,
		@sCurrIndex INT = 1,
		@sRowID BIGINT = 0,
		@sNow DATETIME2 = dbo.fnUTC8Now();

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML;

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wUpdDt
			),
		*
	INTO #sDataSet_SetSettleItemSetVersionDtl
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wSettleItemSetVersionRid BIGINT,
			wCompNo INT,
			wPeriodCodeIn VARCHAR(14),
			wChipCode VARCHAR(10),
			wSettleType VARCHAR(10),
			wType VARCHAR(5),
			wAgentCodeIn VARCHAR(14),
			wCompCodeIn VARCHAR(10),
			wAgentCodeIn01 VARCHAR(14),
			wAgentCodeIn02 VARCHAR(14),
			wAgentCodeIn03 VARCHAR(14),
			wAgentCodeIn04 VARCHAR(14),
			wAgentCodeIn05 VARCHAR(14),
			wAgentCodeIn06 VARCHAR(14),
			wAgentCodeIn07 VARCHAR(14),
			wAgentCodeIn08 VARCHAR(14),
			wAgentCodeIn09 VARCHAR(14),
			wAgentCodeIn10 VARCHAR(14),
			wIntroducerCodeIn01 VARCHAR(14),
			wIntroducerCodeIn02 VARCHAR(14),
			wRollTypeCode VARCHAR(5),
			wCompCommRate NUMERIC(18, 4),
			wCommRate01 NUMERIC(18, 4),
			wCommRate02 NUMERIC(18, 4),
			wCommRate03 NUMERIC(18, 4),
			wCommRate04 NUMERIC(18, 4),
			wCommRate05 NUMERIC(18, 4),
			wCommRate06 NUMERIC(18, 4),
			wCommRate07 NUMERIC(18, 4),
			wCommRate08 NUMERIC(18, 4),
			wCommRate09 NUMERIC(18, 4),
			wCommRate10 NUMERIC(18, 4),
			wIntroCommRate01 NUMERIC(18, 4),
			wIntroCommRate02 NUMERIC(18, 4),
			wCompDrinkRate NUMERIC(18, 4),
			wDrinkRate01 NUMERIC(18, 4),
			wDrinkRate02 NUMERIC(18, 4),
			wDrinkRate03 NUMERIC(18, 4),
			wDrinkRate04 NUMERIC(18, 4),
			wDrinkRate05 NUMERIC(18, 4),
			wDrinkRate06 NUMERIC(18, 4),
			wDrinkRate07 NUMERIC(18, 4),
			wDrinkRate08 NUMERIC(18, 4),
			wDrinkRate09 NUMERIC(18, 4),
			wDrinkRate10 NUMERIC(18, 4),
			wIntroDrinkRate01 NUMERIC(18, 4),
			wIntroDrinkRate02 NUMERIC(18, 4),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wDrinkToCashRate NUMERIC(18, 4),
			wDrinkPeriod INT,
			wDrinkStatus CHAR(1),
			wUpdBy_Drink BIGINT,
			wUpdDt_Drink DATETIME2(7),
			wEffectYearMth VARCHAR(6),
			wExpireYearMth VARCHAR(6),
			wDrinkToCashRate_Share NUMERIC(18, 4),
			wLineGrp NVARCHAR(10),
			wAgentLevel01 INT,
			wAgentLevel02 INT,
			wAgentLevel03 INT,
			wAgentLevel04 INT,
			wAgentLevel05 INT,
			wAgentLevel06 INT,
			wAgentLevel07 INT,
			wAgentLevel08 INT,
			wAgentLevel09 INT,
			wAgentLevel10 INT,
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12, 6),
			wSettleCurrCode VARCHAR(3),
			wRemark NVARCHAR(100),
			wPlayType VARCHAR(10),
			wCageCodeIn VARCHAR(14),
			wRewardsCodeIn01 VARCHAR(14),
			wRewardsCommRate01 NUMERIC(18, 4),
			wRewardsDrinkRate01 NUMERIC(18, 4),
			RecordState VARCHAR(1)
			);

	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF EXISTS (
				SELECT 1
				FROM #sDataSet_SetSettleItemSetVersionDtl
				WHERE RecordState = 'I'
				)
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetSettleItemSetVersionDtl
			SET RowID = 0
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_SetSettleItemSetVersionDtl

			WHILE @sCurrIndex <= @sRecCount
			BEGIN
				IF EXISTS (
						SELECT 1
						FROM #sDataSet_SetSettleItemSetVersionDtl
						WHERE RecordState = 'I'
							AND wRowNum = @sCurrIndex
						)
				BEGIN
					EXEC spa.GetRowId @pMainCompNo,
						@sThisTableName,
						@sRowID OUTPUT

					UPDATE #sDataSet_SetSettleItemSetVersionDtl
					SET RowID = @sRowID
					WHERE wRowNum = @sCurrIndex
				END

				SET @sCurrIndex = @sCurrIndex + 1;
			END

			INSERT INTO [dbo].[eSettleItemSetVersionDtl]
			(
			    RowID,
			    wSettleItemSetVersionRid,
			    wCompNo,
			    wPeriodCodeIn,
			    wChipCode,
			    wSettleType,
			    wType,
			    wAgentCodeIn,
			    wCompCodeIn,
			    wAgentCodeIn01,
			    wAgentCodeIn02,
			    wAgentCodeIn03,
			    wAgentCodeIn04,
			    wAgentCodeIn05,
			    wAgentCodeIn06,
			    wAgentCodeIn07,
			    wAgentCodeIn08,
			    wAgentCodeIn09,
			    wAgentCodeIn10,
			    wIntroducerCodeIn01,
			    wIntroducerCodeIn02,
			    wRollTypeCode,
			    wCompCommRate,
			    wCommRate01,
			    wCommRate02,
			    wCommRate03,
			    wCommRate04,
			    wCommRate05,
			    wCommRate06,
			    wCommRate07,
			    wCommRate08,
			    wCommRate09,
			    wCommRate10,
			    wIntroCommRate01,
			    wIntroCommRate02,
			    wCompDrinkRate,
			    wDrinkRate01,
			    wDrinkRate02,
			    wDrinkRate03,
			    wDrinkRate04,
			    wDrinkRate05,
			    wDrinkRate06,
			    wDrinkRate07,
			    wDrinkRate08,
			    wDrinkRate09,
			    wDrinkRate10,
			    wIntroDrinkRate01,
			    wIntroDrinkRate02,
			    wStatus,
			    wUpdBy,
			    wUpdDt,
			    wDrinkToCashRate,
			    wDrinkPeriod,
			    wDrinkStatus,
			    wUpdBy_Drink,
			    wUpdDt_Drink,
			    wEffectYearMth,
			    wExpireYearMth,
			    wDrinkToCashRate_Share,
			    wLineGrp,
			    wAgentLevel01,
			    wAgentLevel02,
			    wAgentLevel03,
			    wAgentLevel04,
			    wAgentLevel05,
			    wAgentLevel06,
			    wAgentLevel07,
			    wAgentLevel08,
			    wAgentLevel09,
			    wAgentLevel10,
			    wCurrCode,
			    wFxRate,
			    wSettleCurrCode,
			    wRemark,
			    wPlayType,
			    wCageCodeIn,
			    wRewardsCodeIn01,
			    wRewardsCommRate01,
			    wRewardsDrinkRate01
			)
			SELECT RowID,
			    wSettleItemSetVersionRid,
			    wCompNo,
			    wPeriodCodeIn,
			    wChipCode,
			    wSettleType,
			    wType,
			    wAgentCodeIn,
			    wCompCodeIn,
			    wAgentCodeIn01,
			    wAgentCodeIn02,
			    wAgentCodeIn03,
			    wAgentCodeIn04,
			    wAgentCodeIn05,
			    wAgentCodeIn06,
			    wAgentCodeIn07,
			    wAgentCodeIn08,
			    wAgentCodeIn09,
			    wAgentCodeIn10,
			    wIntroducerCodeIn01,
			    wIntroducerCodeIn02,
			    wRollTypeCode,
			    wCompCommRate,
			    wCommRate01,
			    wCommRate02,
			    wCommRate03,
			    wCommRate04,
			    wCommRate05,
			    wCommRate06,
			    wCommRate07,
			    wCommRate08,
			    wCommRate09,
			    wCommRate10,
			    wIntroCommRate01,
			    wIntroCommRate02,
			    wCompDrinkRate,
			    wDrinkRate01,
			    wDrinkRate02,
			    wDrinkRate03,
			    wDrinkRate04,
			    wDrinkRate05,
			    wDrinkRate06,
			    wDrinkRate07,
			    wDrinkRate08,
			    wDrinkRate09,
			    wDrinkRate10,
			    wIntroDrinkRate01,
			    wIntroDrinkRate02,
			    wStatus,
			    wUpdBy,
			    wUpdDt, --這個是跟返Keep Version時候的值，不用@sNow
			    wDrinkToCashRate,
			    wDrinkPeriod,
			    wDrinkStatus,
			    wUpdBy_Drink,
			    wUpdDt_Drink,
			    wEffectYearMth,
			    wExpireYearMth,
			    wDrinkToCashRate_Share,
			    wLineGrp,
			    wAgentLevel01,
			    wAgentLevel02,
			    wAgentLevel03,
			    wAgentLevel04,
			    wAgentLevel05,
			    wAgentLevel06,
			    wAgentLevel07,
			    wAgentLevel08,
			    wAgentLevel09,
			    wAgentLevel10,
			    wCurrCode,
			    wFxRate,
			    wSettleCurrCode,
			    wRemark,
			    wPlayType,
			    wCageCodeIn,
			    wRewardsCodeIn01,
			    wRewardsCommRate01,
			    wRewardsDrinkRate01
			FROM #sDataSet_SetSettleItemSetVersionDtl
			WHERE RecordState = 'I';
		END;

		IF EXISTS (
				SELECT 1
				FROM #sDataSet_SetSettleItemSetVersionDtl
				WHERE RecordState = 'U'
				)
		BEGIN
			UPDATE sisv_d
			SET wSettleItemSetVersionRid = tmp.wSettleItemSetVersionRid,
				wCompNo = tmp.wCompNo,
				wPeriodCodeIn = tmp.wPeriodCodeIn,
				wChipCode = tmp.wChipCode,
				wSettleType = tmp.wSettleType,
				wType = tmp.wType,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wCompCodeIn = tmp.wCompCodeIn,
				wAgentCodeIn01 = tmp.wAgentCodeIn01,
				wAgentCodeIn02 = tmp.wAgentCodeIn02,
				wAgentCodeIn03 = tmp.wAgentCodeIn03,
				wAgentCodeIn04 = tmp.wAgentCodeIn04,
				wAgentCodeIn05 = tmp.wAgentCodeIn05,
				wAgentCodeIn06 = tmp.wAgentCodeIn06,
				wAgentCodeIn07 = tmp.wAgentCodeIn07,
				wAgentCodeIn08 = tmp.wAgentCodeIn08,
				wAgentCodeIn09 = tmp.wAgentCodeIn09,
				wAgentCodeIn10 = tmp.wAgentCodeIn10,
				wIntroducerCodeIn01 = tmp.wIntroducerCodeIn01,
				wIntroducerCodeIn02 = tmp.wIntroducerCodeIn02,
				wRollTypeCode = tmp.wRollTypeCode,
				wCompCommRate = tmp.wCompCommRate,
				wCommRate01 = tmp.wCommRate01,
				wCommRate02 = tmp.wCommRate02,
				wCommRate03 = tmp.wCommRate03,
				wCommRate04 = tmp.wCommRate04,
				wCommRate05 = tmp.wCommRate05,
				wCommRate06 = tmp.wCommRate06,
				wCommRate07 = tmp.wCommRate07,
				wCommRate08 = tmp.wCommRate08,
				wCommRate09 = tmp.wCommRate09,
				wCommRate10 = tmp.wCommRate10,
				wIntroCommRate01 = tmp.wIntroCommRate01,
				wIntroCommRate02 = tmp.wIntroCommRate02,
				wCompDrinkRate = tmp.wCompDrinkRate,
				wDrinkRate01 = tmp.wDrinkRate01,
				wDrinkRate02 = tmp.wDrinkRate02,
				wDrinkRate03 = tmp.wDrinkRate03,
				wDrinkRate04 = tmp.wDrinkRate04,
				wDrinkRate05 = tmp.wDrinkRate05,
				wDrinkRate06 = tmp.wDrinkRate06,
				wDrinkRate07 = tmp.wDrinkRate07,
				wDrinkRate08 = tmp.wDrinkRate08,
				wDrinkRate09 = tmp.wDrinkRate09,
				wDrinkRate10 = tmp.wDrinkRate10,
				wIntroDrinkRate01 = tmp.wIntroDrinkRate01,
				wIntroDrinkRate02 = tmp.wIntroDrinkRate02,
				wStatus = tmp.wStatus,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sNow,
				wDrinkToCashRate = tmp.wDrinkToCashRate,
				wDrinkPeriod = tmp.wDrinkPeriod,
				wDrinkStatus = tmp.wDrinkStatus,
				wUpdBy_Drink = tmp.wUpdBy_Drink,
				wUpdDt_Drink = tmp.wUpdDt_Drink,
				wEffectYearMth = tmp.wEffectYearMth,
				wExpireYearMth = tmp.wExpireYearMth,
				wDrinkToCashRate_Share = tmp.wDrinkToCashRate_Share,
				wLineGrp = tmp.wLineGrp,
				wAgentLevel01 = tmp.wAgentLevel01,
				wAgentLevel02 = tmp.wAgentLevel02,
				wAgentLevel03 = tmp.wAgentLevel03,
				wAgentLevel04 = tmp.wAgentLevel04,
				wAgentLevel05 = tmp.wAgentLevel05,
				wAgentLevel06 = tmp.wAgentLevel06,
				wAgentLevel07 = tmp.wAgentLevel07,
				wAgentLevel08 = tmp.wAgentLevel08,
				wAgentLevel09 = tmp.wAgentLevel09,
				wAgentLevel10 = tmp.wAgentLevel10,
				wCurrCode = tmp.wCurrCode,
				wFxRate = tmp.wFxRate,
				wSettleCurrCode = tmp.wSettleCurrCode,
				wRemark = tmp.wRemark,
				wPlayType = tmp.wPlayType,
				wCageCodeIn = tmp.wCageCodeIn,
				wRewardsCodeIn01 = tmp.wRewardsCodeIn01,
				wRewardsCommRate01 = tmp.wRewardsCommRate01,
				wRewardsDrinkRate01 = tmp.wRewardsDrinkRate01
			FROM [dbo].[eSettleItemSetVersionDtl] sisv_d
			INNER JOIN #sDataSet_SetSettleItemSetVersionDtl tmp
				ON sisv_d.RowID = tmp.RowID
			WHERE tmp.RecordState = 'U';
		END;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

		-- Return RowID List
		IF @pReturnResultSet = 'Y'
		BEGIN
			SELECT RowID
			FROM #sDataSet_SetSettleItemSetVersionDtl;
		END;
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
		SET @sCatchErrorMessage = ERROR_MESSAGE();
		SET @xstate = XACT_STATE();
		SET @sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 70001;
		END;

		SET @pErrMsg = CONCAT (
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
		BEGIN
			IF @xstate <> 0
				ROLLBACK;

			-- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo,
				@pMainCompNo,
				@sProcedureName,
				@pErrMsg,
				@sRtnCodeLog OUTPUT,
				@sErrMessageLog OUTPUT;
		END;
		ELSE
			THROW;
	END CATCH;

	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetSettleItemSetVersionDtl') IS NOT NULL
		DROP TABLE #sDataSet_SetSettleItemSetVersionDtl;
END;
GO
