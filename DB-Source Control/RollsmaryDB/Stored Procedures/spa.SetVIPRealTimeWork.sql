SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetVIPRealTimeWork] (
		@pXML		    XML,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
/*
	declare @xml xml
	set @xml=convert(xml,N'<DataSet><Record RowID="0" wLatitude="1234.1234567" wLongitude="1234.2345678" wPublicIP="202.1.1.2" wCurDateTime="2018-08-16 09:15:07.451612" wUpdDt="2018-08-16 09:15:07.451612" wUpdBy="1000001575" wIsAPI="Y" wUsrRid="1000001575"/></DataSet>')

	exec [spa].[SetVIPRealTimeWork] @xml, I,0,''
	select * from eVIPRollTranInTouch
*/
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPRealTimeWork', -- For RowID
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
	    	#sDataSet_SetVIPRealTimeWork
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT,
                wLatitude numeric(11, 6),
                wLongitude numeric(11, 6),
                wPublicIP varchar(20),
                wCurDateTime datetime2(7),
                wUpdDt datetime2(7),
                wUpdBy bigint,
                wIsAPI char(1),
				wUsrRid BIGINT
	    )
		    
		
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetVIPRealTimeWork))
				BEGIN
					IF (@pActionType = 'I')
					BEGIN
							EXEC spa.GetRowId null, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetVIPRealTimeWork SET RowID = @sRowID, wCurDateTime = GETDATE() WHERE wRowNum = @sLoopStart

							INSERT INTO [dbo].[eVIPRealTimeWork](
									RowID ,
                                   wLatitude ,
                                   wLongitude ,
                                   wPublicIP ,
                                   wCurDateTime ,
                                   wUpdDt ,
                                   wUpdBy ,
                                   wIsAPI ,
                                   wUsrRid
							)
							SELECT 
								RowID,
								wLatitude ,
								wLongitude ,
								wPublicIP ,
								wCurDateTime ,
								wUpdDt ,
								wUpdBy ,
								wIsAPI,
								wUsrRid
							FROM #sDataSet_SetVIPRealTimeWork 
							WHERE wRowNum = @sLoopStart
                       END
					ELSE IF (@pActionType = 'U') BEGIN
						UPDATE 
							eTarget
						SET
							wLatitude = eTmp.wLatitude,
							wLongitude = eTmp.wLongitude,
							wPublicIP = eTmp.wPublicIP,
							--wCurDateTime = eTmp.wCurDateTime,
							wUpdDt = GETDATE(),
							wUpdBy = eTmp.wUpdBy,
							wIsAPI = etmp.wIsAPI,
							wUsrRid = etmp.wUsrRid
						FROM
							[eVIPRealTimeWork] eTarget INNER JOIN #sDataSet_SetVIPRealTimeWork eTmp ON eTarget.RowID = eTmp.RowID

						IF(@@ROWCOUNT = 0) RAISERROR ('Row ID not found', 16, 1);	

					END
					ELSE IF (@pActionType = 'D') BEGIN
						RAISERROR ('Deleted operation is not allowed', 16, 1);	
					END
					Set @sLoopStart = @sLoopStart + 1
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetVIPRealTimeWork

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

		IF OBJECT_ID('tempdb..#sDataSet_SetVIPRealTimeWork') IS NOT NULL
			DROP TABLE #sDataSet_SetVIPRealTimeWork
END


GO
