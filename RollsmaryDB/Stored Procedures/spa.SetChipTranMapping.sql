SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetChipTranMapping]
	(
		/*
			存單 一對多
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
	        @sThisTableName			VARCHAR(50) = 'eChipTranMapping', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart	INT = 1
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eIOUTranSource
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetChipTranMapping
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wChipTranRid BIGINT, wType VARCHAR(10), wRefRid BIGINT, wRefNo VARCHAR(20), RecordState VARCHAR(1)
	    )		
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetChipTranMapping))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetChipTranMapping WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo,	@sThisTableName, @sRowID OUTPUT 		        
				
						UPDATE #sDataSet_SetChipTranMapping
						SET RowID = @sRowID
						WHERE wRowNum = @sLoopStart

						-- MAIN Logic here, example here is inserting dataset to eIOUTranSource
						INSERT INTO 
							[dbo].[eChipTranMapping](RowID,wChipTranRid,wType,wRefRid,wRefNo)
						SELECT
	            			-- Can use dbo.fnGetAllFieldNameInTable('eChipTranMapping','','N','N','N','') to get below string
							RowID,wChipTranRid,wType,wRefRid,wRefNo
						FROM
							#sDataSet_SetChipTranMapping
						WHERE wRowNum = @sLoopStart
				
					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetChipTranMapping where wRowNum = @sLoopStart) = 'U' BEGIN
	        			-- Comment field(s) not allow to update
	        			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE 
							ct
						SET
	            			-- Can use dbo.fnGetAllFieldNameInTable('eIOUTranSource','','N','N','Y','tmp') to get below string
							wChipTranRid = tmp.wChipTranRid, wType = tmp.wType, wRefRid = tmp.wRefRid, wRefNo = tmp.wRefNo
						FROM
	            			[dbo].[eChipTranMapping] ct 
						INNER JOIN
	            			#sDataSet_SetChipTranMapping tmp ON ct.RowID = tmp.RowID
						WHERE tmp.wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetChipTranMapping where wRowNum = @sLoopStart) = 'D' BEGIN
				
						DELETE etr	 
						from eChipTranMapping etr
						left join #sDataSet_SetChipTranMapping tmp on tmp.RowID = etr.RowID
						where tmp.wRowNum = @sLoopStart	
				
					END

					Set @sLoopStart = @sLoopStart + 1
				END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT  RowID = RowID
                FROM    #sDataSet_SetChipTranMapping;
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
