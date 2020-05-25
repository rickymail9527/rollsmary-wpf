SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetBlackList]
(
/*
    版面: 戶口-->黑名單管理  OP#35169,API save 員工黑名單
	2020-03-26_14:18:33 Update  Remark allow null
	2020-03-27_16:42:10 加上 BlackListName & BlackListTransliterate爲Empty的Check
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	/*
	declare @pBaseJson nvarchar(max),
			@pJson nvarchar(max),
			@pErrCode int ,
			@pErrMsg NVARCHAR(2000) ;
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

		 SELECT  @pBaseJson  = N'{"TestMode": 0,
						"NonceToken": "",
						"LastUpdDT":""
						}';
		SELECT @pJson = N'[{
							"BlackListName": "測試",
							"BlackListTransliterate": "test",
							"Nationality": "中國",
							"BirthDate": "1980-01-01T00:00:00",
							"IDTypeName": "身份證",
							"IDNo":"12345",
							"ProhibitEndDate": "2099-12-31T00:00:00",	
							"Remark": "Test",
							"RecStatus":"valid",
							"RefRID":205
						}]';
	
		exec [apiSet].[SUN_SetBlackList] @pBaseJson, @pJson,10,'N' ,@pErrCode output, @pErrMsg output;
		select @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.BlackList WHERE UpdDT >=@sNow ORDER BY UpdDT DESC

	*/
)
AS

BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT,
		--  RefRID BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',
			@sUpdateJson NVARCHAR(MAX);


		SELECT * 
		INTO #sBaseDataSet_SUNSetBlackList
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64)
		);
		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNSetBlackList )
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, '')
			FROM #sBaseDataSet_SUNSetBlackList bds
		END
		---------- END Base Param------------------------------------

		DECLARE  @sBeginTranCount	INT = 0 ,  
			     @sNow				DATETIME2 = dbo.fnUTC8Now();

        SET @sBeginTranCount = @@trancount;
		SET @pErrCode = 0;
		SET @pErrMsg = '';

       --------------------CREATE  TABLE  ------------------------------
	        --從@pJson 取得信息(黑名單信息)
		CREATE TABLE #sBlackList_SUNSetBlackList ( RowNum BIGINT,
	       RowID BIGINT, CrtTimestamp DATETIME2(7), BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), 
		   Nationality NVARCHAR(30), BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), 
		   BlackListCompNo INT, ProhibitEndDate DATE, Remark NVARCHAR(200), RecStatus VARCHAR(10), UpdBy BIGINT, UpdDT DATETIME2(7),RefRID BIGINT, RecordState VARCHAR(1));      

        --------------------CREATE  TABLE  END---------------------------
        --Insert @pJson
	    INSERT INTO   #sBlackList_SUNSetBlackList(RowNum , 
		     RowID , CrtTimestamp, BlackListName, BlackListTransliterate,Nationality, BirthDate, IDTypeName, IDNo, BlackListType,BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, UpdDT,RefRID)
		 SELECT   RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ), 
		     RowID , CrtTimestamp, BlackListName, BlackListTransliterate,Nationality, BirthDate, IDTypeName, IDNo, BlackListType,BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, UpdDT,RefRID
        FROM    
			OPENJSON(@pJson)		
		WITH (
		   RowID BIGINT, CrtTimestamp DATETIME2(7), BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), 
		   Nationality NVARCHAR(30), BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), 
		   BlackListCompNo INT, ProhibitEndDate DATE, Remark NVARCHAR(200), RecStatus VARCHAR(10), UpdBy BIGINT, UpdDT DATETIME2(7), RefRID BIGINT);

        BEGIN TRY	
		   
		    IF EXISTS (SELECT 1 FROM  #sBlackList_SUNSetBlackList bs  WHERE ISNULL(RefRID, 0) = 0)
			  BEGIN
				 SET @pErrCode = 100001;
				 SET @pErrMsg = N'Missing RefRID';
				 RAISERROR(@pErrMsg,16,1);
			  END

          IF EXISTS (SELECT 1 FROM  #sBlackList_SUNSetBlackList bs  WHERE ISNULL(bs.RecStatus,'') NOT IN ( 'valid', 'invalid'))
		  BEGIN
		     SET @pErrCode = 100001;
		     SET @pErrMsg = N'RecStatus must be "valid" OR "invalid"';
			 RAISERROR(@pErrMsg,16,1);
		  END

		  IF EXISTS (SELECT 1 FROM  #sBlackList_SUNSetBlackList bs  WHERE ISNULL(bs.BlackListName,'')  = '' AND ISNULL(bs.BlackListTransliterate,'')  = '')
		  BEGIN
		     SET @pErrCode = 100001;
		     SET @pErrMsg = N'Missing chineseName / englishName';
			 RAISERROR(@pErrMsg,16,1);
		  END


		  --find Country
		  UPDATE sbl SET sbl.Nationality = ISNULL((SELECT TOP 1 [wCountryCode] FROM RollsMary.[dbo].[mCountry] where [wCName] = sbl.Nationality OR [wEName] = sbl.Nationality), '')
		  FROM #sBlackList_SUNSetBlackList sbl

          IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            
		-- Join黑名單的信息
	    SELECT @sUpdateJson = (	
			       SELECT RowID = ISNULL(bl.RowID, 0) , BlackListName = ISNULL(bs.BlackListName,''), BlackListTransliterate = ISNULL(bs.BlackListTransliterate,''),Nationality = ISNULL(bs.Nationality,''), bs.BirthDate, IDTypeName = ISNULL(bs.IDTypeName,''),IDNo = ISNULL(bs.IDNo,''), 
				          BlackListType = 'EMPLOYEE',BlackListCompNo = 0, bs.ProhibitEndDate, Remark = ISNULL(bs.Remark, ''),  RecStatus = CASE bs.RecStatus WHEN 'invalid' THEN 'T' ELSE 'A' END , 
						  UpdBy = 1000000000 , bs.RefRID, RecordState = CASE WHEN bl.RefRID IS NULL THEN 'I' ELSE 'U' END
				   FROM #sBlackList_SUNSetBlackList  bs 
				   LEFT JOIN [dbo].[BlackList] bl ON bs.RefRID = bl.RefRID
				   FOR JSON PATH);

	    DECLARE @sResultSetAPI TABLE (
		  RowID  BIGINT
		)     

		INSERT INTO @sResultSetAPI(RowID)
		EXEC [spa].[SetProcessBlackList] @pBaseJson= @pBaseJson, -- nvarchar(max)
								   @pJson = @sUpdateJson, -- nvarchar(max)
								   @pMainCompNo = @pMainCompNo, -- int
								   @pReturnResultSet = @pReturnResultSet, -- char(1)
								   @pErrCode = @pErrCode OUTPUT, -- int
								   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		IF @pReturnResultSet = 'Y' BEGIN
				SELECT bl.RowID,bl.RefRID FROM @sResultSetAPI rs 
				INNER JOIN dbo.BlackList bl ON rs.RowID = bl.RowID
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
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	IF OBJECT_ID('tempdb..#sBaseDataSet_SUNSetBlackList') IS NOT NULL
        DROP TABLE #sBaseDataSet_SUNSetBlackList;
    IF OBJECT_ID('tempdb..#sBlackList_SUNSetBlackList') IS NOT NULL
        DROP TABLE #sBlackList_SUNSetBlackList;
END

GO
