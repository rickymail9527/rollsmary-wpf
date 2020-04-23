SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****135- eForeignTranDtlInOut ****/
	 CREATE PROCEDURE [spa].[SetForeignTranDtlInOut]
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
	       @sThisTableName			VARCHAR(50) = 'eForeignTranDtlInOut', -- For RowID
	    	  @sBeginTranCount			INT = 0,
	       @sRecCount				INT = 0,
	       @sRuningIndex			INT = 1,
	       @sRowID					BIGINT = 0,
	       @sDocHandle				INT,
		  @sLoopStart				INT = 1,
		  @sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    --select * from @sReturnRowID return;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eForeignTranDtlInOut
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wForeignTranDtlRID bigint,wCurDateTime datetime2(7),wInOutType varchar(5),wAmount numeric(18, 4),
	                    wCustFxRate numeric(18, 4),wCustFxRateDiv numeric(18, 4),wCustToCompFxRate numeric(18, 4),wCustToCompFxRateDiv numeric(12,6),wRemark nvarchar(500),
	                    wUpdBy bigint,wUpdDt datetime2(7),wCustomerRID bigint,wCustExtID nvarchar(25),wCustExtName nvarchar(50),
	                    wForeignTourNo varchar(20),wCustName nvarchar(50),wCustToForeignSiteFxRate numeric(12,6),wCustToForeignSiteFxRateDiv numeric(12,6),wExpType varchar(5), RecordState VARCHAR(1)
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
		  WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
		  BEGIN

			 IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'I' BEGIN

				-- MAIN Logic here, example here is inserting dataset to eForeignTranDtlInOut
				INSERT INTO 
					[dbo].[eForeignTranDtlInOut](wForeignTranDtlRID,wCurDateTime,wInOutType,wAmount,
	                    wCustFxRate,wCustFxRateDiv,wCustToCompFxRate,wCustToCompFxRateDiv,wRemark,
	                    wUpdBy,wUpdDt,wCustomerRID,wCustExtID,wCustExtName,
	                    wForeignTourNo,wCustName,wCustToForeignSiteFxRate,wCustToForeignSiteFxRateDiv,wExpType)
				SELECT
	            	    -- Can use dbo.fnGetAllFieldNameInTable('eForeignTranDtlInOut','','N','N','N','') to get below string
					wForeignTranDtlRID,wCurDateTime,wInOutType,wAmount,
	                    wCustFxRate,wCustFxRateDiv,wCustToCompFxRate,wCustToCompFxRateDiv,wRemark,
	                    wUpdBy,wUpdDt,wCustomerRID,wCustExtID,wCustExtName,
	                    wForeignTourNo,wCustName,wCustToForeignSiteFxRate,wCustToForeignSiteFxRateDiv,wExpType
				FROM
					#sDataSet
				WHERE
					wRowNum =  @sLoopStart

				UPDATE ds
				SET RowID = SCOPE_IDENTITY()
				FROM #sDataSet ds
				WHERE wRowNum = @sLoopStart

			 END
			 ELSE IF (SELECT RecordState FROM #sDataSet where wRowNum = @sLoopStart) = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
				SET
	            	    -- Can use dbo.fnGetAllFieldNameInTable('eForeignTranDtlInOut','','N','N','Y','tmp') to get below string
				    wForeignTranDtlRID = tmp.wForeignTranDtlRID,
				    wCurDateTime = tmp.wCurDateTime,
				    wInOutType = tmp.wInOutType,
				    wAmount = tmp.wAmount,
				    wCustFxRate = tmp.wCustFxRate,
				    wCustFxRateDiv = tmp.wCustFxRateDiv,
				    wCustToCompFxRate = tmp.wCustToCompFxRate,
				    wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
				    wRemark = tmp.wRemark,
				    wUpdBy = tmp.wUpdBy,
				    wUpdDt = tmp.wUpdDt,
				    wCustomerRID = tmp.wCustomerRID,
				    wCustExtID = tmp.wCustExtID,
				    wCustExtName = tmp.wCustExtName,
				    wForeignTourNo = tmp.wForeignTourNo,
				    wCustName = tmp.wCustName,
				    wCustToForeignSiteFxRate = tmp.wCustToForeignSiteFxRate,
				    wCustToForeignSiteFxRateDiv = tmp.wCustToForeignSiteFxRateDiv,
				    wExpType = tmp.wExpType
				 FROM
	            	    [dbo].[eForeignTranDtlInOut] ct 
				 INNER JOIN
	            	    #sDataSet tmp ON ct.RowID = tmp.RowID
			 END
			 ELSE IF (SELECT RecordState FROM #sDataSet where wRowNum = @sLoopStart) = 'D' BEGIN
	        			
				DELETE 
				    [dbo].[eForeignTranDtlInOut] 
				WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        			
			END
				SET @sLoopStart = @sLoopStart + 1;
  
			END
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet
				
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet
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
