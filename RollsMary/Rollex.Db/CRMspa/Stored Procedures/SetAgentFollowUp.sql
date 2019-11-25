CREATE PROCEDURE [CRMspa].[SetAgentFollowUp]
    (
		/*		
			declare @pXML XML
			declare @pError int
			declare @pErrMsg nvarchar(200)
			set @pXML='<DataSet>
					<Record RowID="99000000010000" wAgentCodeIn="1000010180" wTeamRID="99000000010024" 
							wIsDenyContact="N" wRemark="test esrserse" wSortSeqNo="5" wUpdBy="100000010010" wLineGrp="" />
					</DataSet>'
			exec CRMspa.SetAgentFollowUp @pXML, 'U', 10, '2321321321', @pError output , @pErrMsg output
			Select @pError , @pErrMsg
		*/
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
		
		--dbml
   --     DECLARE @RtnResult AS TABLE
   --        (
			--RowID BIGINT, 
			--wAgentCodeIn varchar(14), 
			--wTeamRID BIGINT, 
			--wIsDenyContact char(1), 
			--wRemark nvarchar(100), 
			--wSortSeqNo INT, 
			--wUpdBy BIGINT, 
			--wUpdDt datetime2(7), 
			--wLineGrp nvarchar(10)
   --        );
   --     SELECT  * FROM  @RtnResult;
   --     RETURN;
		
        DECLARE @sThisTableName VARCHAR(50) = 'eCRMAgentFollowUp' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
			
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetTeam
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT, 
			wAgentCodeIn varchar(14), 
			wTeamRID BIGINT, 
			wIsDenyContact char(1), 
			wRemark nvarchar(100), 
			wSortSeqNo INT, 
			wUpdBy BIGINT, 
			wUpdDt datetime2(7), 
			wLineGrp nvarchar(10)

	    );
		
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'I'
                BEGIN					
					if exists(Select * from 
									dbo.eCRMAgentFollowUp e
								inner join 
									#sDataSet_SetTeam tmp on 
										tmp.wAgentCodeIn=e.wAgentCodeIn 
										and  tmp.wTeamRID=e.wTeamRID)
					begin 						
						SET @pErrCode = 2;
						RAISERROR ('Duplicated Transaction is not allowed', 16, 1)
					end
				 
				 -- Set RowID by Sequence
                    UPDATE  #sDataSet_SetTeam
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetTeam;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetTeam
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT INTO dbo.eCRMAgentFollowUp
                            ( RowID, wAgentCodeIn, wTeamRID, wIsDenyContact, wRemark, wSortSeqNo, wUpdBy, wUpdDt, wLineGrp)
                    SELECT	
						RowID, 
						wAgentCodeIn, 
						wTeamRID, 
						wIsDenyContact, 
						wRemark, 
						wSortSeqNo, 
						wUpdBy, 
						sysdatetime() as wUpdDt, 
						wLineGrp
                    FROM
						#sDataSet_SetTeam;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN						
                        UPDATE  f SET 
                            RowID			=tmp.RowID , 
							wAgentCodeIn	=tmp.wAgentCodeIn, 
							wTeamRID		=tmp.wTeamRID, 
							wIsDenyContact	=tmp.wIsDenyContact, 
							wRemark			=tmp.wRemark, 
							wSortSeqNo		=tmp.wSortSeqNo, 
							wUpdBy			=tmp.wUpdBy, 
							wUpdDt			=sysdatetime(), 
							wLineGrp		=tmp.wLineGrp							    
                        FROM    
							dbo.eCRMAgentFollowUp f
                        INNER JOIN 
							#sDataSet_SetTeam tmp ON f.RowId = tmp.RowID;
                    END;
                ELSE IF @pActionType = 'D'
					BEGIN
						DELETE  
						from 
							dbo.eCRMAgentFollowUpDtl
						WHERE   
							wFollowUpRID IN ( SELECT RowID FROM #sDataSet_SetTeam );
                            
						DELETE  
						from dbo.eCRMAgentFollowUp
						WHERE  RowId IN ( SELECT   RowID
											FROM     #sDataSet_SetTeam );
					END;
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetTeam;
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
	        SELECT  *
            FROM    #sDataSet_SetTeam;
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;	
        EXEC sp_xml_removedocument @sDocHandle;
		IF OBJECT_ID('tempdb..#sDataSet_SetTeam') IS NOT NULL 
			DROP TABLE #sDataSet_SetTeam	
    END;