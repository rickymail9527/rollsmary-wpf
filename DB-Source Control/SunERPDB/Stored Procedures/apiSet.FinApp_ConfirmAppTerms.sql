SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_ConfirmAppTerms]
(
	/*
		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[FinApp_ConfirmAppTerms] @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pRowID = 5,
								@pUpdBy = 36000000010000,
								@pErrCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT

		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	@pBaseJson	NVARCHAR(MAX),--TestMode,NonceToken
    @pRowID		BIGINT,
	@pUpdBy		BIGINT,
    @pErrCode	INT = 0 OUTPUT ,
    @pErrMsg	NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
	        @sMainCompNo		INT = 0,
		    @sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sTestMode			INT = 0,     -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	        @sNonceToken		VARCHAR(64) = '',
			@sBaseJson			NVARCHAR(1000),
			@sConfirmVer		INT = 0,
			@sTeamType			VARCHAR(30);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';
	
	--DBML
	IF 1 = 0 BEGIN
		SELECT 0 AS RowID
	END

	SET @sBaseJson = (
		SELECT 
			@sTestMode AS TestMode,
			@sNonceToken AS NonceToken
	FOR JSON PATH
	);

	BEGIN TRY		
		--check error
		IF ISNULL(@pRowID, 0) = 0 OR ISNULL(@pUpdBy, 0) = 0
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg, 16, 1);
		END	

		IF NOT EXISTS(SELECT 1 FROM dbo.FinAppTerms fat WHERE fat.RowID = @pRowID)
		BEGIN
			SET @pErrCode = 1006;
			SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF (SELECT fat.IsConfirm FROM dbo.FinAppTerms fat WHERE fat.RowID = @pRowID) = 'Y'
		BEGIN
			SET @pErrCode = 8046;
			SET @pErrMsg = 'ERR_TERMS_CONFIRMED';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF (SELECT fat.RecStatus FROM dbo.FinAppTerms fat WHERE fat.RowID = @pRowID) = 'T'
		BEGIN
			SET @pErrCode = 8047;
			SET @pErrMsg = 'ERR_TERMS_INVALID';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR(@pErrMsg, 16, 1);
		END	

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		SELECT @sTeamType = fat.TermType FROM dbo.FinAppTerms fat
		WHERE fat.RowID = @pRowID

		BEGIN
			-- terminate current login
			DECLARE @sFinAppTerms_Json NVARCHAR(MAX);
			SET @sFinAppTerms_Json = (
				SELECT 
					fat.RowID,
					fat.TermsVer,
					CASE WHEN fat.IsConfirm = 'Y' THEN 'T' ELSE fat.RecStatus END AS RecStatus,
					CASE WHEN fat.RowID = @pRowID THEN 'Y' ELSE fat.IsConfirm END AS IsConfirm,
					@pUpdBy AS UpdBy,
					'U' AS RecordState
				FROM dbo.FinAppTerms fat
				WHERE 
					fat.RecStatus = 'A'
					AND fat.TermType = @sTeamType
				FOR JSON PATH
			)

			EXEC spa.SetFinAppTerms @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                        @pJson = @sFinAppTerms_Json,         -- nvarchar(max)
			                        @pMainCompNo = 95,             -- int
			                        @pIsReturnRID = 'Y',           -- char(1)
			                        @pErrCode = @pErrCode OUTPUT, -- int
			                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
		END 

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
	    END

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;;
	 END CATCH
END
GO
