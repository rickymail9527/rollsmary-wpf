SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetApiAuthTran]
	(
		/*
			API Key Table
		*/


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
	        @sThisTableName			VARCHAR(50) = 'eApiAuthTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	  
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetApiAuthTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wType varchar(20), wProcessType varchar(50), wAgentCodeIn varchar(14), wAgentCodeIn_Auth varchar(14),  wCurDateTime DATETIME2,  wReferGuid VARCHAR(50), 			
			wGuid VARCHAR(30), wOneTimePassword varchar(10), wStatus varchar(1), wFailCnt INT, wIVRFailCnt INT, wSysFailCnt int, wResetOTPCnt int
	    )		
	    
	
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...


	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--Checking

			IF (SELECT COUNT(*) 
				FROM #sDataSet_SetApiAuthTran ds
				INNER JOIN eApiAuthTran ar	ON  ds.wType = ar.wType	
											AND ds.wProcessType = ar.wProcessType										
											AND ds.wReferGuid = ar.wReferGuid 
											AND NOT (ds.wType  IN ('SUN') 
											AND ds.wProcessType IN ('IVR_PARTIAL','IVR_RESET','IVR_CHANGE'))
				WHERE
					@pActionType='I' 
				) > 0
			BEGIN
				SET @pErrCode = '10007001';
				SET @pErrMsg = N'記錄已存在';
				RAISERROR (@pErrMsg, 16, 1);     
			END
	        
	        IF @pActionType = 'I' BEGIN		        
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetApiAuthTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetApiAuthTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
					UPDATE #sDataSet_SetApiAuthTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    

				-- MAIN Logic here, example here is inserting dataset to eGiftTran
				INSERT INTO 				
					dbo.eApiAuthTran (RowID, wType, wProcessType, wAgentCodeIn, wAgentCodeIn_Auth, wCurDateTime, wReferGuid, wGuid, wOneTimePassword, wStatus, wFailCnt, wIVRFailCnt, wSysFailCnt, wResetOTPCnt)
				SELECT	            	
					RowID, wType, wProcessType, wAgentCodeIn, wAgentCodeIn_Auth, wCurDateTime, wReferGuid, wGuid, wOneTimePassword, wStatus, wFailCnt, wIVRFailCnt, wSysFailCnt, wResetOTPCnt
				FROM
					#sDataSet_SetApiAuthTran

				--UPDATE #sDataSet_SetApiAuthTran SET RowID = SCOPE_IDENTITY()
				
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN		

				--DECLARE @pToStatus varchar(1) = (select top 1 wStatus from #sDataSet_SetApiAuthTran)
				--DECLARE @pReferGuid varchar(50) = (select top 1 wReferGuid from #sDataSet_SetApiAuthTran)

				UPDATE 
					h
	            SET 
					wType=tmp.wType, 
					wProcessType=tmp.wProcessType, 
					wAgentCodeIn=tmp.wAgentCodeIn, 
					wAgentCodeIn_Auth=tmp.wAgentCodeIn_Auth, 
					wCurDateTime=tmp.wCurDateTime, 
					wReferGuid=tmp.wReferGuid, 
					wGuid=tmp.wGuid, 
					wOneTimePassword=tmp.wOneTimePassword, 
					wStatus=tmp.wStatus, 
					wFailCnt=tmp.wFailCnt, 
					wIVRFailCnt = tmp.wIVRFailCnt,
					wSysFailCnt=tmp.wSysFailCnt,
					wResetOTPCnt=tmp.wResetOTPCnt
	            FROM
	            	dbo.eApiAuthTran h 
	            INNER JOIN
	            	#sDataSet_SetApiAuthTran tmp ON h.RowID = tmp.RowID
				

				;WITH cteApiAuthTran AS (
					SELECT h.* 	FROM
	            		dbo.eApiAuthTran h WITH (NOLOCK)
					INNER JOIN
	            	#sDataSet_SetApiAuthTran tmp 
					ON h.wReferGuid = tmp.wReferGuid
				)	

				SELECT h.RowID, tmp.wStatus 
				INTO #UpLst
				FROM
	            	cteApiAuthTran h WITH (NOLOCK)
				INNER JOIN
	            	#sDataSet_SetApiAuthTran tmp 
					ON h.wReferGuid = tmp.wReferGuid
					AND h.RowID != tmp.RowID
					AND h.wType != tmp.wType
					AND tmp.wStatus IN ('F', 'C')


				UPDATE h
				SET wStatus = ur.wStatus
				FROM dbo.eApiAuthTran h
				INNER JOIN #UpLst ur
					ON h.RowID = ur.RowID
								
	        END
	        ELSE IF @pActionType = 'D' BEGIN
						
				RAISERROR (N'No Delete', 16, 1);
	        END
	
            SELECT  RowID = RowID
            FROM    #sDataSet_SetApiAuthTran;
				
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
	  		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
		
		IF OBJECT_ID('tempdb..#sDataSet_SetApiAuthTran') IS NOT NULL 
			DROP TABLE #sDataSet_SetApiAuthTran

		IF OBJECT_ID('tempdb..#UpLst') IS NOT NULL 
			DROP TABLE #UpLst
	END




GO
