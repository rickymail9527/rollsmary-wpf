SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetEventGift]
	(
		/*
			活動管理
		*/
		
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1) ,		-- Y | N
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eEventGift', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sLoopStart				INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					datetime2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eEventGift
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEventGift
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wEventDtlRid BIGINT, wGiftRid BIGINT, wValue NUMERIC(18,4), wQuantity INT, wUsedQuantity INT, wStatus CHAR(1), wIsVoid CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1)
	    )		
	    
	    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetEventGift))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetEventGift WHERE wRowNum = @sLoopStart) = 'I' BEGIN
  		        
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT		
				
					UPDATE ds SET ds.RowID = @sRowID FROM #sDataSet_SetEventGift ds WHERE wRowNum = @sLoopStart

					INSERT INTO 
						[dbo].[eEventGift](RowID, wCurDateTime, wEventDtlRid, wGiftRid, wValue, wQuantity, wUsedQuantity, wStatus, wIsVoid, wUpdBy, wUpdDt)
					SELECT
						RowID, @sNow, wEventDtlRid, wGiftRid, wValue, wQuantity, wUsedQuantity, wStatus, wIsVoid, wUpdBy, @sNow
					FROM
						#sDataSet_SetEventGift
					WHERE 
						wRowNum = @sLoopStart
					----------------------------------------------------------------------------------------------------------------------------------------
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetEventGift where wRowNum = @sLoopStart) = 'U' BEGIN

					UPDATE 
						ct
					SET
						RowID = tmp.RowID, wCurDateTime = tmp.wCurDateTime, wEventDtlRid = tmp.wEventDtlRid, wGiftRid = tmp.wGiftRid, wValue = tmp.wValue, wQuantity = tmp.wQuantity, wUsedQuantity = tmp.wUsedQuantity, wStatus = tmp.wStatus, wIsVoid = tmp.wIsVoid, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
					FROM
	            		[dbo].[eEventGift] ct 
					INNER JOIN
	            		#sDataSet_SetEventGift tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart  

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetEventGift where wRowNum = @sLoopStart) = 'D' BEGIN
						
					UPDATE 
						ct
					SET
						wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
					FROM
	            		[dbo].[eEventGift] ct 
					INNER JOIN
	            		#sDataSet_SetEventGift tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart  
					----------------------------------------------------------------------------------------------------------------------------------------
				END
	
				Set @sLoopStart = @sLoopStart + 1

			END

			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT  RowID
                FROM    #sDataSet_SetEventGift;
            END;
				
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
