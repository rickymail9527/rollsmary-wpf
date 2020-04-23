SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetVIPService] (
		@pXML		    XML,
		@pXML_Dtl		XML,
	    @pMainCompNo	INT,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPService', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
			@sRowID_Dtl				BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
			@sStatus_Org			char(1),
			@sStatus				char(1),
			@sAuditLog				nvarchar(50)
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	--	RETURN SELECT * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_VIPService
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,
			wCompNo INT,
			wLatitude numeric(11, 6),
			wLongitude numeric(11, 6),
			wPublicIP VARCHAR(20),
			wAgentCodeIn VARCHAR(14),
			wInTouchType varchar(20),
			wServiceCategory varchar(20),
			wServiceSubCategory varchar(20),
			wRollTranNo varchar(14),
			wCurDateTime DATETIME2(7),
			wRemark nvarchar(200),
			wStatus CHAR(1),
			wUpdDt DATETIME2(7),
			wUpdBy BIGINT,
			wIsCrossborder CHAR(1),
			wRecordDatetime DATETIME2(7),
			wIsAPI CHAR(1),
			wUsrRid BIGINT
	    )
		
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML_Dtl
		 SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_VIPService_Dtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			 RowID BIGINT,
			 wVIPServiceRid BIGINT,
			 wStatus CHAR(1),
			 wRemark NVARCHAR(400),
			 wAuditLog NVARCHAR(50),
			 wUpdDt DATETIME2(7),
			 wUpdBy BIGINT
	    )

		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_VIPService))
				BEGIN
					IF (@pActionType = 'I')
					BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

							UPDATE #sDataSet_VIPService SET RowID = @sRowID, [wCurDateTime] = GETDATE(), wUpdDt = GETDATE() WHERE wRowNum = @sLoopStart

							INSERT INTO [dbo].eVIPService (
							[RowID],
							[wCompNo],
							[wLatitude],
							[wLongitude],
							[wPublicIP],
							[wAgentCodeIn],
							[wInTouchType],
							[wServiceCategory],
							[wServiceSubCategory],
							[wRollTranNo]
							,[wCurDateTime],
							[wUpdDt],
							[wUpdBy],
							[wIsCrossborder],
							[wRecordDatetime],
							[wIsAPI],[wUsrRid])
							SELECT [RowID],[wCompNo],[wLatitude],[wLongitude],[wPublicIP],[wAgentCodeIn],[wInTouchType],[wServiceCategory],[wServiceSubCategory],[wRollTranNo]
							,[wCurDateTime],[wUpdDt],[wUpdBy],[wIsCrossborder],[wRecordDatetime],[wIsAPI],wUsrRid
							FROM #sDataSet_VIPService 
							WHERE wRowNum = @sLoopStart

							EXEC spa.GetRowId @pMainCompNo, 'eVIPServiceDtl', @sRowID_Dtl OUTPUT
							UPDATE #sDataSet_VIPService_Dtl SET [wUpdDt] = GETDATE() WHERE wRowNum = @sLoopStart

						--insert dummy record for eVIPServiceDtl
						--INSERT INTO [dbo].[eVIPServiceDtl] 
						--	SELECT @sRowID_Dtl,@sRowID,'P',N'新增服務項目記錄',[wUpdDt],[wUpdBy]
						--	FROM #sDataSet_VIPService_Dtl 
						--	WHERE wRowNum = @sLoopStart

							EXEC spa.GetRowId @pMainCompNo, 'eVIPServiceDtl', @sRowID_Dtl OUTPUT
							INSERT INTO [dbo].[eVIPServiceDtl]
							(
							    [RowID],
							    [wVIPServiceRid],
							    [wStatus],
							    [wRemark],
							    [wAuditLog],
							    [wUpdDt],
							    [wUpdBy]
							)
							SELECT @sRowID_Dtl,@sRowID,[wStatus],[wRemark],N'新增服務項目記錄',[wUpdDt],[wUpdBy]
							FROM #sDataSet_VIPService_Dtl 
							WHERE wRowNum = @sLoopStart

                       END
					ELSE IF (@pActionType = 'U') BEGIN
					--VIP Service
						UPDATE #sDataSet_VIPService SET [wUpdDt] = GETDATE() WHERE wRowNum = @sLoopStart

						UPDATE 
							eTarget
						SET
							[wCompNo] = eTmp.[wCompNo],
							[wLatitude] = eTmp.[wLatitude],
							[wLongitude] = eTmp.[wLongitude],
							[wPublicIP] = eTmp.[wPublicIP],
							[wAgentCodeIn] = eTmp.[wAgentCodeIn],
							[wInTouchType] = eTmp.[wInTouchType],
							[wServiceCategory] = eTmp.[wServiceCategory],
							[wServiceSubCategory] = eTmp.[wServiceSubCategory],
							[wRollTranNo] = eTmp.[wRollTranNo],
							--[wCurDateTime] = eTmp.[wCurDateTime],
							[wUpdDt] = GETDATE(),
							[wUpdBy]= eTmp.[wUpdBy],
							[wIsCrossborder] = etmp.[wIsCrossborder],
							[wIsAPI] = eTmp.wIsAPI,
							[wUsrRid] = etmp.wUsrRid,
							[wRecordDatetime] = etmp.wRecordDatetime
						FROM
							eVIPService eTarget INNER JOIN #sDataSet_VIPService eTmp ON eTarget.RowID = eTmp.RowID

							--VIP Service DTL

							SELECT TOP 1 @sStatus_Org = wStatus 
							FROM eVIPServiceDtl 
							WHERE wVIPServiceRid = (SELECT [wVIPServiceRid] FROM #sDataSet_VIPService_Dtl WHERE wRowNum = @sLoopStart) 
							ORDER BY wUpdDt desc

							SELECT @sStatus = wStatus FROM #sDataSet_VIPService_Dtl WHERE wRowNum = @sLoopStart

							IF @sStatus_Org = @sStatus
								SET @sAuditLog = N'修改服務內容';
							ELSE
								SET @sAuditLog = N'更新狀態';

							UPDATE #sDataSet_VIPService_Dtl SET [wUpdDt] = GETDATE() WHERE wRowNum = @sLoopStart

							EXEC spa.GetRowId @pMainCompNo, 'eVIPServiceDtl', @sRowID_Dtl OUTPUT

							INSERT INTO [dbo].[eVIPServiceDtl]
							(
							    [RowID],
							    [wVIPServiceRid],
							    [wStatus],
							    [wRemark],
							    [wAuditLog],
							    [wUpdDt],
							    [wUpdBy]
							)
							SELECT @sRowID_Dtl,[wVIPServiceRid],[wStatus],[wRemark],@sAuditLog,[wUpdDt],[wUpdBy]
							FROM #sDataSet_VIPService_Dtl 
							WHERE wRowNum = @sLoopStart
						
						IF(@@ROWCOUNT = 0) RAISERROR ('Row ID not found', 16, 1);	

					END
					ELSE IF (@pActionType = 'D') BEGIN
						--UPDATE 
						--	eTarget
						--SET
						--	wStatus = 'LEFT'
						--FROM
						--	eVIPRollTranInTouch eTarget INNER JOIN #sDataSet_SetVIPRollTranInTouch eTmp ON eTarget.RowID = eTmp.RowID
						RAISERROR ('Deleted operation is not allowed', 16, 1);	
					END
					Set @sLoopStart = @sLoopStart + 1
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_VIPService

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

			--RETURN 0
			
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
