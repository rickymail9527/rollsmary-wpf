SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_ActionShiftCutProcess] (
	@pMainCompNo	INT,
	@pCageCodeIn	VARCHAR(14),
	@pAdmissionID	BIGINT,
	@pPitDate		DATE,
	@pYearMth		VARCHAR(6),
	@pNonceToken	VARCHAR(64),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [telb].[SCMv3_ActionSetTelebetRolling] @pMainCompNo = 10,             -- int
	                                            @pAdmissionID = 3146,            -- bigint
	                                            @pPitDate = '2018-11-09',     -- date
	                                            @pNonceToken = '',            -- varchar(64)
	                                            @pErrCode = @pErrCode OUTPUT, -- int
	                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg

	--2019-11-12 因為好運來需要生成每日的場面數，為了保證和TelebetTranDailySnapshot同時有數，需要Recal一次，如果好運來場面數直接從TelebetGameHis拿的話，就會出現場面數和TelebetTranDailySnapshot在同一時間不一致的情況
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	-------------------------------------------------------
	DECLARE 
		@sBeginTranCount INT = 0,
		@sRollTranRid BIGINT = 0,
		@sTelbTranVer INT, --1 電投  2好E投， 只有好E投才需要Step 3 &  Step 4, 因爲電投在開數時已經開成
		@sRatio NUMERIC(18, 4)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		SELECT @sTelbTranVer = tt.TelbTranVer, @sRatio = tt.Ratio FROM SUNERP.dbo.TelebetTran tt WHERE tt.AdmissionID = @pAdmissionID;

		BEGIN --計算TelebetTranDailySnapshot, TelebetTranDailySettlement
			EXEC SUNERP.spa.RecalTelebetTranDailySettlement @pPitDate, @pCageCodeIn, @pAdmissionID, @pMainCompNo, 0, 'N', @pNonceToken, @pErrCode, @pErrMsg
			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END

			--2019-11-12 因為好運來需要生成每日的場面數，為了保證和TelebetTranDailySnapshot同時有數，需要Recal一次，如果好運來場面數直接從TelebetGameHis拿的話，就會出現場面數和TelebetTranDailySnapshot在同一時間不一致的情況
			EXEC SUNERP.spa.RecalTelebetTranDailySnapshot @pPitDate, @pCageCodeIn, @pAdmissionID, @pMainCompNo, 0, @pNonceToken, @pErrCode, @pErrMsg
			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END
		END

		--BEGIN --轉碼交收, 生成轉碼
		--	EXEC telb.SCMv3_ActionSetTelebetRolling @pMainCompNo = @pMainCompNo,              -- int
		--	                                        @pAdmissionID = @pAdmissionID,             -- bigint
		--	                                        @pPitDate = @pPitDate,      -- date
		--	                                        @pRtnTable = 'N',               -- char(1)
		--	                                        @pNonceToken = '',             -- varchar(64)
		--	                                        @pRollTranRid = @sRollTranRid OUTPUT,             -- bigint
		--	                                        @pErrCode = @pErrCode OUTPUT, -- int
		--	                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		--	IF ISNULL(@pErrMsg,'') <> ''
		--	BEGIN
		--		RAISERROR(@pErrMsg, 11, 1);
		--	END
		--END

		--BEGIN -- 
		--	IF (
		--		ISNULL(@sRollTranRid,0) = 0
		--		AND 
		--		EXISTS (
		--			SELECT 1
		--			FROM SUNERP.dbo.TelebetGameHist tgh
		--			WHERE tgh.AdmissionID = @pAdmissionID
		--				AND tgh.PitDate = @pPitDate
		--				AND tgh.CompNo = @pMainCompNo
		--				AND tgh.CageCodeIn = @pCageCodeIn
		--				AND tgh.TranTypeCd = 'BH'
		--			)
		--		)
		--	BEGIN
		--		EXEC telb.SCMv3_ActionGenRollTranForPit @pMainCompNo = @pMainCompNo,                     -- int
		--												@pAdmissionID = @pAdmissionID,                    -- bigint
		--												@pPitDate = @pPitDate,             -- date
		--												@pNonceToken = '',                    -- varchar(64)
		--												@pRollTranRid = @sRollTranRid OUTPUT, -- bigint
		--												@pErrCode = @pErrCode OUTPUT,         -- int
		--												@pErrMsg = @pErrMsg OUTPUT            -- nvarchar(200)
		--	END
		--END

		--BEGIN --好E投 生成場面記錄
		--	IF (@sTelbTranVer = 2 AND ISNULL(@sRollTranRid,0) <> 0)
		--	BEGIN
		--		EXEC telb.SCMv3_ActionSetPitTran @pMainCompNo = @pMainCompNo,             -- int
		--										 @pCageCodeIn = @pCageCodeIn,             -- int
		--										 @pAdmissionID = @pAdmissionID,            -- bigint
		--										 @pRollTranRID = @sRollTranRid,            -- bigint
		--										 @pPitDate = @pPitDate,     -- date
		--										 @pNonceToken = '',            -- varchar(64)
		--										 @pErrCode = @pErrCode OUTPUT, -- int
		--										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		--		IF ISNULL(@pErrMsg,'') <> ''
		--		BEGIN
		--			RAISERROR(@pErrMsg, 11, 1);
		--		END
		--	END
			
		--END

		--BEGIN --好E投 如果跳了帳房月份的話, 需要做TelebetTranSettle, eg. 201904 跳 201905
		--	SELECT @pYearMth = IIF(EOMONTH(@pPitDate) = DATEADD(DAY, 1, @pPitDate), CAST(YEAR(DATEADD(DAY, 1, @pPitDate)) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, @pPitDate)) AS VARCHAR(2)), 2), '')
		--	IF (@sTelbTranVer = 2 AND @sRatio > 0 AND @pYearMth <> '')
		--	BEGIN 
		--		EXEC [SUNERP].[apiSet].[SCM_ActionTelebetTranSettle] @pCompNo = @pMainCompNo,                 -- int
		--		                                                     @pAdmissionID = @pAdmissionID,            -- bigint
		--		                                                     @pYearMth = @pYearMth,               -- varchar(6)
		--		                                                     @pRecType = 'MTHCOMM_SETTLE',               -- varchar(30)
		--		                                                     @pErrCode = @pErrCode OUTPUT, -- int
		--		                                                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		--		IF ISNULL(@pErrMsg,'') <> ''
		--		BEGIN
		--			RAISERROR(@pErrMsg, 11, 1);
		--		END

		--	END
		--END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

    END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

END


GO
