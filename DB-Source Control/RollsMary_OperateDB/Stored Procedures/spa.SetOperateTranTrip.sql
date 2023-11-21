SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranTrip]
(
	/*
	版面：營運記錄-關聯單號保存
	2020-06-18 OP#38809, 營運記錄 - 加入關聯單號
	2020-07-30 10：55   OP#38809 Operete DB不支持Json,  改爲XML
	
	
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[SetOperateTranTrip] 
	N'<DataSet><Record TestMode="0" NonceToken="" LastUpdDT="2020-06-18 11:33:23.46"/></DataSet>',
	N'<DataSet><Record RowID="0" wTripGroupNo="G50001" wOperateRefNo="YTA00001" wSysRemark="YTA00002-->YTA00001" wStatus="A" wCrtBy="1000001432" wUpdBy="1000001432" RecordState="I"/></DataSet>'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

	*/
	  @pBaseTripXML XML,--TestMode,NonceToken & LastUpdDT
      @pTripXML XML ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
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

        DECLARE @sThisTableName VARCHAR(50) = 'eOperateTranTrip' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();

		DECLARE @sDocHandleBaseTrip INT,
				@sDocHandleTrip  INT;
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
         
    	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

	  /*
		轉爲XML

		SELECT * 
		INTO #sBaseDataSet_SetOperateTranTrip
		FROM OPENJSON(@pBaseJson) WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT DATETIME2(7) 
		 );
	
		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetOperateTranTrip ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetOperateTranTrip ds
		END
		---------- END Base Param------------------------------------  
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY wOperateRefNo ) ,
                *
        INTO    #sDataSet_SetOperateTranTrip
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, wCurDateTime DATETIME2(7), wTripGroupNo VARCHAR(20), wOperateRefNo VARCHAR(20), wSysRemark NVARCHAR(200), wStatus CHAR(1), wCrtBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1));    
		 */
        BEGIN TRY	   
		   EXEC sp_xml_preparedocument @sDocHandleBaseTrip OUTPUT, @pBaseTripXML;
		   EXEC sp_xml_preparedocument  @sDocHandleTrip OUTPUT, @pTripXML;

		  SELECT * 
		  INTO #sBaseDataSet_SetOperateTranTrip
		  FROM OPENXML(@sDocHandleBaseTrip, 'DataSet/Record', 1) WITH(
			  TestMode INT, 
				NonceToken VARCHAR(64),			
				LastUpdDT DATETIME2(7) 
		  );

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetOperateTranTrip ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetOperateTranTrip ds
		END


		  SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY wOperateRefNo ) ,*
		  INTO #sDataSet_SetOperateTranTrip
		  FROM OPENXML(@sDocHandleTrip, 'DataSet/Record', 1) WITH(
			RowID BIGINT, wCurDateTime DATETIME2(7), wTripGroupNo VARCHAR(20), wOperateRefNo VARCHAR(20), wSysRemark NVARCHAR(200), wStatus CHAR(1), wCrtBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1)
			); 


			
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOperateTranTrip
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetOperateTranTrip
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetOperateTranTrip

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetOperateTranTrip
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetOperateTranTrip
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[eOperateTranTrip]
                            ([RowID], [wCurDateTime], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], [wUpdDt] )
                            SELECT [RowID], @sNow AS [wCurDateTime], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], @sNow AS [wUpdDt] FROM #sDataSet_SetOperateTranTrip
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOperateTranTrip
						WHERE RecordState = 'U' )
                BEGIN
                     UPDATE e SET wTripGroupNo = tmp.wTripGroupNo, wOperateRefNo = tmp.wOperateRefNo, wSysRemark = tmp.wSysRemark, wStatus = tmp.wStatus, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
					 FROM [dbo].[eOperateTranTrip] e 
					 INNER JOIN #sDataSet_SetOperateTranTrip tmp ON e.RowID = tmp.RowID					
                     WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetOperateTranTrip
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  e
                    SET     wStatus = 'T' ,
					        wUpdBy = tmp.wUpdBy,
                            wUpdDt = @sNow
                    FROM    [dbo].[eOperateTranTrip] e
                            INNER JOIN #sDataSet_SetOperateTranTrip tmp ON e.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetOperateTranTrip;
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
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;  
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetOperateTranTrip') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetOperateTranTrip;
        IF OBJECT_ID('tempdb..#sDataSet_SetOperateTranTrip') IS NOT NULL
            DROP TABLE #sDataSet_SetOperateTranTrip;
    END
	
GO
