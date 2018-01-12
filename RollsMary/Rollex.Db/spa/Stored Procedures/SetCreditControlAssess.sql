	 CREATE PROCEDURE [spa].[SetCreditControlAssess]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCreditControlAssess', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
            @sNow					DATETIME2,
			@sCCRefNo				VARCHAR(15)

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    
        --For VS DBML/EDMX
        --SELECT * FROM @sReturnRowID; RETURN;
        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '', @sNow = dbo.fnUTC8Now() 
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControlAssess
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetCreditControlAssess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			-- select dbo.fnGetAllFieldNameInTable('eCreditControlAssess','','Y','N','N','tmp')
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE, wDept VARCHAR(15), 
			wAgentCodeIn VARCHAR(14), wRefNo VARCHAR(15), wRemark NVARCHAR(2000), wUpdBy BIGINT, wUpdDt DATETIME2, wStopM CHAR(1),
			wAssessors NVARCHAR(20),wLocation NVARCHAR(30)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
                                
			UPDATE #sDataSet_SetCreditControlAssess SET wUpdDt = @sNow;
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
			-------------------------------------------------------------------
            -- Update mAgentExt Flag
            -- 如果mAgentExt未有此戶口, 先新增
            -------------------------------------------------------------------
			DECLARE @sXMLmAgentExt NVARCHAR(MAX) = ''

			SET @sXMLmAgentExt = 
                (SELECT 
                    ds.wAgentCodeIn,ds.wUpdBy,ds.wUpdDt
				FROM
					#sDataSet_SetCreditControlAssess ds
				LEFT JOIN
					mAgentExt ae ON ds.wAgentCodeIn = ae.wAgentCodeIn
				WHERE
                	ae.wAgentCodeIn IS NULL FOR XML  RAW('Record'), ROOT('DataSet')
                )
                
			IF	(ISNULL(@sXMLmAgentExt,'')!='')
			BEGIN   
				EXEC spa.SetAgentExt @sXMLmAgentExt, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE Agent Ext ERROR', 16, 1);
				END
                    
			END
              
	        
	        IF @pActionType = 'I' BEGIN
                -- Get CreditControl RefNo
                DECLARE @sXMLCreditControlCase NVARCHAR(MAX) = ''
                UPDATE
                	ds
                SET
                	wRefNo = ccca.wRefNo
                FROM
                	#sDataSet_SetCreditControlAssess ds
                INNER JOIN
                	eCreditControlCase ccca ON ds.wAgentCodeIn = ccca.wAgentCodeIn
                WHERE
                	ccca.wStatus = 'A'
                    
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCreditControlAssess
				WHILE @sRuningIndex <= @sRecCount BEGIN
                	IF EXISTS(SELECT 1 FROM #sDataSet_SetCreditControlAssess WHERE ISNULL(wRefNo, '') = '' AND wRowNum = @sRuningIndex) BEGIN
						EXEC spa.GetRowId @pMainCompNo, 'CreditControlCaseRefNo', @sCCRefNo OUTPUT
						UPDATE #sDataSet_SetCreditControlAssess SET wRefNo = @sCCRefNo WHERE wRowNum = @sRuningIndex
                        
                        SET @sXMLCreditControlCase = 
                        	(SELECT 
                            	wAgentCodeIn, wCageCodeIn, wCurDateTime = @sNow, wRefNo = @sCCRefNo, wStatus = 'A'
                            FROM 
                            	#sDataSet_SetCreditControlAssess
                            WHERE 
                            	wRowNum = @sRuningIndex FOR XML  RAW('Record'), ROOT('DataSet')
                            )
                            
                        EXEC spa.SetCreditControlCase @sXMLCreditControlCase, 'I', @pMainCompNo, @pNonceToken, 0, ''						
                    END
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
                                
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCreditControlAssess SET RowID = 0;
                SET @sRuningIndex = 1;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCreditControlAssess
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetCreditControlAssess SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
                
 
				-- MAIN Logic here, example here is inserting dataset to eCreditControlAssess
				INSERT INTO 
					[dbo].[eCreditControlAssess](
						-- select dbo.fnGetAllFieldNameInTable('eCreditControlAssess','','N','N','N','tmp')
						RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, 
						wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, wUpdDt,wAssessors,wLocation
                    )
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControlAssess','','N','N','N','') to get below string
						RowID, wCompNo, wCageCodeIn, @sNow, wDate, 
						wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, @sNow,wAssessors,wLocation
				FROM
					#sDataSet_SetCreditControlAssess
				
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use select dbo.fnGetAllFieldNameInTable('eCreditControlAssess','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID, wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wCurDateTime = tmp.wCurDateTime, 
					wDate = tmp.wDate, wDept = tmp.wDept, wAgentCodeIn = tmp.wAgentCodeIn, wRefNo = tmp.wRefNo, wRemark = tmp.wRemark, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
					,wAssessors = tmp.wAssessors,wLocation = tmp.wLocation
	            FROM
	            	[dbo].[eCreditControlAssess] ct 
	            INNER JOIN
	            	#sDataSet_SetCreditControlAssess tmp ON ct.RowID = tmp.RowID

	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);

				UPDATE 
					ct
				SET
					wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow              
				FROM
	            	[dbo].[eCreditControlAssess] ct 
	            INNER JOIN
	            	#sDataSet_SetCreditControlAssess tmp ON ct.RowID = tmp.RowID

	        END
  
			----------- update mAgentExt StopM -----------
			IF @pActionType != 'D' BEGIN
				SET @sXMLmAgentExt = ''

				SET @sXMLmAgentExt = 
					(SELECT 
						ae.wAgentCodeIn ,
						ae.wOutsideCreditRemark ,
						ae.wIntroducerCredit ,
						ds.wUpdBy ,
						@sNow AS wUpdDt ,
						wStopM = ds.wStopM ,
						ae.wStopMRecoverCount,
						ae.wStopSettleTran ,
						ae.wCreditBlackList ,
						ae.wLastSettleDt ,
						ae.wLastOverdueSettleDt ,
						ae.wExpCreditAmt ,
						ae.wStopExp ,
						ae.wExpAutoPay ,
						ae.wMarketLevelType ,
						ae.wAccAppFormData ,
						ae.wAccAppFormSignRID ,
						ae.wSmallAmount ,
						ae.wRollSMSUnderAgent,
						ae.wDownloadSunCityApp,
						ae.wSubscribeSunCity,
						ae.wIntroSunChat,
						ae.wDoNotDistrubList,
						ae.wCardValidFrom,
						ae.wFirstChoiceMessage,
						ae.wMembershipClubRemark,
						ae.wInternalUse,
						ae.wPlaceOfIssue,
						ae.wBindingSunAppTel,
						ae.wIsSupremacy,
						ae.wStoreOutPeriodLimit,
						ae.wStoreOutPeriodLimitAmt,
						ae.wStoreOutOneTimeLimit,
						ae.wStoreOutOneTimeLimitAmt,
						ae.wIsManualAgentType,
						ae.wIsPatron,
						ae.wIsMDCount,
						ae.wMDAdjust,
						ae.wIsNewsSubscripted,
						ae.wIsIntroSunChat,
						ae.wIsOnDontDisturbList,
						ae.wAgentTypeRemark,
						ae.wExtGrpProfitRate,
						ae.wIsExtGrp,
						ae.wLabelCashSecretPlay,
						ae.wLabelCreditSecretPlay,
						ae.wLabelIsFreeMargin
					FROM
    					#sDataSet_SetCreditControlAssess ds
					INNER JOIN
    					mAgentExt ae ON ds.wAgentCodeIn = ae.wAgentCodeIn
			
						FOR XML  RAW('Record'), ROOT('DataSet')
					)
                           
				IF	(ISNULL(@sXMLmAgentExt,'')!='')
				BEGIN                           
					EXEC spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
					IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
					END
                    
				END	
            END 
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetCreditControlAssess
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
		   

	EXEC sp_xml_removedocument @sDocHandle
        
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlAssess') IS NOT NULL
		DROP TABLE #sDataSet_SetCreditControlAssess
END