SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessGiftDisplayItem]
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pItemJson NVARCHAR(MAX) , 
	  @pTranslationJson NVARCHAR(MAX) , 
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now();

	BEGIN TRY
		SELECT TOP 1 
			@sTestMode = ISNULL(TestMode, 0),
			@sNonceToken = ISNULL(NonceToken, ''),
			@sLastUpdDT = ISNULL(LastUpdDT, dbo.fnUTC8Now())
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		-- main logic
		SET @sBeginTranCount = @@trancount;

		SELECT
			@pErrCode = 0,
			@pErrMsg = '';


	
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN
			CREATE TABLE #tmpGiftDisplayItem_Result (
				RowNum INT IDENTITY(1,1),
				BatchKey BIGINT,
				RowID BIGINT
			)
			INSERT INTO #tmpGiftDisplayItem_Result (RowID, BatchKey)
			EXEC spa.SetGiftDisplayItem  @pBaseJson, @pItemJson, @pMainCompNo, 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
			IF @pErrCode > 0
			BEGIN
				;THROW @pErrCode, @pErrMsg, 1;
			END
			--SELECT * FROM #tmpGiftDisplayItem_Result------------------------------------

			--PRINT @pItemJson-----------------------------------------

			SELECT *
			INTO    #tmpGiftDisplayTranslationItem_Input
			FROM    
				OPENJSON(@pTranslationJson)
			WITH (
				BatchKey BIGINT, RowID BIGINT, GiftDisplayItemRID BIGINT, LanguageCode VARCHAR(10), Content NVARCHAR(500), RecStatus CHAR(1), CrtTimestamp DATETIME2(7), UpdDT DATETIME2(7), UpdBy BIGINT, CrtBy BIGINT, RecordState VARCHAR(1));        

			UPDATE gdtii SET gdtii.GiftDisplayItemRID = gdir.RowID
			FROM #tmpGiftDisplayTranslationItem_Input gdtii
			INNER JOIN #tmpGiftDisplayItem_Result gdir ON gdir.BatchKey = gdtii.BatchKey 
			WHERE gdtii.RecordState = 'I'
	
			--SELECT * FROM #tmpGiftDisplayTranslationItem_Input--------------------------------------------------------------

			SET @pTranslationJson =	(SELECT * FROM #tmpGiftDisplayTranslationItem_Input FOR JSON PATH)
			--PRINT @pTranslationJson
			--SET @pTranslationJson = JSON_MODIFY(@pTranslationJson, '$.GiftDisplayItemRID', @sRowID ) 

			EXEC spa.SetGiftDisplayItemTranslation @pBaseJson,  @pTranslationJson, @pMainCompNo, @pReturnResultSet , @pErrCode OUTPUT, @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				;THROW @pErrCode, @pErrMsg, 1;
			END
		END;
	
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;				 
        END;
    END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
GO
