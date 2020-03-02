SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetVIPRollTranInTouch] (
		@pXML		    XML,
		@pMainCompNo	INT = 99,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
/*
	select * from eVIPRollTranInTouch
*/
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPRollTranInTouch', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
			@sSeq					INT = 0,
			@sRowCount				INT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--RETURN SELECT * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetVIPRollTranInTouch
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wCompNo BIGINT,
			wLatitude numeric(11, 6),
			wLongitude numeric(11, 6),
			wPublicIP VARCHAR(20),
			wRollTranNo VARCHAR(14),
			wSeq INT,
			wCurDateTime datetime2(7),
			wRemark nvarchar(200),
			wStatus CHAR(1),
			wUpdDt DATETIME2(7),
			wUpdBy BIGINT,
			wRecordDatetime DATETIME2(7),
			wIsAPI CHAR(1)
	    )
		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetVIPRollTranInTouch))
				BEGIN
					IF (@pActionType = 'I')
					BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetVIPRollTranInTouch SET RowID = @sRowID
							--, wRecordDatetime = GETDATE() 
							WHERE wRowNum = @sLoopStart

							SELECT @sSeq = ISNULL(MAX(wSeq),0) FROM [dbo].[eVIPRollTranInTouch] WHERE wRollTranNo = (SELECT TOP 1 wRollTranNo FROM #sDataSet_SetVIPRollTranInTouch 
				 			WHERE wRowNum = @sLoopStart)

							INSERT INTO [dbo].[eVIPRollTranInTouch]
							(
							    RowID,
							    wCompNo,
							    wLatitude,
							    wLongitude,
							    wPublicIP,
							    wRollTranNo,
							    wSeq,
							    wCurDateTime,
							    wRemark,
							    wStatus,
							    wUpdDt,
							    wUpdBy,
							    wRecordDatetime,
							    wIsAPI
							)
							SELECT RowID,wCompNo,wLatitude,wLongitude,wPublicIP,wRollTranNo,(@sSeq + 1),wCurDateTime,wRemark,wStatus, @sUpdDt, wUpdBy,wRecordDatetime,wIsAPI
							FROM #sDataSet_SetVIPRollTranInTouch 
							WHERE wRowNum = @sLoopStart

						--	UPDATE #sDataSet_SetVIPRollTranInTouch SET RowID = SCOPE_IDENTITY() WHERE wRowNum = @sLoopStart

                       END
					ELSE IF (@pActionType = 'U') BEGIN

						UPDATE #sDataSet_SetVIPRollTranInTouch SET wRecordDatetime = GETDATE() WHERE wRowNum = @sLoopStart

						UPDATE 
							eTarget
						SET
							wLatitude = eTmp.wLatitude,
							wLongitude = eTmp.wLongitude,
							wPublicIP = eTmp.wPublicIP,
							wCurDateTime = eTmp.wCurDateTime,
							--wRollTranNo = eTmp.wRollTranNo,
							--wSeq = eTmp.wSeq,
							wRemark = eTmp.wRemark,
							wStatus = eTmp.wStatus,
							wUpdDt = eTmp.wUpdDt,
							wUpdBy = eTmp.wUpdBy,
							wCompNo = eTmp.wCompNo,
							wRecordDatetime = etmp.wRecordDatetime,
							wIsAPI = etmp.wIsAPI
						FROM
							eVIPRollTranInTouch eTarget INNER JOIN #sDataSet_SetVIPRollTranInTouch eTmp ON eTarget.RowID = eTmp.RowID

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
	        	#sDataSet_SetVIPRollTranInTouch

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

			RETURN 0
			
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
	  		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_SetVIPRollTranInTouch') IS NOT NULL
			DROP TABLE #sDataSet_SetVIPRollTranInTouch
END










GO
