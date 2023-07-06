SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_SetFinAppTerms]
(
	/*
		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[FinApp_SetFinAppTerms] @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pJson = N'[{"RowID": 6,"DtlRowID":2,"TermsVer": 2,"RecStatus": "A", "TermType": "APP_LOGIN_MAC","IsConfirm": "N","TermsValue": "Test again 5","LangCode": "zh-TW","UpdBy": 1000000124},
											{"RowID": 6,"DtlRowID":3,"TermsVer": 2,"RecStatus": "A", "TermType": "APP_LOGIN_MAC","IsConfirm": "N","TermsValue": "Test again 4","LangCode": "zh-EN","UpdBy": 1000000124}]',
								@pErrCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT

		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	@pBaseJson	NVARCHAR(MAX) = N'',
    @pJson		NVARCHAR(MAX) = N'',
    @pErrCode	INT = 0 OUTPUT,
    @pErrMsg	NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sTermsVer				INT,
		@sFinAppTerms_Json		NVARCHAR(MAX),
		@sFinAppTermsDtl_Json	NVARCHAR(MAX),
		@sBeginTranCount		INT = 0,
	    @sMainCompNo			INT = 95,
		@sTestMode				INT = 0,     -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	    @sNonceToken			VARCHAR(64) = '',
		@sRowID					BIGINT,
		@sUpdBy					BIGINT,
		@sTermType				VARCHAR(30);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	--DBML
	IF 1 = 0 BEGIN
		SELECT @sRowID AS RowID
	END

	CREATE TABLE #sFinApp_AppTermsTmpData 
	(
		RowID			BIGINT,
		DtlRowID		BIGINT,
		TermsVer		INT,		
		RecStatus		CHAR(1), 
		TermType		VARCHAR(30),
		IsConfirm		CHAR(1),
		TermsValue		NVARCHAR(MAX), 
		LangCode		VARCHAR(10),
		UpdBy			BIGINT	
	); 

	CREATE TABLE #sFinApp_AppTerms
	(
		RowID			BIGINT,
		TermsVer		INT,
		RecStatus		CHAR(1), 
		TermType		VARCHAR(30),
		IsConfirm		CHAR(1),		
		UpdBy			BIGINT	
	); 

	CREATE TABLE #sFinApp_AppTermsDtl
	(
		RowID			BIGINT,
		DtlRowID		BIGINT,
		LangCode		VARCHAR(10),
		TermsValue		NVARCHAR(MAX), 
		UpdBy			BIGINT	
	); 

	INSERT INTO #sFinApp_AppTermsTmpData
	(
	    RowID,
	    DtlRowID,
	    TermsVer,
	    RecStatus,
	    TermType,
	    IsConfirm,
	    TermsValue,
	    LangCode,
	    UpdBy
	)
	SELECT 
		RowID,
        DtlRowID,
        TermsVer,
        RecStatus,
	    TermType,
        IsConfirm,
        TermsValue,
        LangCode,
        UpdBy
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID			BIGINT			'$.RowID', 
		DtlRowID		BIGINT			'$.DtlRowID', 
		TermsVer		INT				'$.TermsVer',
		RecStatus		CHAR(1)			'$.RecStatus', 
		TermType varchar (30) '$.TermType',
		IsConfirm		CHAR(1)			'$.IsConfirm',
		TermsValue		NVARCHAR(MAX)	'$.TermsValue',
		LangCode		VARCHAR(10)		'$.LangCode',
		UpdBy			BIGINT			'$.UpdBy'
	);

	SELECT TOP 1 @sRowID = sfaat.RowID, @sTermType = sfaat.TermType, @sUpdBy = sfaat.UpdBy FROM #sFinApp_AppTermsTmpData sfaat
	-- Get last version
	SELECT @sTermsVer = ISNULL(MAX(fat.TermsVer), 0) FROM dbo.FinAppTerms fat WHERE fat.IsConfirm = 'Y' AND fat.TermType = @sTermType


	INSERT INTO #sFinApp_AppTerms
	(
	    RowID,
	    TermsVer,
	    RecStatus,
		TermType,
	    IsConfirm,
	    UpdBy
	)
	SELECT 
		DISTINCT
		sfaattd.RowID,
        sfaattd.TermsVer,
        sfaattd.RecStatus,
		sfaattd.TermType,
        sfaattd.IsConfirm,
        sfaattd.UpdBy
	FROM #sFinApp_AppTermsTmpData sfaattd


	INSERT INTO #sFinApp_AppTermsDtl
	(
	    RowID,
	    DtlRowID,
	    LangCode,
	    TermsValue,
	    UpdBy
	)
	SELECT 
		sfaattd.DtlRowID,
        sfaattd.RowID,
        sfaattd.LangCode,
        sfaattd.TermsValue,
        sfaattd.UpdBy
	FROM #sFinApp_AppTermsTmpData sfaattd

	

	BEGIN TRY
		--check error
		IF EXISTS(SELECT 1 FROM #sFinApp_AppTermsTmpData 
					WHERE RecStatus <> 'A'
						OR IsConfirm <> 'N'
						OR (RowID = 0 AND TermsVer <> 0)
						OR (RowID <> 0 AND TermsVer = 0))
		BEGIN
			SET @pErrCode = 8022;
			SET @pErrMsg = 'ERR_PARAM_VALUE';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF EXISTS(SELECT 1 FROM #sFinApp_AppTermsTmpData fa
					INNER JOIN dbo.FinAppTerms fat
						ON fat.RowID = fa.RowID
						AND fat.TermType = fa.TermType
					WHERE fat.IsConfirm = 'Y')
		BEGIN
			SET @pErrCode = 8046;
			SET @pErrMsg = 'ERR_TERMS_CONFIRMED';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF EXISTS(SELECT 1 FROM dbo.FinAppTerms fat	WHERE fat.IsConfirm = 'N' AND fat.TermType = @sTermType) AND @sRowID = 0
		BEGIN
			SET @pErrCode = 8048;
			SET @pErrMsg = 'ERR_TERMS_NOT_CONFIRMED';
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @sUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR(@pErrMsg, 16, 1);
		END	
		
		-- set new version
		UPDATE sfaat
		SET sfaat.TermsVer = @sTermsVer + 1
		FROM #sFinApp_AppTerms sfaat
		WHERE sfaat.RowID = 0

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		SET @sFinAppTerms_Json = (
			SELECT 
				sfaat.RowID,
				sfaat.TermsVer,
				sfaat.RecStatus,
				sfaat.TermType,
				sfaat.IsConfirm,
				sfaat.UpdBy,
				CASE WHEN sfaat.RowID = 0 THEN 'I' ELSE 'U' END AS RecordState
			FROM #sFinApp_AppTerms sfaat
			FOR JSON PATH
		)

		EXEC spa.SetFinAppTerms @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                        @pJson = @sFinAppTerms_Json,         -- nvarchar(max)
			                        @pMainCompNo = @sMainCompNo,             -- int
			                        @pIsReturnRID = 'Y',           -- char(1)
			                        @pErrCode = @pErrCode OUTPUT, -- int
			                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END


		SELECT @sRowID = fat.RowID 		
		FROM #sFinApp_AppTerms sfaat
		INNER JOIN dbo.FinAppTerms fat
			ON fat.TermsVer = sfaat.TermsVer
			AND fat.TermType = sfaat.TermType

		
		UPDATE sfaat SET sfaat.RowID = @sRowID
		FROM #sFinApp_AppTerms sfaat

		UPDATE sfaatd SET sfaatd.DtlRowID = @sRowID
		FROM #sFinApp_AppTermsDtl sfaatd

		SET @sFinAppTermsDtl_Json = (
			SELECT 
				sfaatd.RowID,
				sfaatd.DtlRowID AS FinAppTermsRid,
				sfaatd.LangCode,				
				sfaatd.TermsValue,
				sfaatd.UpdBy,
				CASE WHEN sfaatd.RowID = 0 THEN 'I' ELSE 'U' END AS RecordState
			FROM #sFinApp_AppTermsDtl sfaatd
			FOR JSON PATH
		)

		EXEC spa.SetFinAppTermsDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                @pJson = @sFinAppTermsDtl_Json,         -- nvarchar(max)
			                @pMainCompNo = @sMainCompNo,             -- int
			                @pIsReturnRID = 'N',           -- char(1)
			                @pErrCode = @pErrCode OUTPUT, -- int
			                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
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

	IF OBJECT_ID('tempdb..#sFinApp_AppTermsTmpData') IS NOT NULL
		DROP TABLE #sFinApp_AppTermsTmpData;
	IF OBJECT_ID('tempdb..#sFinApp_AppTerms') IS NOT NULL
		DROP TABLE #sFinApp_AppTerms;
	IF OBJECT_ID('tempdb..#sFinApp_AppTermsDtl') IS NOT NULL
		DROP TABLE #sFinApp_AppTermsDtl;

END
GO
