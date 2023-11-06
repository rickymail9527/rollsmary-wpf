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
	2020-07-03_16:39:02 匯入的Field全部轉爲NVARCHAR, 出生日期可以爲N/A，禁止期限可以爲永久等
	2020-07-06_17:45:24 確認時加參數 TotalClearData, ClearDataMaxDateTime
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
							"BlackListTypeName":"DICJ",
							"BlackListCompName":0,
							"BlackListName":"丘嘉興",
							"BlackListTransliterate":"",
							"BirthDateStr":"1979-12-31",
							"IDTypeName":"HK",
							"IDNo":"H464649(7)",
							"ProhibitEndDateStr":"2020-07-30",
							"Remark":"測試"},
							{
							"BlackListTypeName":"DICJ",
							"BlackListCompName":0,
							"BlackListName":"丘嘉興",
							"BlackListTransliterate":"",
							"BirthDateStr":"N/A",
							"IDTypeName":"HK",
							"IDNo":"H464649(7)",
							"ProhibitEndDateStr":"永久",
							"Remark":"測試"},
							{
							"BlackListTypeName":"DICJ",
							"BlackListCompName":0,
							"BlackListName":"丘嘉興",
							"BlackListTransliterate":"N/A",
							"BirthDateStr":"N/A",
							"IDTypeName":"無證",
							"IDNo":"無證",
							"ProhibitEndDateStr":"永久",
							"Remark":"測試"}
							]';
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
		   @pTotalClearData INT = 0,
		   @pClearDataMaxDateTime DATETIME2(7),
		   @sUpdBy BIGINT = 0;

	DECLARE @sDbTotalClearData INT = 0,
		   @sDbClearDataMaxDateTime DATETIME2(7);

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_BlackListImport (
		TestMode INT,
		TotalClearData INT,
		ClearDataMaxDateTime DATETIME2(7),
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
		BlackListTypeName NVARCHAR(10), --默認 轉BlackListType爲 DICJ
		BlackListCompName NVARCHAR(20),--場館， Default 0
		BirthDateStr  NVARCHAR(30),--出生日期， 轉爲BirthDate , ,N/A--->NULL
		ProhibitEndDateStr NVARCHAR(30),--禁止日期， 要轉爲ProhibitEndDate 永久='2099-12-31'
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) , --N/A -->NULL
		BirthDate DATE,
		IDTypeName NVARCHAR(30) , --無證 ->''
		IDNo NVARCHAR(100) , --無證 ->''
		ProhibitEndDate DATE,
		Remark NVARCHAR(200)	
	);

