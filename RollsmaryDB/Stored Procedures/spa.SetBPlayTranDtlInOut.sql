SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****101- eBPlayTranDtlInOut ****/
	 CREATE PROCEDURE [spa].[SetBPlayTranDtlInOut]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eBPlayTranDtlInOut', -- For RowID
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
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBPlayTranDtlInOut
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetBPlayTranDtlInOut
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			--Select dbo.fnGetAllFieldNameInTable('eBPlayTranDtlInOut','','Y','N','N','')
			RowID BIGINT, wBPlayTranDtlRID BIGINT, wCurDateTime DATETIME2, wInOutType VARCHAR(5), wAmount NUMERIC(18, 4)
			, wCustFxRate NUMERIC(12, 6), wCustFxRateDiv NUMERIC(12, 6), wCustToCompFxRate NUMERIC(12, 6), wCustToCompFxRateDiv NUMERIC(12, 6)
			, wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCustomerRID BIGINT, wCustExtID NVARCHAR(30)
			, wCustExtName NVARCHAR(50), wRefNo VARCHAR(20), wCustName NVARCHAR(50), wCustToBPlaySiteFxRate NUMERIC(12, 6)
			, wCustToBPlaySiteFxRateDiv NUMERIC(12, 6), wExpType VARCHAR(5), RecordState VARCHAR(1)
	    )	    
    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetBPlayTranDtlInOut))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetBPlayTranDtlInOut WHERE wRowNum = @sLoopStart) = 'I' BEGIN
                    
						-- Set RowID by Sequence
						--UPDATE #sDataSet_SetBPlayTranDtlInOut SET RowID = 0;
						--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBPlayTranDtlInOut
						--WHILE @sRuningIndex <= @sRecCount BEGIN
						--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
						--	UPDATE #sDataSet_SetBPlayTranDtlInOut SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
						--	SET @sRuningIndex = @sRuningIndex + 1;
						--END    		        
				
						-- MAIN Logic here, example here is inserting dataset to eBPlayTranDtlInOut
						INSERT INTO 
							[dbo].[eBPlayTranDtlInOut](wBPlayTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate
							, wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv, wRemark, wUpdBy
							, wUpdDt, wCustomerRID, wCustExtID, wCustExtName, wRefNo, wCustName
							, wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wExpType)
						SELECT
	            			-- Can use select dbo.fnGetAllFieldNameInTable('eBPlayTranDtlInOut','','N','N','N','') to get below string
							wBPlayTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate
							, wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv, wRemark, wUpdBy
							, wUpdDt = @sNow, wCustomerRID, wCustExtID, wCustExtName, wRefNo, wCustName
							, wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wExpType
						FROM
							#sDataSet_SetBPlayTranDtlInOut
						WHERE
							wRowNum =  @sLoopStart           
							
						UPDATE ds
						SET RowID = SCOPE_IDENTITY()
						FROM #sDataSet_SetBPlayTranDtlInOut ds
						WHERE wRowNum = @sLoopStart
           

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlayTranDtlInOut where wRowNum = @sLoopStart) = 'U' BEGIN
	        			
						-- Comment field(s) not allow to update
	        			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE 
							ct
						SET
	            			-- Can use select dbo.fnGetAllFieldNameInTable('eBPlayTranDtlInOut','','N','N','Y','tmp') to get below string
								wBPlayTranDtlRID = tmp.wBPlayTranDtlRID, wCurDateTime = tmp.wCurDateTime, wInOutType = tmp.wInOutType
								, wAmount = tmp.wAmount, wCustFxRate = tmp.wCustFxRate, wCustFxRateDiv = tmp.wCustFxRateDiv
								, wCustToCompFxRate = tmp.wCustToCompFxRate, wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv
								, wRemark = tmp.wRemark, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wCustomerRID = tmp.wCustomerRID
								, wCustExtID = tmp.wCustExtID, wCustExtName = tmp.wCustExtName, wRefNo = tmp.wRefNo, wCustName = tmp.wCustName
								, wCustToBPlaySiteFxRate = tmp.wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv = tmp.wCustToBPlaySiteFxRateDiv
								, wExpType = tmp.wExpType
						FROM
	            			[dbo].[eBPlayTranDtlInOut] ct 
						INNER JOIN
	            			#sDataSet_SetBPlayTranDtlInOut tmp ON ct.RowID = tmp.RowID

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlayTranDtlInOut where wRowNum = @sLoopStart) = 'D' BEGIN
	        			
						DELETE [dbo].[eBPlayTranDtlInOut] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetBPlayTranDtlInOut);
	        			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
						--SET @pErrCode = 1;
						--RAISERROR ('Deleted operation is not allowed', 16, 1);

					END
  
					SET @sLoopStart = @sLoopStart + 1;                  
  
				END              
          	        
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtlInOut
				
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtlInOut
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtlInOut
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
