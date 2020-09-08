SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSettleItemSet_Special]
	/*
		新sp for Generate 特別客戶的佣金設定

		EXEC spa.SetSettleItemSet_Special 
			@pLocationGrp = 'mac01',			
			@pAgentCodeIn = '1000010180',			
			@pCurrCode = 'HKD',
			@pChipCode = '',
			@pPlayType = '',
			@pUpdBy	= 1000000124,
			@pUpdDt = '2018-02-26 16:40:39.803'
	*/

	@pLocationGrp		VARCHAR(15),
	@pAgentCodeIn		VARCHAR(14),
	@pCurrCode			VARCHAR(3),
	@pChipCode			VARCHAR(10),
	@pPlayType			VARCHAR(10),
	@pUpdBy				BIGINT,
	@pUpdDt				DATETIME,
	@pAppRID			BIGINT = NULL,
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;
	--SET FMTONLY OFF;
	DECLARE 
		@sYearMth VARCHAR(6), 
		@sCompNo INT, 
		@sCageCodeIn VARCHAR(14),
		@sBeginTranCount	INT = 0

	SELECT TOP 1 @sCompNo = m.wCompNo, @sCageCodeIn = mc.wCageCodeIn FROM dbo.mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	WHERE 
		m.wLocationGrp = @pLocationGrp

	SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR,CONVERT(DATE, @pUpdDt))) + RIGHT('00'+ CONVERT(VARCHAR(2), DATEPART(MONTH,CONVERT(DATE, @pUpdDt))), 2);

	-- Update Setting
	/*
		--mac01
		ChipCode -- HKD
		CurrCode -- HKD, CNY

		-- kor01
		ChipCode -- HKD
		CurrCode -- HKD

		-- aust01
		ChipCode -- HKD
		CurrCode -- HKD

		-- philip02
		跟RollCombo
	*/
	SET @pChipCode = CASE WHEN @pLocationGrp IN ('mac01', 'kor01', 'aust01') THEN 'HKD' ELSE @pChipCode END;
	SET @pCurrCode = CASE WHEN @pLocationGrp IN ('kor01', 'aust01') THEN 'HKD' ELSE @pCurrCode END;
	SET @pPlayType = ISNULL(@pPlayType,'')

	SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	BEGIN TRY
    -- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		EXEC spa.SetSettleItemSetGenerate 
				@pCompNo = @sCompNo,
				@pCageCodeIn = @sCageCodeIn,
				@pAgentCodeIn = @pAgentCodeIn,
				@pYearMth = @sYearMth,
				@pCurrCode = @pCurrCode,
				@pFxRate = 1,
				@pChipCode = @pChipCode,
				@pPlayType = @pPlayType,
				@pShowType = '',
				@pUpdBy	= @pUpdBy,
				@pUpdDt = @pUpdDt,
				@pAppRID = @pAppRID,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
            
		IF @pErrCode <> 0
		BEGIN
			RAISERROR(@pErrMsg,16,1);
		END	
		ELSE IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
			COMMIT;
        END;
	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @sCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END;
        ELSE
            THROW;
    END CATCH;
END
GO
