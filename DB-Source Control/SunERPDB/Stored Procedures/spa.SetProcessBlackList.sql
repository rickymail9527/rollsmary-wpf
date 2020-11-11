SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetProcessBlackList]
(
/*
    版面: 戶口-->黑名單管理  OP#33185  save 黑名單
	2019-09-17 17:55:03 Create SP ***h***
	2020-03-09 OP#37134, 新增員工黑名單
	2020-03-16 OP#35169,增加RefRID字段
	2020-04-24 OP#35169,增加BatchNo字段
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
		SELECT @pJson = N'[{"RowID":0,
		                    "CrtTimestamp": "2019-09-17T18:03:02.5502252Z",
							"BlackListName": "測試",
							"BlackListTransliterate": "test",
							"Nationality": "CHN",
							"BirthDate": "1980-01-01T00:00:00",
							"IDTypeName": "身份證",
							"IDNo":"12345",
							"BlackListType": "DICJ",
							"BlackListCompNo": 0,
							"ProhibitEndDate": "2099-12-31T00:00:00",	
							"Remark": "Test",
							"RecStatus":"A",
							"UpdBy":1000001432,
							"UpdDT":"2019-09-17T18:03:02.5502252Z",
							"RefRID": 201,
							"BatchNo":"BLK100005"
						}]';
	
		exec  [spa].[SetProcessBlackList] @pBaseJson, @pJson,10,'N' ,@pErrCode output, @pErrMsg output;
		select @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.BlackList WHERE UpdDT >=@sNow ORDER BY UpdDT DESC

	*/
)
AS

