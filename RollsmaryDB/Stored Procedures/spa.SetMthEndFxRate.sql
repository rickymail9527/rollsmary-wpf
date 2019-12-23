SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetMthEndFxRate]
	(
	    @pXML		    XML,
		@pSettlePeriod	VARCHAR(6),
		@pLocationGrp	VARCHAR(15),
		@pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
		@pType			VARCHAR(20),
		@pNonceToken	VARCHAR(64),
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eMthEndFxRate', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID return
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBPlayTranAgent
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint, wType varchar(20), wYearMth varchar(6), wCurrCode varchar(3), wToCurrCode varchar(3), wFxRate NUMERIC(12,6), wFxRateDivide NUMERIC(12,6), wFxRateDaily NUMERIC(12,6), wFxRateDivideDaily NUMERIC(12,6), 
			wUpdBy bigint, wUpdDt datetime2(7), wLocationGrp varchar(15), RecordState VARCHAR(1)
	    )
	    
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END	        

			if @pActionType = 'I' begin
				DELETE 
					ct 
				FROM 
					[dbo].[eMthEndFxRate] ct 
				where
					ct.wYearMth = @pSettlePeriod
					and ct.wLocationGrp = @pLocationGrp
					AND ct.wType = @pType
			end

			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
			BEGIN

				IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'I'  BEGIN
					-- Set RowID by Sequence
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					-- MAIN Logic here, example here is inserting dataset to eBPlayTranAgent
					INSERT INTO 
						[dbo].[eMthEndFxRate]
						(RowID, wType, wYearMth, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wUpdBy, wUpdDt, wLocationGrp, wLineGrp)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranAgent','','N','N','N','') to get below string
						@sRowID, @pType, wYearMth, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wUpdBy, wUpdDt = @sNow, wLocationGrp, ''
					FROM
						#sDataSet
					WHERE
						wRowNum = @sLoopStart
							
						
					UPDATE ds
					SET RowID = @sRowID
					FROM #sDataSet ds
					WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'U'  BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
					UPDATE 
						ct
					SET
	            		-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranAgent','','N','N','Y','tmp') to get below string
						wYearMth = tmp.wYearMth, 
						wType = tmp.wType,
						wCurrCode = tmp.wCurrCode, 
						wToCurrCode = tmp.wToCurrCode, 
						wFxRate = tmp.wFxRate, 
						wFxRateDivide = tmp.wFxRateDivide, 
						wFxRateDaily = tmp.wFxRateDaily, 
						wFxRateDivideDaily = tmp.wFxRateDivideDaily, 
						wUpdBy = tmp.wUpdBy,
						wUpdDt = @sNow,
						wLocationGrp = tmp.wLocationGrp,
						wLineGrp = ''
					FROM
	            		[dbo].[eMthEndFxRate] ct 
					INNER JOIN
	            		#sDataSet tmp ON ct.RowID = tmp.RowID
				END					
	  
				SET @sLoopStart = @sLoopStart + 1                  
	
			END
  
  				
			-- Return RowID affected
			SELECT
	        	RowID
			FROM
	        	#sDataSet    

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
