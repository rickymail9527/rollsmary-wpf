SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControlContactRecord]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditControlContactRecord @pJson = N'[{"RowID":0, 
		"ContactRID":80000000010170,
		"Extension":"08534003",
		"ExtensionName":"08534003",
		"Src":"08534003",
		"Dst":"08534000",
		"StartTime":"2019-09-25 13:33:59",
		"Answer":"2019-09-25 13:34:01",
		"EndTime":"2019-09-25 13:34:05",
		"Duration":6,
		"Billsec":4,
		"Disposition":"ANSWERED",
		"RecordFile":"08534000_08534003__20190925133359.ogg",
		"Direct":"INCOMING",
		"RecStatus":"A",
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
			@sRowID	BIGINT,
			@sThisTableName VARCHAR(50) = 'CreditControlContactRecord', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)
	CREATE TABLE #sDataSet_SetCreditControlContactRecord(
			RowNum INT,
			RowID	bigint,
			ContactRID	bigint,
			Extension	varchar(20),
			ExtensionName	varchar(20),
			Src	varchar(20),
			Dst	varchar(20),
			StartTime	datetime2(7),
			Answer	datetime2(7),
			EndTime	datetime2(7),
			Duration	int,
			Billsec	int,
			Disposition	varchar(20),
			RecordFile	varchar(1000),
			Direct varchar(20),
			RecStatus CHAR(1),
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
		INSERT INTO #sDataSet_SetCreditControlContactRecord(
			RowNum,
			RowID,
			ContactRID,
			Extension,
			ExtensionName,
			Src,
			Dst,
			StartTime,
			Answer,
			EndTime,
			Duration,
			Billsec,
			Disposition,
			RecordFile,
			Direct,
			RecStatus,
			RecordState 
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
				ContactRID,
				Extension,
				ExtensionName,
				Src,
				Dst,
				StartTime,
				Answer,
				EndTime,
				Duration,
				Billsec,
				Disposition,
				RecordFile,
				Direct,
				RecStatus,
				RecordState 
        FROM OPENJSON(@pJson) WITH (
			RowID	BIGINT '$.RowID',
			ContactRID	BIGINT '$.ContactRID',
			Extension	varchar(20) '$.Extension',
			ExtensionName	varchar(20) '$.ExtensionName',
			Src	varchar(20) '$.Src',
			Dst	varchar(20) '$.Dst',
			StartTime	datetime2(7) '$.StartTime',
			Answer	datetime2(7) '$.Answer',
			EndTime	datetime2(7) '$.EndTime',
			Duration	int '$.Duration',
			Billsec	int '$.Billsec',
			Disposition	varchar(20) '$.Disposition',
			RecordFile	varchar(1000) '$.RecordFile',
			Direct varchar(20) '$.Direct',
			RecStatus char(1) '$.RecStatus',
			RecordState VARCHAR(1)  '$.RecordState'
	)
	

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCreditControlContactRecord))
			BEGIN
				IF (SELECT RecordState FROM  #sDataSet_SetCreditControlContactRecord WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowID @pMainCompNo,@sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlContactRecord
					(
							RowID,
							ContactRID,
							Extension,
							ExtensionName,
							Src,
							Dst,
							StartTime,
							Answer,
							EndTime,
							Duration,
							Billsec,
							Disposition,
							RecordFile,
							Direct,
							RecStatus
					)
					SELECT
						@sRowID,
						ContactRID,
						Extension,
						ExtensionName,
						Src,
						Dst,
						cast(StartTime AS DATETIME2(7)),
						cast(Answer AS DATETIME2(7)),
						cast(EndTime AS DATETIME2(7)),
						Duration,
						Billsec,
						Disposition,
						RecordFile,
						Direct, 
						'A'
					FROM
						#sDataSet_SetCreditControlContactRecord
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetCreditControlContactRecord SET RowID = @sRowID WHERE RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContactRecord where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						cccr
					SET
						ContactRID = tmp.ContactRID,
						Extension = tmp.Extension,
						ExtensionName = tmp.ExtensionName,
						Src = tmp.Src,
						Dst = tmp.Dst,
						StartTime = cast(tmp.StartTime AS DATETIME2(7)),
						Answer = cast(tmp.Answer AS DATETIME2(7)),
						EndTime = cast(tmp.EndTime AS DATETIME2(7)),
						Duration = tmp.Duration,
						Billsec = tmp.Billsec,
						Disposition = tmp.Disposition,
						RecordFile = tmp.RecordFile,
						Direct = tmp.Direct, 
						RecStatus = tmp.RecStatus
					FROM dbo.CreditControlContactRecord cccr
					INNER JOIN #sDataSet_SetCreditControlContactRecord tmp 
						ON tmp.RowID = cccr.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContactRecord where RowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE
						cccr
					SET RecStatus = 'T'
					FROM dbo.CreditControlContactRecord cccr
					INNER JOIN #sDataSet_SetCreditControlContactRecord tmp 
						ON tmp.RowID = cccr.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID
			FROM #sDataSet_SetCreditControlContactRecord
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
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlContactRecord') IS NOT NULL 
		DROP TABLE #sDataSet_SetCreditControlContactRecord
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
