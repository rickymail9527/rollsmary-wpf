SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetGiftTranRedemption]
	(
		/*
			禮品管理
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
	        @sThisTableName			VARCHAR(50) = 'eGiftTranRedemption', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sLoopStart				INT = 1,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eGiftTranRedemption
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetGiftTranRedemption
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), wEventDtlRid BIGINT, wGiftRid BIGINT, wValue NUMERIC(18,4), wUpdBy BIGINT, wUpdDt DATETIME2, wIsVoid CHAR(1), RecordState VARCHAR(1)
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetGiftTranRedemption))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetGiftTranRedemption WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT		
				
					UPDATE ds SET ds.RowID = @sRowID FROM #sDataSet_SetGiftTranRedemption ds WHERE wRowNum = @sLoopStart

				-- MAIN Logic here, example here is inserting dataset to eGiftTranRedemption
					INSERT INTO 
						[dbo].[eGiftTranRedemption](RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid)
					SELECT
						-- Can use dbo.fnGetAllFieldNameInTable('eGiftTranRedemption','','N','N','N','') to get below string
						RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid
					FROM
						#sDataSet_SetGiftTranRedemption
					WHERE 
						wRowNum = @sLoopStart
				----------------------------------------------------------------------------------------------------------------------------------------
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetGiftTranRedemption where wRowNum = @sLoopStart) = 'U' BEGIN
					-- Comment field(s) not allow to update
					-- For exmaple Here, wCashChip & wNNChip is not allowed to update
					UPDATE 
						ct
				    SET
				    	-- Can use dbo.fnGetAllFieldNameInTable('eGiftTranRedemption','','N','N','Y','tmp') to get below string
						RowID = tmp.RowID, wCurDateTime = tmp.wCurDateTime, wAgentCodeIn = tmp.wAgentCodeIn, wEventDtlRid = tmp.wEventDtlRid, wGiftRid = tmp.wGiftRid, wValue = tmp.wValue, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wIsVoid = tmp.wIsVoid
				    FROM
				    	[dbo].[eGiftTranRedemption] ct 
				    INNER JOIN
				    	#sDataSet_SetGiftTranRedemption tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetGiftTranRedemption where wRowNum = @sLoopStart) = 'D' BEGIN
							
					UPDATE 
						ct
				    SET
						wIsVoid = 'Y', wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
				    FROM
				    	[dbo].[eGiftTranRedemption] ct 
				    INNER JOIN
				    	#sDataSet_SetGiftTranRedemption tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
					----------------------------------------------------------------------------------------------------------------------------------------
				END
				Set @sLoopStart = @sLoopStart + 1
			END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT  RowID = RowID
                FROM    #sDataSet_SetGiftTranRedemption;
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
