SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCompanyPublicIP] (
		@pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mCompanyPublicIP', -- For RowID
	    	@sBeginTranCount		INT = 0,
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
	    

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetCompanyPublicIP
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wCompNo int,
			wSitePublicIP varchar(15),
			wStatus char(1),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			wCurDateTime datetime2(7),
			RecordState VARCHAR(1)
	    )
		

			    
	    BEGIN TRY
			--SELECT * FROM #sDataSet_SetCompanyPublicIP

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCompanyPublicIP))
				BEGIN
					IF (SELECT RecordState FROM #sDataSet_SetCompanyPublicIP WHERE wRowNum = @sLoopStart) = 'I' BEGIN
						INSERT INTO 
							[dbo].[mCompanyPublicIP](wCompNo,wSitePublicIP,wStatus,wUpdBy,wUpdDt,wCurDateTime)
						SELECT
								wCompNo,wSitePublicIP,wStatus,wUpdBy,
								wUpdDt,wCurDateTime
						FROM
							#sDataSet_SetCompanyPublicIP 
						WHERE 
							wRowNum = @sLoopStart
					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompanyPublicIP where wRowNum = @sLoopStart) = 'U' BEGIN

					--select * from mcompanypublicIP
						UPDATE 
							cpIP
						SET
							wCompNO = DatacpIP.wCompNo,
							wSitePublicIP = DatacpIP.wSitePublicIP,
							wStatus = DatacpIP.wStatus,
							wUpdBy = DatacpIP.wUpdBy,
							wUpdDt = GETDATE(),
							wCurDateTime = DatacpIP.wCurDateTime
						FROM
							mCompanyPublicIP cpIP INNER JOIN #sDataSet_SetCompanyPublicIP DatacpIP ON cpIP.RowID = DatacpIP.RowID
					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompanyPublicIP where wRowNum = @sLoopStart) = 'D' BEGIN
						UPDATE 
							cpIP
						SET
							wStatus = 'T'
						FROM
							mCompanyPublicIP cpIP INNER JOIN #sDataSet_SetCompanyPublicIP DatacpIP ON cpIP.RowID = DatacpIP.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetCompanyPublicIP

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
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
END

GO