BEGIN
	/*
		用sunerp.dbo.BlackList
		黑名單類型: DICJ/COMP/GROUP/EMPLOYEE   [DICJ黑名單]/ [賭場黑名單] / [集團黑名單] / [員工黑名單]
        處理場館:當黑名單類型為賭場黑名單時,場館值大於0,其他黑名單類型場館默認值為0
	*/
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',
			@sUpdateJson NVARCHAR(MAX);


		SELECT * 
		INTO #sBaseDataSet_SetProcessBlackList
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64)
		);
		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessBlackList )
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, '')
			FROM #sBaseDataSet_SetProcessBlackList bds
		END
		---------- END Base Param------------------------------------

		DECLARE  @sBeginTranCount	INT = 0 ,  
			     @sNow				DATETIME2 = dbo.fnUTC8Now();

        SET @sBeginTranCount = @@trancount ;
		SET @pErrCode = 0 ;
        SET @pErrMsg = '';

       --------------------CREATE  TABLE  ------------------------------
	        --從@pJson 取得信息(黑名單信息)
		CREATE TABLE #sBlackList_SetProcessBlackList ( RowNum BIGINT,
	       RowID BIGINT, CrtTimestamp DATETIME2(7), BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), 
		   Nationality VARCHAR(3), BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), 
		   BlackListCompNo INT, ProhibitEndDate DATE, Remark NVARCHAR(200), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RefRID BIGINT,BatchNo VARCHAR(14),  RecordState VARCHAR(1));      

        --------------------CREATE  TABLE  END---------------------------
        --Insert @pJson
	    INSERT INTO   #sBlackList_SetProcessBlackList(RowNum , 
		     RowID , CrtTimestamp, BlackListName, BlackListTransliterate,Nationality, BirthDate, IDTypeName, IDNo, BlackListType,BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, UpdDT, RefRID,BatchNo )
		 SELECT   RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ), 
		     RowID , CrtTimestamp, BlackListName, BlackListTransliterate,Nationality, BirthDate, IDTypeName, IDNo, BlackListType,BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, UpdDT, RefRID,BatchNo 
        FROM    
			OPENJSON(@pJson)		
		WITH (
		   RowID BIGINT, CrtTimestamp DATETIME2(7), BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), 
		   Nationality VARCHAR(3), BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), 
		   BlackListCompNo INT, ProhibitEndDate DATE, Remark NVARCHAR(200), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RefRID BIGINT,BatchNo VARCHAR(14));

        BEGIN TRY	
		  
		  IF EXISTS (SELECT 1 FROM  #sBlackList_SetProcessBlackList bs  WHERE ISNULL(bs.BlackListName,'') = '' AND  ISNULL(bs.BlackListTransliterate,'') = '' AND ISNULL(bs.IDNo,'') = '' )
		  BEGIN
		     SET @pErrCode = 100001;
		     SET @pErrMsg = N'BlackListName,BlackListTransliterate and IDNo can not be empty';
			 RAISERROR(@pErrMsg,16,1);
		  END

		  IF EXISTS (SELECT 1 FROM  #sBlackList_SetProcessBlackList bs  WHERE bs.BlackListType NOT IN ( 'DICJ', 'GROUP','COMP', 'EMPLOYEE')  )
		  BEGIN
		     SET @pErrCode = 100001;
		     SET @pErrMsg = N'BlackListType Must in (DICJ, GROUP,COMP, EMPLOYEE)';
			 RAISERROR(@pErrMsg,16,1);
		  END

		  IF EXISTS (SELECT 1 FROM  #sBlackList_SetProcessBlackList bs  WHERE bs.RecStatus NOT IN ( 'A', 'T'))
		  BEGIN
		     SET @pErrCode = 100001;
		     SET @pErrMsg = N'RecStatus must be "A" OR "T"';
			 RAISERROR(@pErrMsg,16,1);
		  END
		  
		  IF  EXISTS (SELECT 1 FROM  #sBlackList_SetProcessBlackList bs  WHERE bs.BlackListType IN ( 'DICJ', 'GROUP' )  )
		  BEGIN
		      UPDATE #sBlackList_SetProcessBlackList  SET BlackListCompNo = 0 WHERE BlackListType IN ( 'DICJ', 'GROUP' )
		  END 

		  IF  EXISTS (SELECT 1 FROM  #sBlackList_SetProcessBlackList bs  WHERE bs.BlackListType = 'COMP'  AND ISNULL(bs.BlackListCompNo,0) = 0 )
		  BEGIN
		    SET @pErrCode = 100002;
		    SET @pErrMsg = N'BlackListCompNo Must be greater than  zero';
			RAISERROR(@pErrMsg,16,1);
		  END 


          UPDATE  bs 
		     SET RecordState = 'U'   
		  FROM #sBlackList_SetProcessBlackList bs 
			      INNER JOIN SUNERP.dbo.BlackList bl ON bl.RowID = bs.RowID

          UPDATE  bs 
		     SET RecordState = 'I'   
		  FROM #sBlackList_SetProcessBlackList bs  
		          WHERE  ISNULL(bs.RowID,0) = 0

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            
		-- Join黑名單的信息
	    SELECT @sUpdateJson = (	
			       SELECT bs.RowNum ,bs.RowID , bs.CrtTimestamp, bs.BlackListName, bs.BlackListTransliterate,bs.Nationality, bs.BirthDate, bs.IDTypeName, bs.IDNo, 
				          bs.BlackListType,bs.BlackListCompNo, bs.ProhibitEndDate, bs.Remark, bs.RecStatus, bs.UpdBy, bs.UpdDT, bs.RefRID ,bs.BatchNo,  bs.RecordState 
				   FROM #sBlackList_SetProcessBlackList  bs FOR JSON PATH);
       --寫入
		EXEC  [spa].[SetBlackList] @pBaseJson= @pBaseJson, -- nvarchar(max)
								   @pJson = @sUpdateJson, -- nvarchar(max)
								   @pMainCompNo = @pMainCompNo, -- int
								   @pReturnResultSet = @pReturnResultSet, -- char(1)
								   @pErrCode = @pErrCode OUTPUT, -- int
								   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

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


		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessBlackList') IS NOT NULL
        DROP TABLE #sBaseDataSet_SetProcessBlackList;
    IF OBJECT_ID('tempdb..#sBlackList_SetProcessBlackList') IS NOT NULL
        DROP TABLE #sBlackList_SetProcessBlackList;
END

GO
