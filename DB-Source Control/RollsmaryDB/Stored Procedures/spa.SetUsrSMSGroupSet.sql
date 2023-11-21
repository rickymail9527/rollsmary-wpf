SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetUsrSMSGroupSet]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRtnTable		CHAR(1) = 'Y'
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eUsrSMSGroupSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    

		--  SetUsrSMSGroupSet
		SELECT
		    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		    *
		INTO
		    #sDataSet_SetUsrSMSGroupSet
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wSMSGrp VARCHAR(50), wAgentCodeIn VARCHAR(14), wCustomerRid BIGINT, wOutputType VARCHAR(10), wStatus CHAR(1),wUpdBy BIGINT,wUpdDt DATETIME2(7), RecordState VARCHAR(1)
		)

		CREATE TABLE #tmpHdr(
			pSMSType varchar(50),
			pAgentCodeIn VARCHAR(14),
			pCompNo INT,
			pCageCodeIn VARCHAR(14),
			pUpdBy BIGINT,
			pAuthBy BIGINT,
			pUpdDT DATETIME2(7),
			pSMSGrpSetChangedLst varchar(MAX)
		)

		CREATE TABLE #tmpSMSGrp (
			AgentCodeIn VARCHAR(14),
			SMSGrp VARCHAR(50),
			APP_UO_New CHAR(1),
			APP_UO_Old CHAR(1),
			SMS_UO_New CHAR(1),
			SMS_UO_Old CHAR(1)
		)
					    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				/*{
				    "pSMSType": "AGENT_SMSGROUPSET_CHANGE",
				    "pAgentCodeIn": "10000000010759",
				    "pCompNo": 28,
				    "pCageCodeIn": "2800000001",
				    "pUpdBy": 1000000261,
				    "pAuthBy": 1000000000,
				    "pUpdDT": "2020-02-26 19:28:42.303",
				    "pSMSGrpSetChangedLst": [
				        {
				            "SMSGrp": "SMS_GRP_ACCOUNT",
				            "APP_UO_New": "A",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_COMMISSION",
				            "APP_UO_New": "A",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_EXPENSE",
				            "APP_UO_New": "T",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "T",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_IOU",
				            "APP_UO_New": "T",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "T",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_OTHER",
				            "APP_UO_New": "T",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_PROMO",
				            "APP_UO_New": "A",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "A"
				        },
				        {
				            "SMSGrp": "SMS_GRP_ROLLING",
				            "APP_UO_New": "T",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "T"
				        },
				        {
				            "SMSGrp": "SMS_GRP_STORE",
				            "APP_UO_New": "T",
				            "APP_UO_Old": "A",
				            "SMS_UO_New": "A",
				            "SMS_UO_Old": "T"
				        }
				    ]
				}*/
				DECLARE @sJsonRequest NVARCHAR(MAX)
				DECLARE @sSMSGrpSetChangedLstJson NVARCHAR(MAX)

				DECLARE @sAgentCodeIn VARCHAR(14)
				
				SELECT TOP 1 @sAgentCodeIn = sdssusgs.wAgentCodeIn FROM #sDataSet_SetUsrSMSGroupSet AS sdssusgs WHERE ISNULL(sdssusgs.wAgentCodeIn,'') <> ''

				IF ISNULL(@sAgentCodeIn,'') <> '' BEGIN
					INSERT INTO #tmpSMSGrp
					(
						AgentCodeIn,
					    SMSGrp,
					    APP_UO_New,
					    APP_UO_Old,
					    SMS_UO_New,
					    SMS_UO_Old
					)
					SELECT @sAgentCodeIn, smsuo.wSMSGrp, '',appuo.wStatus, '', smsuo.wStatus
					FROM dbo.eUsrSMSGroupSet AS smsuo
					LEFT JOIN dbo.eUsrSMSGroupSet AS appuo ON appuo.wAgentCodeIn = smsuo.wAgentCodeIn AND appuo.wOutputType = 'APP_UO' AND appuo.wSMSGrp = smsuo.wSMSGrp
					WHERE smsuo.wAgentCodeIn = @sAgentCodeIn AND smsuo.wOutputType = 'SMS_UO' AND smsuo.wSMSGrp <> 'SMS_GRP_TELEBET'
				END 

				--Handle RoliPad新開戶
				IF EXISTS(SELECT 1 FROM #sDataSet_SetUsrSMSGroupSet dsssgs 
		                  WHERE dsssgs.wSMSGrp = 'SMS_GRP_ACCOUNT' 
						  AND dsssgs.RecordState = 'I'
					      )
		        BEGIN
					IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetUsrSMSGroupSet dsssgs WHERE dsssgs.wSMSGrp = 'SMS_GRP_AGENTUPD' AND dsssgs.wOutputType = 'APP_UO')
					BEGIN
						INSERT INTO #sDataSet_SetUsrSMSGroupSet
						SELECT
						(SELECT MAX(dsssgs2.wRowNum) FROM #sDataSet_SetUsrSMSGroupSet AS dsssgs2) + 1,
						0,
						'SMS_GRP_AGENTUPD',
						dsssgs.wAgentCodeIn,
					    dsssgs.wCustomerRid,
						'APP_UO',
						'A',
						dsssgs.wUpdBy,
						dsssgs.wUpdDt,
						'I'
						FROM #sDataSet_SetUsrSMSGroupSet dsssgs
						WHERE dsssgs.wSMSGrp = 'SMS_GRP_ACCOUNT' AND dsssgs.wOutputType = 'APP_UO'
					END

					IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetUsrSMSGroupSet dsssgs WHERE dsssgs.wSMSGrp = 'SMS_GRP_AGENTUPD' AND dsssgs.wOutputType = 'SMS_UO')
					BEGIN
						INSERT INTO #sDataSet_SetUsrSMSGroupSet
						SELECT
						(SELECT MAX(dsssgs2.wRowNum) FROM #sDataSet_SetUsrSMSGroupSet AS dsssgs2) + 1,
						0,
						'SMS_GRP_AGENTUPD',
						dsssgs.wAgentCodeIn,
						dsssgs.wCustomerRid,
						'SMS_UO',
						dsssgs.wStatus,
						dsssgs.wUpdBy,
						dsssgs.wUpdDt,
						'I'
						FROM #sDataSet_SetUsrSMSGroupSet dsssgs
						WHERE dsssgs.wSMSGrp = 'SMS_GRP_ACCOUNT' AND dsssgs.wOutputType = 'SMS_UO'
					END
				END
				
				

				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetUsrSMSGroupSet))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetUsrSMSGroupSet WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						INSERT INTO 
							[dbo].[eUsrSMSGroupSet](RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus,wUpdBy,wUpdDt)
						SELECT
								@sRowID, ds.wSMSGrp, ds.wAgentCodeIn, ds.wCustomerRid, ds.wOutputType, ds.wStatus,ds.wUpdBy,ds.wUpdDt
						FROM
							#sDataSet_SetUsrSMSGroupSet ds
						LEFT JOIN 
							dbo.mAgent ma ON ma.wAgentCodeIn = ds.wAgentCodeIn
						WHERE 
							wRowNum = @sLoopStart
						AND 
							ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS'

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetUsrSMSGroupSet where wRowNum = @sLoopStart) = 'U' BEGIN

       				
						UPDATE 
							ct
						SET
							wSMSGrp = tmp.wSMSGrp, wAgentCodeIn = tmp.wAgentCodeIn, wCustomerRid = tmp.wCustomerRid, wOutputType = tmp.wOutputType, wStatus = tmp.wStatus,
						    wUpdBy = tmp.wUpdBy, ct.wUpdDt = @sUpdDt					
						FROM
	            			[dbo].[eUsrSMSGroupSet] ct 
						INNER JOIN
	            			#sDataSet_SetUsrSMSGroupSet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetUsrSMSGroupSet where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						UPDATE 
							ct
						SET	
							ct.wStatus = 'T',
							ct.wUpdBy = tmp.wUpdBy, 
							ct.wUpdDt = @sUpdDt
						FROM 							
	            			[dbo].[eUsrSMSGroupSet] ct 
						INNER JOIN
	            			#sDataSet_SetUsrSMSGroupSet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END

				IF ISNULL(@sAgentCodeIn,'') <> '' AND (SELECT COUNT(1) FROM #tmpSMSGrp) > 0 BEGIN
					UPDATE tsg SET 
						tsg.APP_UO_New = appuo.wStatus, tsg.SMS_UO_New = smsuo.wStatus
					FROM  #tmpSMSGrp AS tsg
					LEFT JOIN dbo.eUsrSMSGroupSet AS smsuo ON smsuo.wAgentCodeIn = tsg.AgentCodeIn AND smsuo.wOutputType = 'SMS_UO' AND smsuo.wSMSGrp = tsg.SMSGrp
					LEFT JOIN dbo.eUsrSMSGroupSet AS appuo ON appuo.wAgentCodeIn = tsg.AgentCodeIn AND appuo.wOutputType = 'APP_UO' AND appuo.wSMSGrp = smsuo.wSMSGrp

					IF (SELECT COUNT(1) FROM #tmpSMSGrp sg WHERE ISNULL(sg.APP_UO_New,'A') <> ISNULL(sg.APP_UO_Old,'A') OR ISNULL(sg.SMS_UO_New,'A') <> ISNULL(sg.SMS_UO_Old,'A')) > 0 BEGIN
					
						SET @sSMSGrpSetChangedLstJson = (
							SELECT SMSGrp,APP_UO_New,APP_UO_Old,SMS_UO_New,SMS_UO_Old FROM #tmpSMSGrp AS tsg FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

						DECLARE @sCageCodeIn VARCHAR(14)
						SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn FROM dbo.mCage AS mc WHERE mc.wCompNo = @pMainCompNo AND mc.wStatus = 'A'

						INSERT #tmpHdr
						(
						    pSMSType,
						    pAgentCodeIn,
						    pCompNo,
						    pCageCodeIn,
						    pUpdBy,
						    pAuthBy,
						    pUpdDT,
						    pSMSGrpSetChangedLst
						)
						SELECT 'AGENT_SMSGROUPSET_CHANGE', @sAgentCodeIn, @pMainCompNo, @sCageCodeIn, ma.wUpdBy, ma.wAuthBy, @sUpdDt AS wUpdDt, @sSMSGrpSetChangedLstJson
						FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @sAgentCodeIn

						SET @sJsonRequest = (SELECT pSMSType,
								pAgentCodeIn,
								pCompNo,
								pCageCodeIn,
								pUpdBy,
								pAuthBy,
								pUpdDT,
								(SELECT SMSGrp,APP_UO_New,APP_UO_Old,SMS_UO_New,SMS_UO_Old FROM #tmpSMSGrp AS tsg FOR JSON PATH) AS pSMSGrpSetChangedLst
							FROM #tmpHdr
							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
			
						DECLARE @sSMSQueProcsXML XML
						IF ISNULL(@sJsonRequest,'') <> '' BEGIN
							SET @sSMSQueProcsXML = (SELECT 0 AS RowID, @pMainCompNo AS CompNo, 'AGENT_SMSGROUPSET_CHANGE' AS SMSType, CAST(@sAgentCodeIn AS BIGINT) AS ReferRID, '' AS UUID,
								@sJsonRequest AS JsonRequest, '' AS JsonContent, 'O' AS RecStatus, @sUpdDt AS CrtDT, ma.wUpdBy AS CrtBy, @sUpdDt AS UpdDT, ma.wUpdBy AS UpdBy, '' AS Response, 5 AS Priority, @sUpdDt AS ActionDT
								FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @sAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet')
							)

							EXEC sunerp.spa.SetSMSQueProcs @pXML = @sSMSQueProcsXML,                 -- xml
							                               @pActionType = 'I',            -- char(1)
							                               @pMainCompNo = @pMainCompNo,             -- int
							                               @pTestMode = 0,               -- int
							                               @pIsReturnRID = 'N',           -- char(1)
							                               @pNonceToken = '',            -- varchar(64)
							                               @pErrCode = @pErrCode OUTPUT, -- int
							                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
						END
					END
				END
			

			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetUsrSMSGroupSet
			END
	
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
	END
GO