----------Base Param------------------------------------
	BEGIN
		INSERT INTO #sBaseDataSet_BlackListImport(TestMode,TotalClearData,ClearDataMaxDateTime, UpdBy, ReturnResultSet)
			SELECT  TestMode, TotalClearData,ClearDataMaxDateTime, UpdBy, ReturnResultSet   
				FROM OPENJSON(@pBaseJson) 
				WITH (
				  TestMode	INT,
				  TotalClearData INT,
				  ClearDataMaxDateTime DATETIME2(7),
				  UpdBy BIGINT,
				  ReturnResultSet CHAR(1)
				);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackListImport ds)
		BEGIN
			SELECT  @sTestMode = ISNULL(ds.TestMode, 0),
			        @pTotalClearData = ISNULL(ds.TotalClearData,0),
					@pClearDataMaxDateTime = ds.ClearDataMaxDateTime,
					@sUpdBy = ISNULL(ds.UpdBy, 0)
				FROM #sBaseDataSet_BlackListImport ds
		END

		

		INSERT INTO #sBlackListImportData( BlackListTypeName, BlackListCompName,BlackListName, BlackListTransliterate, BirthDateStr, IDTypeName, IDNo,
				ProhibitEndDateStr, Remark)
			SELECT  BlackListTypeName, BlackListCompName, BlackListName, BlackListTransliterate, BirthDateStr, IDTypeName, IDNo,
				ProhibitEndDateStr, Remark
			FROM    
				OPENJSON(@pJson)		
			WITH (
				BlackListTypeName NVARCHAR(10),BlackListCompName NVARCHAR(10),BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50) ,
				BirthDateStr NVARCHAR(30) ,IDTypeName NVARCHAR(30) ,IDNo NVARCHAR(100) ,
				ProhibitEndDateStr NVARCHAR(30),Remark NVARCHAR(200)
			); 
		--2021-06-07 kim
		IF (SELECT TOP 1 BlackListTypeName FROM #sBlackListImportData) = N'DICJ黑名單'
		BEGIN
			SELECT @sDbTotalClearData = COUNT(1)
				FROM dbo.BlackList AS bl 
					WHERE bl.CrtTimestamp = bl.UpdDT 
						AND bl.BlackListType = 'DICJ'  
						--AND bl.BlackListType in ('DICJ','COMP','GROUP','EMPLOYEE') --2021-06-03 kim
						AND bl.RefRID IS NULL ;

			SELECT @sDbClearDataMaxDateTime = max(bl.CrtTimestamp)
				FROM dbo.BlackList AS bl 
					WHERE bl.CrtTimestamp = bl.UpdDT 
						AND bl.BlackListType = 'DICJ' 
						--AND bl.BlackListType in ('DICJ','COMP','GROUP','EMPLOYEE') --2021-06-03 kim
						AND bl.RefRID IS NULL ;
		END 			
	END 

	BEGIN TRY	     
		IF NOT EXISTS(SELECT * FROM  #sBlackListImportData)  
		BEGIN
			SET  @pErrCode = 1000;
			SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
			RAISERROR(@pErrMsg,16,1);
		END  
		
		IF @sTestMode = 0
		BEGIN
			IF ISNULL(@sDbTotalClearData,0) <> ISNULL(@pTotalClearData, 0)
			BEGIN
				SET  @pErrCode = 1002;
				SET  @pErrMsg = CONCAT(N'數據有更新， 請重新上傳, 要清除的數據跟現時的不一致，UI清除數：', @pTotalClearData, ', DB現有:' ,@sDbTotalClearData);
				RAISERROR(@pErrMsg,16,1);
			END

			IF  @sDbClearDataMaxDateTime <> @pClearDataMaxDateTime
			BEGIN
				SET  @pErrCode = 1002;
				SET  @pErrMsg = CONCAT(N'數據有更新， 請重新上傳, 要清除的數據跟現時的不一致，UI：', @sDbClearDataMaxDateTime, ', DB' ,@pClearDataMaxDateTime);
				RAISERROR(@pErrMsg,16,1);
			END
		END

		

		UPDATE sblid
			SET BlackListType = 'DICJ',
			    BlackListCompNo = isnull(a.wCompNo, 0), --2021-06-03 KIM
				--BlackListCompNo = 0,
				BirthDateStr = IIF(BirthDateStr IN('N/A','') , NULL,BirthDateStr),
				ProhibitEndDateStr = IIF(ProhibitEndDateStr IN(N'永久','N/A','','?')  OR ProhibitEndDateStr IS NULL, '2099-12-31', ProhibitEndDateStr),
				BlackListTransliterate = IIF(BlackListTransliterate = N'N/A', '',BlackListTransliterate),
				IDTypeName = IIF(IDTypeName IN( N'無證','N/A'), '', IDTypeName),
				IDNo = IIF(IDNo IN( N'無證','N/A'), '', IDNo),
				BlackListName = IIF(BlackListName = 'N/A', '',BlackListName)
			FROM #sBlackListImportData AS sblid LEFT JOIN rollsMary.dbo.mcompany a on a.wCName = sblid.BlackListCompName OR a.wEName = sblid.BlackListCompName

		--2021-06-03 KIM
		UPDATE #sBlackListImportData  
		SET     BlackListType = CASE  
                        WHEN BlackListTypeName = N'DICJ黑名單' THEN 'DICJ' 
                        WHEN BlackListTypeName = N'賭場黑名單' THEN 'COMP' 
                        WHEN BlackListTypeName = N'集團黑名單' THEN 'GROUP' 
                        WHEN BlackListTypeName = N'員工黑名單' THEN 'EMPLOYEE' 
						ELSE 'DICJ'
                    END 
		WHERE   BlackListTypeName IN (N'DICJ黑名單', N'賭場黑名單',N'集團黑名單',N'員工黑名單')


		IF EXISTS(SELECT  1  FROM #sBlackListImportData AS sblid WHERE ProhibitEndDateStr IS NOT NULL AND  TRY_CAST(ProhibitEndDateStr AS date) IS NULL)
		BEGIN
			SET  @pErrCode = 1002;
			SET  @pErrMsg = N'禁止日期錯誤:';
			SELECT  @pErrMsg = @pErrMsg + ProhibitEndDateStr  FROM #sBlackListImportData AS sblid WHERE  ProhibitEndDateStr IS NOT NULL AND  TRY_CAST(ProhibitEndDateStr AS date) IS NULL
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT  1  FROM #sBlackListImportData AS sblid WHERE BirthDateStr IS NOT NULL AND  TRY_CAST(BirthDateStr AS date) IS NULL)
		BEGIN
			SET  @pErrCode = 1002;
			SET  @pErrMsg = N'出生日期錯誤:' ;
			SELECT  @pErrMsg = @pErrMsg + BirthDateStr  FROM #sBlackListImportData AS sblid WHERE BirthDateStr IS NOT NULL AND  TRY_CAST(BirthDateStr AS date) IS NULL
			RAISERROR(@pErrMsg,16,1);
		END
		
		--轉
		UPDATE sblid
			SET BirthDate = CAST(IIF(BirthDateStr IS NULL, NULL,BirthDateStr) AS DATE),
				ProhibitEndDate = CAST(IIF(ProhibitEndDateStr IS NULL, NULL, ProhibitEndDateStr) AS DATE)
			FROM #sBlackListImportData AS sblid

		SELECT  @sImportOrgData = (
			SELECT bid.BlackListTypeName, bid.BlackListCompName, bid.BirthDateStr, bid.ProhibitEndDateStr, bid.BlackListType, bid.BlackListCompNo, 
			bid.BlackListName, bid.BlackListTransliterate, bid.BirthDate, bid.IDTypeName, bid.IDNo, bid.ProhibitEndDate, bid.Remark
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
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pJson, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pBaseJson, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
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
