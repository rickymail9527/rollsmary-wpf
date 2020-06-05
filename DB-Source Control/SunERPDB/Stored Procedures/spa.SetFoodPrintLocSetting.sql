SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFoodPrintLocSetting]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetFoodPrintLocSetting @pJson = N'[{"RowID":"0", 
		"CompNo":10,
		"PrintLocationName":"水吧",
		"PrintType":"PITPAD",
		"PrintLocation":"",
		"UpdBy":10000010124,
		"UpdDT":"2020-04-03 15:40:02.4866667",
		"RecordState":"I"}
		]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sLoopStart INT = 1,
			@sThisTableName VARCHAR(50) = 'FoodPrintLocSetting', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64),
			@sRowID    BIGINT = 0


	CREATE TABLE #sDataSet_FoodPrintLocSetting(
			RowNum INT,			
			RowID  BIGINT,
			CompNo INT,
			PrintLocationName nvarchar(200),
			PrintType varchar(50),
			PrintLocation  varchar(1000),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			RecordState VARCHAR(1) 
	)
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),	
			LastUpdDT DATETIME2(7)
	)
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			LastUpdDT
	)
	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_FoodPrintLocSetting(
			RowNum,
			RowID ,
			CompNo ,
			PrintLocationName,
			PrintType,
			PrintLocation,
			UpdBy ,
			UpdDT ,
			RecordState 
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID ,
				CompNo ,
				PrintLocationName,
				PrintType,
				PrintLocation,
				UpdBy ,
				UpdDT ,
				RecordState 
        FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CompNo INT '$.CompNo',
		PrintLocationName NVARCHAR(200) '$.PrintLocationName',
		PrintType VARCHAR(50) '$.PrintType',
		PrintLocation VARCHAR(1000) '$.PrintLocation',
		UpdBy BIGINT '$.UpdBy',
		UpdDT DATETIME2(7) '$.UpdDT',
		RecordState VARCHAR(1) '$.RecordState'
	)
	
	


    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_FoodPrintLocSetting))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_FoodPrintLocSetting WHERE RowNum = @sLoopStart) = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE #sDataSet_FoodPrintLocSetting SET RowID = @sRowID WHERE RowNum = @sLoopStart
               
					INSERT INTO dbo.FoodPrintLocSetting
					(
					    RowID,
					    CompNo,
					    PrintLocationName,
					    PrintType,
					    PrintLocation,
					    UpdBy,
					    UpdDT
					)				
					SELECT
						@sRowID,
					    CompNo,
					    PrintLocationName,
					    PrintType,
					    PrintLocation,
					    UpdBy,
					    UpdDT
					FROM
						#sDataSet_FoodPrintLocSetting
					WHERE 
						RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_FoodPrintLocSetting where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						fpls
					SET
						fpls.PrintLocationName = tmp.PrintLocationName,
						fpls.PrintType = tmp.PrintType,
						fpls.PrintLocation = tmp.PrintLocation,
						fpls.UpdBy = tmp.UpdBy,
						fpls.UpdDT = @sUpdDt						
					FROM dbo.FoodPrintLocSetting fpls
					INNER JOIN #sDataSet_FoodPrintLocSetting tmp 
						ON tmp.RowID = fpls.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_FoodPrintLocSetting where RowNum = @sLoopStart) = 'D' BEGIN		
				IF (SELECT COUNT(1) FROM dbo.ItemPrintLocation ipl 
				INNER JOIN #sDataSet_FoodPrintLocSetting AS sdsfpls
				on ipl.FoodPrintLocSettingRID = sdsfpls.RowID) > 0
				BEGIN
					SET @pErrCode = 1;
					RAISERROR ('已有菜品使用該打印地點, 不能被刪除', 16, 1);

				END
					DELETE fpls
					FROM dbo.FoodPrintLocSetting fpls
					INNER JOIN #sDataSet_FoodPrintLocSetting tmp 
					ON tmp.RowID = fpls.RowID
					
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID
			FROM #sDataSet_FoodPrintLocSetting
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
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
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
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
	IF OBJECT_ID('tempdb..#sDataSet_FoodPrintLocSetting') IS NOT NULL 
		DROP TABLE #sDataSet_FoodPrintLocSetting
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
