SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessBlackListImport] (
   
 /*
	版面：黑名單管理-黑名單匯入 OP#35169  新增黑名單匯入功能
	2020-04-23 CREATE SP
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
 */
	@pBaseJson NVARCHAR(MAX),
    @pJson		  NVARCHAR(MAX),
    @pMainCompNo INT,
	@pReturnResultSet CHAR(1) = 'N',
    @pErrCode	  INT = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT

	/*

	DECLARE @pBaseJson nvarchar(max),
			@pJson nvarchar(max),
			@pErrCode int ,
			@pErrMsg NVARCHAR(2000) ;
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

		 SELECT  @pBaseJson  = N'{"TestMode": 0,
						"NonceToken": "",
						"LastUpdDT":""
						}';
		SELECT @pJson = N'[{"BlackListName":"丘嘉興",
							"BlackListTransliterate":"",
							"Nationality":"",
							"IDTypeName":"HK",
							"IDNo":"H464649(7)",
							"BlackListType":"DICJ",
							"BlackListCompNo":0,
							"ProhibitEndDate":"2099-12-31",
							"Remark":"測試",
							"UpdBy":11}]';
		EXEC  [spa].[SetProcessBlackListImport] @pBaseJson, @pJson,10,'Y' ,@pErrCode output, @pErrMsg output;
		select @pErrMsg AS ErrMsg

	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	/*
		DECLARE @sResultSet TABLE (
		  RowID  BIGINT
		)     
		SELECT * FROM @sResultSet; RETURN
	*/
	---------end result set--------

	DECLARE @sThisTableName VARCHAR(50) = 'BlackListImport' ,
		@sBeginTranCount INT = 0,
		@sBatchNo		VARCHAR(30),
		@sUpdBy         BIGINT = 0,
		@sInvalidBatchNo INT = 0,
		@sImportOrgData NVARCHAR(MAX),
		@sUpdateJson   NVARCHAR(MAX);

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	----------Base Param------------------------------------
	DECLARE 
		 @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		 @sNonceToken VARCHAR(64) = '',			
		 @sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

	SELECT * 
	INTO #sBaseDataSet_BlackListImport
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7) 
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackListImport ds)
	BEGIN
		SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_BlackListImport ds
		END
		---------- END Base Param------------------------------------
	CREATE TABLE #sDataSet_SetProcessBlackListImport
	(
		RowID BIGINT,
		CrtTimestamp DATETIME2(7),
		UpdBy BIGINT,
		BatchNo VARCHAR(14) ,
		TotalImportData INT,
		TotalClearData  INT,
		ImportOrgData NVARCHAR(MAX),
		ImportData NVARCHAR(MAX),
		ClearData NVARCHAR(MAX)
	);

	CREATE TABLE #sBlackListImportData(
		BlackListName NVARCHAR(50),
		BlackListTransliterate VARCHAR(14) ,
		Nationality VARCHAR(3) ,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200),
		UpdBy BIGINT	
	);

	------------------------------------------
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		INSERT INTO #sBlackListImportData( BlackListName, BlackListTransliterate, Nationality, IDTypeName, IDNo,
			BlackListType, BlackListCompNo, ProhibitEndDate, Remark,UpdBy)
		SELECT  BlackListName, BlackListTransliterate, Nationality, IDTypeName, IDNo,
			BlackListType, BlackListCompNo, ProhibitEndDate, Remark,UpdBy
		FROM    
			OPENJSON(@pJson)		
		WITH (
			BlackListName NVARCHAR(50),BlackListTransliterate VARCHAR(14) ,Nationality VARCHAR(3) ,
			IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,BlackListType VARCHAR(10),BlackListCompNo INT,
			ProhibitEndDate DATE,Remark NVARCHAR(200),UpdBy BIGINT
		); 
		       
		IF NOT EXISTS(SELECT * FROM  #sBlackListImportData)  
		BEGIN
			SET  @pErrCode = 1000;
			SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
			RAISERROR(@pErrMsg,16,1);
		END   

		SELECT TOP 1 @sUpdBy = UpdBy FROM  #sBlackListImportData 

		SELECT  @sImportOrgData = (
			SELECT bid.BlackListName,
				bid.BlackListTransliterate, 
				bid.Nationality, 
				bid.IDTypeName, 
				bid.IDNo,
			    bid.BlackListType, 
				bid.BlackListCompNo, 
				bid.ProhibitEndDate, 
				bid.Remark
			FROM #sBlackListImportData bid FOR JSON PATH 
		)

		--每次匯入，BatchNo + 1 
		EXEC [spa].[GetAutoGenRefNo] 10,'',  '', 'BALCKLIST', @sBatchNo OUTPUT 

		INSERT INTO #sDataSet_SetProcessBlackListImport
		(
	        RowID,
	        CrtTimestamp,
	        UpdBy,
	        BatchNo,
	        TotalImportData,
	        TotalClearData,
	        ImportOrgData,
	        ImportData,
	        ClearData
		)
	   VALUES
	   (   0,                  -- RowID - bigint
	       dbo.fnUTC8Now(),    -- CrtTimestamp - datetime2(7)
	       ISNULL(@sUpdBy,0),  -- UpdBy - bigint
	       @sBatchNo,          -- BatchNo - varchar(14)
	       0,                  -- TotalImportData - int
	       0,                  -- TotalClearData - int
	       @sImportOrgData,    -- ImportOrgData - nvarchar(max)
	       N'',				   -- ImportData - nvarchar(max)
	       N''                 -- ClearData - nvarchar(max)
	       )

		SET @sUpdateJson = (
			SELECT ds.RowID,
				ds.CrtTimestamp,
				ds.UpdBy,
				ds.BatchNo,
				ds.TotalImportData,
				ds.TotalClearData,
				ds.ImportOrgData,
				ds.ImportData,
				ds.ClearData
            FROM #sDataSet_SetProcessBlackListImport ds FOR JSON PATH
		);

		EXEC spa.SetBlackListImport
			 @pBaseJson = @pBaseJson,
			 @pJson =@sUpdateJson,
			 @pMainCompNo = @pMainCompNo,  -- int
			 @pReturnResultSet = @pReturnResultSet ,
			 @pErrCode = @pErrCode OUTPUT, -- int
			 @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

		IF @pErrCode <> 0
		BEGIN
			; THROW 99999, @pErrMsg, 1;
		END;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;

    END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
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

		SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0
 		BEGIN
			IF @xstate <> 0
				ROLLBACK; 
				-- Write Log	
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END;
		ELSE
			THROW;             			
                              
	END CATCH;

    IF OBJECT_ID('tempdb..#sDataSet_SetProcessBlackListImport') IS NOT NULL
	   DROP TABLE #sDataSet_SetProcessBlackListImport;
    IF OBJECT_ID('tempdb..#sBaseDataSet_BlackListImport') IS NOT NULL
	   DROP TABLE #sBaseDataSet_BlackListImport;  
    IF OBJECT_ID('tempdb..#sBlackListImportData') IS NOT NULL
	   DROP TABLE #sBlackListImportData; 

END;





GO