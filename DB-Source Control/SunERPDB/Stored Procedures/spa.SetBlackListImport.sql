SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetBlackListImport]
    (
	/*
	版面：黑名單管理-黑名單匯入 OP#35169  新增黑名單匯入功能
	2020-04-23 CREATE SP
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
	2020-06-08 OP#35169 新增 Show Preview
	2020-07-06_16:45:31  上次Excel Import的都要Clear, BatchNo IS NULL的也要Clear(只要不手動更新過)
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'Y',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

	DECLARE @sThisTableName VARCHAR(50) = 'BlackListImport' ,
		@sBeginTranCount	INT = 0 ,          
		@sRecCount			INT = 0,
		@sCurrIndex		    INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@sBatchNo		  VARCHAR(14),
		@sTotalClearData  INT =0,
		@sTotalImportData INT =0 ,
		@sImportDataJson NVARCHAR(MAX),
		@sClearDataJson  NVARCHAR(MAX),
		@sUpdate_BlackListJson NVARCHAR(MAX);

 	DECLARE @sTestMode	INT = 0,
		@sUpdBy BIGINT = 0;
       
	SET @sBeginTranCount = @@trancount;

	SELECT  @pErrCode = 0 , @pErrMsg = '';
 
	-------------------Create Table-------------------------------
	CREATE TABLE #sBlackList_ReturnRowID (
		RowID BIGINT
	)

	CREATE TABLE #sData_BlackListImport(
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE ,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200)	
	);

	CREATE TABLE #sResultSet_BlackListImport (
		RowID  BIGINT,
		CrtTimestamp DATETIME2(7),
		UpdBy BIGINT,
		BatchNo VARCHAR(14),
		TotalImportData INT,	
		TotalClearData INT,
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200),
		ImportType VARCHAR(20)     --IMPORT/CLEAR 
		)  
	--------------------Create Table End--------------------   
	----------Base Param------------------------------------
	SELECT * 
	INTO #sBaseDataSet_BlackListImport
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode	INT,
		UpdBy BIGINT,
		ReturnResultSet CHAR(1)
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackListImport ds)
	BEGIN
		SELECT @sTestMode = ISNULL(ds.TestMode, 0),
			@sUpdBy = ISNULL(ds.UpdBy, 0)
		FROM #sBaseDataSet_BlackListImport ds
	END
	---------- END Base Param------------------------------------

	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ),
	*
	INTO #sDataSet_SetBlackListImport
	FROM    
		OPENJSON(@pJson)		
	WITH (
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
	
	--SELECT * FROM #sDataSet_SetBlackListImport

	IF NOT EXISTS(SELECT * FROM  #sDataSet_SetBlackListImport)  
	BEGIN
		SET  @pErrCode = 1000;
		SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
		RAISERROR(@pErrMsg,16,1);
	END 

		       
	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		SELECT TOP 1 @sBatchNo = sbli.BatchNo FROM   #sDataSet_SetBlackListImport sbli

	   --匯入總數
		INSERT INTO #sData_BlackListImport( BlackListType, BlackListCompNo, BlackListName, BlackListTransliterate, BirthDate, 
				IDTypeName, IDNo,ProhibitEndDate, Remark)
		SELECT  BlackListType, BlackListCompNo, BlackListName, BlackListTransliterate, BirthDate, 
				IDTypeName, IDNo, ProhibitEndDate, Remark
		FROM    
			OPENJSON(
						  (
							SELECT ImportOrgData FROM  #sDataSet_SetBlackListImport
						   )
			)		
		WITH (
				BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50) ,
				BirthDate DATE ,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,
				ProhibitEndDate DATE,Remark NVARCHAR(200)
		);

		SELECT  @sTotalImportData = COUNT(*) FROM #sData_BlackListImport	
				
		--2021-06-07 kim
		SET @sTotalClearData = 0
		IF (SELECT TOP 1 BlackListType FROM #sData_BlackListImport) = 'DICJ'
		BEGIN
			--匯入時Clear總數
			SELECT  @sTotalClearData = COUNT(*) 
			FROM SUNERP.dbo.BlackList bl
			WHERE bl.CrtTimestamp = bl.UpdDT 
				AND bl.BlackListType = 'DICJ'
				--AND bl.BlackListType in ('DICJ','COMP','GROUP','EMPLOYEE' )  --2021-06-03 kim
				AND bl.RefRID IS NULL ;

			SELECT @sClearDataJson = (	
				SELECT bl.RowID , bl.CrtTimestamp, bl.BlackListType,bl.BlackListCompNo,bl.BlackListName, bl.BlackListTransliterate,
					bl.BirthDate, bl.IDTypeName, bl.IDNo,  bl.ProhibitEndDate, bl.Remark, bl.RecStatus, bl.UpdBy, bl.UpdDT
				FROM SUNERP.dbo.BlackList bl
				WHERE bl.CrtTimestamp = bl.UpdDT 
					AND bl.BlackListType = 'DICJ' 
					--AND bl.BlackListType in ('DICJ','COMP','GROUP','EMPLOYEE' )
					AND bl.RefRID IS NULL 				
				FOR JSON PATH
				);

			DELETE 
			FROM  dbo.BlackList 
			WHERE CrtTimestamp = UpdDT 
				AND BlackListType = 'DICJ' 
				--AND BlackListType in ('DICJ','COMP','GROUP','EMPLOYEE' )
				AND RefRID IS NULL ;
		END
		
		--insert黑名單的信息 
	    SELECT @sUpdate_BlackListJson = (
			SELECT bid.BlackListType, bid.BlackListCompNo,bid.BlackListName, bid.BlackListTransliterate, bid.BirthDate, 
				bid.IDTypeName, bid.IDNo,bid.ProhibitEndDate, bid.Remark,ds.BatchNo ,'A'  AS RecStatus,
				ds.UpdBy,'' AS Nationality
			FROM #sDataSet_SetBlackListImport ds
			INNER JOIN #sData_BlackListImport bid ON 1=1
			FOR JSON PATH
		) ;

		--SELECT @pBaseJson AS a, @sUpdate_BlackListJson AS b 

		INSERT INTO #sBlackList_ReturnRowID (RowID)
		EXEC  [spa].[SetProcessBlackList] @pBaseJson= @pBaseJson, -- nvarchar(max)
								   @pJson = @sUpdate_BlackListJson, -- nvarchar(max)
								   @pMainCompNo = @pMainCompNo, -- int
								   @pReturnResultSet = 'Y', -- char(1)
								   @pErrCode = @pErrCode OUTPUT, -- int
								   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
        
		SELECT @sImportDataJson =  (
			SELECT bl.RowID , bl.CrtTimestamp, bl.BlackListType,bl.BlackListCompNo, bl.BlackListName, bl.BlackListTransliterate,
				bl.BirthDate, bl.IDTypeName, bl.IDNo,bl.ProhibitEndDate, bl.Remark, bl.RecStatus, bl.UpdBy, bl.UpdDT
			FROM SUNERP.dbo.BlackList bl
			INNER JOIN #sBlackList_ReturnRowID br ON  br.RowID = bl.RowID
			WHERE RefRID IS NULL 
				AND BatchNo IS NOT NULL
			FOR JSON PATH
		);

		SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBlackListImport

		WHILE @sCurrIndex <= @sRecCount 
		BEGIN
			IF EXISTS ( SELECT 1 FROM #sDataSet_SetBlackListImport WHERE RowNum = @sCurrIndex)
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				UPDATE #sDataSet_SetBlackListImport
				SET RowID = @sRowID WHERE RowNum = @sCurrIndex
			END
		SET @sCurrIndex = @sCurrIndex + 1;
		END
		INSERT INTO  dbo.BlackListImport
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
		SELECT ds.RowID, @sNow, ds.UpdBy, ds.BatchNo, @sTotalImportData, @sTotalClearData, ds.ImportOrgData,@sImportDataJson, @sClearDataJson
		FROM  #sDataSet_SetBlackListImport ds

		IF @pReturnResultSet = 'Y'
		BEGIN
			INSERT INTO #sResultSet_BlackListImport( RowID, CrtTimestamp,UpdBy, BatchNo, TotalImportData, TotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,ImportType)
			SELECT RowID, CrtTimestamp,UpdBy, @sBatchNo, @sTotalImportData, @sTotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,'IMPORT'
			FROM    
				OPENJSON(@sImportDataJson)		
			WITH (
				RowID  BIGINT,CrtTimestamp DATETIME2(7),UpdBy BIGINT,BatchNo VARCHAR(14),TotalImportData INT,	
				TotalClearData INT,BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50),
				BirthDate DATE,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,ProhibitEndDate DATE,Remark NVARCHAR(200),ImportType VARCHAR(20) 
				); 

			INSERT INTO #sResultSet_BlackListImport( RowID, CrtTimestamp,UpdBy, BatchNo, TotalImportData, TotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,ImportType)
			SELECT RowID, CrtTimestamp,UpdBy, @sBatchNo, @sTotalImportData, @sTotalClearData,  BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,'CLEAR'
			FROM    
				OPENJSON(@sClearDataJson)		
			WITH (
				RowID  BIGINT,CrtTimestamp DATETIME2(7),UpdBy BIGINT,BatchNo VARCHAR(14),TotalImportData INT,	
				TotalClearData INT,BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50),
				BirthDate DATE,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,ProhibitEndDate DATE,Remark NVARCHAR(200),ImportType VARCHAR(20) 
				 );

			SELECT rbi.RowID, 
				rbi.CrtTimestamp,mu.wCName AS UpdByCName, rbi.BatchNo, rbi.TotalImportData, rbi.TotalClearData, rbi.BlackListType,
				mc.wCName As CompCName, rbi.BlackListName,rbi.BlackListTransliterate,rbi.BirthDate,rbi.IDTypeName,rbi.IDNo,
				rbi.ProhibitEndDate,rbi.Remark,rbi.ImportType
			FROM  #sResultSet_BlackListImport  rbi
			LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = rbi.BlackListCompNo
			LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = rbi.UpdBy
		END 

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
        
	IF OBJECT_ID('tempdb..#sDataSet_SetBlackListImport') IS NOT NULL
		DROP TABLE #sDataSet_SetBlackListImport;
	IF OBJECT_ID('tempdb..#sBaseDataSet_BlackListImport') IS NOT NULL
		 DROP TABLE #sBaseDataSet_BlackListImport;
	IF OBJECT_ID('tempdb..#sBlackList_ReturnRowID') IS NOT NULL
		 DROP TABLE #sBlackList_ReturnRowID;	
	IF OBJECT_ID('tempdb..#sData_BlackListImport') IS NOT NULL
		 DROP TABLE #sData_BlackListImport;	
	IF OBJECT_ID('tempdb..#sResultSet_BlackListImport') IS NOT NULL
		 DROP TABLE #sResultSet_BlackListImport;		 
		 		
END;
GO
