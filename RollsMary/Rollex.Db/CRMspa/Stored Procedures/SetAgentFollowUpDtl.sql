
	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetAgentFollowUpDtl]
    (
		/*
			declare @pXML XML
			set @pXML='<DataSet>
			 <Record RowID="0" wFollowUpRID="99000000010000" wUsrRID="1000002176" />
				</DataSet>'
			exec CRMspa.SetAgentFollowUpDtl @pXML, 'I', 10, '2321321321', 0 , ''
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
		--DECLARE @RtnResult AS TABLE
		--	(
		--	  RowID			BIGINT ,
		--	  wFollowUpRID	BIGINT ,
		--	  wUsrRID		BIGINT,
		--	  wSortSeqNo	INT
		--	);
		--SELECT  * FROM @RtnResult;
		--RETURN;
		

        DECLARE @sThisTableName VARCHAR(50) = 'eCRMAgentFollowUpDtl' , -- For RowID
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
	    
	 
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetTeamMember
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID		 BIGINT,
			wFollowUpRID BIGINT,
			wUsrRID		 BIGINT,
			wSortSeqNo	 INT
	    );

		
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetTeamMember
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetTeamMember;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetTeamMember
                            SET     RowID = @sRowID								
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
                    INSERT  INTO dbo.eCRMAgentFollowUpDtl (RowID, wFollowUpRID, wUsrRID, wSortSeqNo)
                            SELECT
								RowID, 
								wFollowUpRID, 
								wUsrRID,
								wSortSeqNo
                            FROM #sDataSet_SetTeamMember;
                END;
           ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					d
	            SET
	            	wFollowUpRID= tmp.wFollowUpRID, 
					wUsrRID		= tmp.wUsrRID,
					wSortSeqNo	= tmp.wSortSeqNo
	            FROM
	            	dbo.eCRMAgentFollowUpDtl d 
	            INNER JOIN
	            	#sDataSet_SetTeamMember tmp ON d.RowID = tmp.RowID
	        END
		    ELSE
                IF @pActionType = 'D'
                    BEGIN
                        DELETE  dbo.eCRMAgentFollowUpDtl
                        WHERE   wFollowUpRID IN (SELECT  wFollowUpRID FROM #sDataSet_SetTeamMember )
                                AND wUsrRID IN  (SELECT  wUsrRid    FROM #sDataSet_SetTeamMember );
                    END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			-- Return RowID affected
			SELECT
	        	RowID, 
				wFollowUpRID, 
				wUsrRID,
				wSortSeqNo
	        FROM
	        	#sDataSet_SetTeamMember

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
	        SELECT
	        	*
	        FROM
				#sDataSet_SetTeamMember
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
		IF OBJECT_ID('tempdb..#sDataSet_SetTeamMember') IS NOT NULL 
			DROP TABLE #sDataSet_SetTeamMember	
    END;