SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****127- eCreditControl ****/
	 CREATE PROCEDURE [spa].[SetCreditControlTmpCredit]
	(
	 	@pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCreditControlTmpCredit', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sNow					DATETIME2,
	        @sDocHandle				INT
	        
			SET @sNow = dbo.fnUTC8Now() 
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wDate DATE,
			wShift CHAR(1),wPeriodCodeIn VARCHAR(14),wAgentCodeIn varchar(14),
	        wNoticeDate DATE,wCreditTmpAmt NUMERIC(18,4),wCreditLimitDate DATE,wCreditMarker NUMERIC(18,4),
			wRemark NVARCHAR(2000),
	        wUpdBy bigint,wUpdDt datetime2(7)
	                    
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				INSERT INTO dbo.eCreditControlTmpCredit
				        ( RowID ,wCompNo ,wCageCodeIn ,wCurDateTime ,wDate ,wShift ,
				          wPeriodCodeIn ,wAgentCodeIn ,wNoticeDate ,wCreditTmpAmt ,
				          wCreditLimitDate ,wCreditMarker ,wRemark ,wUpdBy ,wUpdDt
				        )
				
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControl','','N','N','N','') to get below string
					RowID ,wCompNo ,wCageCodeIn ,@sNow ,wDate ,wShift ,wPeriodCodeIn ,wAgentCodeIn ,
					wNoticeDate ,wCreditTmpAmt ,wCreditLimitDate ,wCreditMarker ,wRemark ,wUpdBy ,@sNow
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControl','','N','N','Y','tmp') to get below string
						wCompNo =tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn ,wDate = tmp.wDate ,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
				          wPeriodCodeIn = tmp.wPeriodCodeIn ,wAgentCodeIn = tmp.wAgentCodeIn,wNoticeDate = tmp.wNoticeDate ,wCreditTmpAmt = tmp.wCreditTmpAmt,
				          wCreditLimitDate = tmp.wCreditLimitDate,wCreditMarker = tmp.wCreditMarker,wRemark = tmp.wRemark ,wUpdBy = tmp.wUpdBy ,wUpdDt = @sNow
	            FROM
	            	[dbo].[eCreditControlTmpCredit] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCreditControl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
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
