SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControlContactDtl]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditControlContactDtl @pJson = N'[{"RowID":0,
		"ContactRID":80000000010020, 
		"RecType":"A", 
		"RecDate":"2019-08-28",
		"RecStartDate":"2019-08-28",
		"RecRemark":"RemarkRemarkRemarkRemarkRemarkRemark", 
		"UpdBy":1000000333,
		"RecordState":"I"},
		{"RowID":0,
		"ContactRID":80000000010021, 
		"RecType":"A", 
		"RecDate":"2019-08-27",
		"RecStartDate":"2019-08-28",
		"RecRemark":"RemarkRemark22222222", 
		"UpdBy":1000000222,
		"UpdDT":"2019-10-03 15:12:39.1609705",
		"RecordState":"I"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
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
			@sRowID BIGINT = 0,
			@sThisTableName VARCHAR(50) = 'CreditControlContactDtl', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = RollsMary.dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)
	CREATE TABLE #sDataSet_SetCreditControlContactDtl(
			RowNum INT,
			RowID BIGINT,
			ContactRID BIGINT, 
			RecType VARCHAR(20), 
			RecDate DATE,
			RecStartDate DATE,
			RecRemark NVARCHAR(2000), 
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
		INSERT INTO #sDataSet_SetCreditControlContactDtl
		(
		    RowNum,
		    RowID,
		    ContactRID,
		    RecType,
		    RecDate,
		    RecStartDate,
		    RecRemark,
		    UpdBy,
			UpdDT,
		    RecordState
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY ContactRID ),
				RowID,
                ContactRID, 
				RecType, 
				RecDate, 
				RecStartDate,
				RecRemark, 
				UpdBy,
				UpdDT,
				RecordState
		FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID',
		ContactRID BIGINT '$.ContactRID', 
		RecType VARCHAR(20) '$.RecType', 
		RecDate DATE '$.RecDate',
		RecStartDate DATE '$.RecStartDate',
		RecRemark NVARCHAR(2000) '$.RecRemark', 
		UpdBy BIGINT '$.UpdBy',
		UpdDT DATETIME2(7) '$.UpdDT',
		RecordState VARCHAR(1) '$.RecordState'
	)
	
	/*	
		RowID BIGINT,
		ContactRID BIGINT, 
		RecType VARCHAR(20), 
		RecDate DATE, 
		RecRemark NVARCHAR(2000), 
		UpdBy BIGINT, 
		UpdDT DATETIME2(7)
	*/
	
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCreditControlContactDtl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetCreditControlContactDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN
					
					EXEC spa.GetRowID @pMainCompNo,@sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlContactDtl
					(
							RowID,
							ContactRID, 
							RecType, 
							RecDate, 
							RecStartDate,
							RecRemark, 
							UpdBy, 
							UpdDT
					)
					SELECT
						@sRowID,
						ContactRID,
						RecType, 
						RecDate,
						RecStartDate,
						RecRemark,
						UpdBy,
						@sUpdDt AS UpdDT
					FROM
						#sDataSet_SetCreditControlContactDtl
					WHERE 
						RowNum = @sLoopStart
					UPDATE #sDataSet_SetCreditControlContactDtl SET RowID = @sRowID WHERE RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContactDtl where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						cccd
					SET
						RecType = tmp.RecType, 
						RecDate = tmp.RecDate,
						RecStartDate = tmp.RecStartDate,
						RecRemark = tmp.RecRemark,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
						
					FROM dbo.CreditControlContactDtl cccd
					INNER JOIN #sDataSet_SetCreditControlContactDtl tmp 
						ON tmp.ContactRID = cccd.ContactRID
					WHERE tmp.RowNum = @sLoopStart 
					AND tmp.RowID = cccd.RowID
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContactDtl where RowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID, ContactRID
			FROM #sDataSet_SetCreditControlContactDtl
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
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlDtl') IS NOT NULL 
		DROP TABLE #sDataSet_SetCreditControlContactDtl
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END

GO
