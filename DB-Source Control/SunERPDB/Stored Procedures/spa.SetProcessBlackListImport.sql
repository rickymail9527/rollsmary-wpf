SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessBlackListImport] 
(
 /*
	版面：黑名單管理-黑名單匯入 OP#35169  新增黑名單匯入功能
	2020-04-23 CREATE SP
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
	2020-06-08 OP#35169 新增 Show Preview
 */
	@pBaseJson NVARCHAR(MAX),
    @pJson		  NVARCHAR(MAX),
    @pMainCompNo INT,
    @pErrCode	  INT = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT

	/*

	DECLARE @pBaseJson nvarchar(max),
			@pJson nvarchar(max),
			@pErrCode int ,
			@pErrMsg NVARCHAR(2000) ;
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

		 SELECT  @pBaseJson  = N'{"TestMode": 1,
								  "UpdBy":1000001432
						}';
		SELECT @pJson = N'[{
							"BlackListType":"DICJ",
							"BlackListCompNo":0,
							"BlackListName":"丘嘉興",
							"BlackListTransliterate":"",
							"BirthDate":"1979-12-31",
							"IDTypeName":"HK",
							"IDNo":"H464649(7)",
							"ProhibitEndDate":"2099-12-31",
							"Remark":"測試"}]';
		EXEC  [spa].[SetProcessBlackListImport] @pBaseJson, @pJson,10 ,@pErrCode output, @pErrMsg output;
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
		RowID  BIGINT NOT NULL,
		CrtTimestamp DATETIME2(7) NOT NULL,
		UpdByCName NVARCHAR(30),
		BatchNo VARCHAR(14),
		TotalImportData INT,	
		TotalClearData INT,
		BlackListType VARCHAR(10),
		CompCName NVARCHAR(30),
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200),
		ImportType VARCHAR(20)
		)     
		SELECT * FROM @sResultSet; RETURN
	--*/
	---------end result set--------

	DECLARE @sThisTableName VARCHAR(50) = 'BlackListImport' ,
		@sBeginTranCount INT = 0,
		@sBatchNo		VARCHAR(14),
		@sImportOrgData NVARCHAR(MAX),
		@sUpdateJson   NVARCHAR(MAX);

	DECLARE @sTestMode	INT = 0,
		@sUpdBy BIGINT = 0;

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_BlackListImport (
		TestMode INT,
		UpdBy BIGINT,
		ReturnResultSet CHAR(1)
	);	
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
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200)	
	);

----------Base Param------------------------------------
	BEGIN
		INSERT INTO #sBaseDataSet_BlackListImport(TestMode, UpdBy, ReturnResultSet)
			SELECT  TestMode, UpdBy, ReturnResultSet   
				FROM OPENJSON(@pBaseJson) 
				WITH (
				  TestMode	INT,
				  UpdBy BIGINT,
				  ReturnResultSet CHAR(1)
				);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackListImport ds)
		BEGIN
			SELECT  @sTestMode = ISNULL(ds.TestMode, 0),
					@sUpdBy = ISNULL(ds.UpdBy, 0)
				FROM #sBaseDataSet_BlackListImport ds
		END

		INSERT INTO #sBlackListImportData( BlackListType, BlackListCompNo,BlackListName, BlackListTransliterate, BirthDate, IDTypeName, IDNo,
				ProhibitEndDate, Remark)
			SELECT  BlackListType, BlackListCompNo, BlackListName, BlackListTransliterate, BirthDate, IDTypeName, IDNo,
				ProhibitEndDate, Remark
			FROM    
				OPENJSON(@pJson)		
			WITH (
				BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50) ,
				BirthDate DATE ,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,
				ProhibitEndDate DATE,Remark NVARCHAR(200)
			); 
	
	END 

	BEGIN TRY	     
		IF NOT EXISTS(SELECT * FROM  #sBlackListImportData)  
		BEGIN
			SET  @pErrCode = 1000;
			SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
			RAISERROR(@pErrMsg,16,1);
		END   

		SELECT  @sImportOrgData = (
			SELECT bid.BlackListType, 
				bid.BlackListCompNo, 
				bid.BlackListName,
				bid.BlackListTransliterate, 
				bid.BirthDate, 
				bid.IDTypeName, 
				bid.IDNo,
				bid.ProhibitEndDate, 
				bid.Remark
			FROM #sBlackListImportData bid FOR JSON PATH 
		)

		--每次匯入，BatchNo + 1 
		IF @sTestMode = 0 
		BEGIN
			EXEC [spa].[GetAutoGenRefNo] 10,'',  '', 'BALCKLIST', @sBatchNo OUTPUT 
		END 
		ELSE 
		BEGIN 
			SET @sBatchNo = 0;
		END 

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
	       @sUpdBy,  -- UpdBy - bigint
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
			 @pReturnResultSet = 'Y' ,
			 @pErrCode = @pErrCode OUTPUT, -- int
			 @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

		IF @pErrCode <> 0
		BEGIN
			; THROW 99999, @pErrMsg, 1;
		END;
				
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			IF @sTestMode = 1
				ROLLBACK;
		ELSE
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