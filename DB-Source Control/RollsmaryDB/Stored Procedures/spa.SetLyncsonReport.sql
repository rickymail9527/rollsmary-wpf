SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetLyncsonReport]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D  
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pReturnResultSet CHAR(1) ,
      @pRowID BIGINT OUTPUT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT      
    )
AS
    BEGIN  
        SET NOCOUNT ON;  
		
		-- dbml
		-- SELECT  RowID = CAST(0 AS BIGINT); RETURN;

        DECLARE @sThisTableName VARCHAR(50) = 'eLyncsonReport' ,-- For RowID  
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sSeqNo BIGINT= 0 ,
            @sDocHandle INT;  
              
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );  
           
        SET @sBeginTranCount = @@trancount;  
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
         
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;  
       
     --    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #DataSet_SetLyncsonReport
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)  
		  WITH (  
			RowID BIGINT ,
			wDocumentRID BIGINT ,
			wLyncsonRID BIGINT ,
			wType NVARCHAR(100) ,
			wCity NVARCHAR(100) ,
			wProvince NVARCHAR(100) ,
			wPersonID NVARCHAR(100) ,
			wName NVARCHAR(100) ,
			wAgentCodeIn VARCHAR(14) ,
			wEstReadyDate DATETIME2(7),
			wStatus CHAR(1) ,
			wCrtDt DATETIME2(7),
			wCrtBy BIGINT ,
			wUpdDt DATETIME2(7) ,
			wUpdBy BIGINT
		   );  


  
   --better don't put everything within try, for example  

        BEGIN TRY
      -- Try to make the transaction scope as small as possible to reduce locking          

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;    
           
            IF @pActionType = 'I'
                BEGIN  

				-- Set RowID by Sequence  
                    UPDATE  #DataSet_SetLyncsonReport
                    SET     RowID = 0;  
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #DataSet_SetLyncsonReport;  
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN  
						
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;  
       
                            UPDATE  #DataSet_SetLyncsonReport
                            SET     RowID = @sRowID 
                            WHERE   wRowNum = @sRuningIndex;  
                            SET @sRuningIndex = @sRuningIndex + 1;  
                        END;                
          
                    SET @pRowID = @sRowID;  	    
  
   -- MAIN Logic here, example here is inserting dataset to eIOUPenalty  
                    INSERT  INTO dbo.eLyncsonReport
                            ( RowID  ,
								wDocumentRID  ,
								wLyncsonRID  ,
								wType ,
								wCity ,
								wProvince  ,
								wPersonID ,
								wName ,
								wAgentCodeIn ,
								wEstReadyDate,
								wStatus ,
								wCrtDt,
								wCrtBy ,
								wUpdDt,
								wUpdBy 
					        )
                            SELECT  s.RowID  ,
									s.wDocumentRID  ,
									s.wLyncsonRID  ,
									s.wType ,
									s.wCity ,
									s.wProvince  ,
									s.wPersonID ,
									s.wName ,
									s.wAgentCodeIn ,
									s.wEstReadyDate,
									s.wStatus 
									  , dbo.fnUTC8Now()
									  ,s.wCrtBy
									  ,dbo.fnUTC8Now()
									  ,s.wUpdBy
                            FROM    #DataSet_SetLyncsonReport s;        
                END;    
  
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        
                          
                                UPDATE  met
                                SET     met.wDocumentRID = tmp.wDocumentRID ,
                                        met.wLyncsonRID = tmp.wLyncsonRID ,
                                        met.wType = tmp.wType ,
                                        met.wCity = tmp.wCity ,
                                        met.wProvince = tmp.wProvince ,
                                        met.wPersonID = tmp.wPersonID ,
                                        met.wName = tmp.wName ,
                                        met.wAgentCodeIn = tmp.wAgentCodeIn ,
										met.wEstReadyDate = tmp.wEstReadyDate ,									
                                        met.wStatus = tmp.wStatus ,
                                        met.wUpdBy = tmp.wUpdBy ,
                                        met.wUpdDt =  dbo.fnUTC8Now() 
                                FROM    dbo.eLyncsonReport AS met
                                        INNER JOIN #DataSet_SetLyncsonReport tmp ON met.RowID = tmp.RowID
                                WHERE   met.RowID = tmp.RowID; 
                           
                    END;  

                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                          
                             
                                   UPDATE  ms
                                   SET     ms.wStatus = 'T' ,
                                           wUpdDt = dbo.fnUTC8Now()
                                   FROM    dbo.eLyncsonReport AS ms
                                           INNER JOIN #DataSet_SetLyncsonReport tmp ON ms.RowID = tmp.RowID
                                   WHERE   ms.RowID = tmp.RowID;
                             
                        END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;   
					
				-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #DataSet_SetLyncsonReport;	 
        
            RETURN;  
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
								-- transaction created within this sp
                    ROLLBACK;
                END;
	        
							-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;       
        EXEC sp_xml_removedocument @sDocHandle;  

        IF OBJECT_ID('tempdb..#DataSet_SetLyncsonReport') IS NOT NULL
            DROP TABLE #DataSet_SetLyncsonReport;
     
    END;  
  



GO
