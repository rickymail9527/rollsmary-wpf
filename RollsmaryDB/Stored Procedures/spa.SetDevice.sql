SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****40- mDevice ****/
	 CREATE PROCEDURE [spa].[SetDevice]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT			OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mDevice', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    
		--Select * from @sReturnRowID
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mDevice
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wDeviceID varchar(50),wCompNo int, wCageCodeIn varchar(14),wUsageType varchar(50),wDeviceType varchar(50),
	        wRemarks nvarchar(100), wCurDateTime datetime2, wUpdBy bigint, wUpdDt datetime2, wStatus char(1)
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
				
				-- MAIN Logic here, example here is inserting dataset to mDevice
				--SET IDENTITY_INSERT [dbo].[mDevice] ON;
				INSERT INTO 
					[dbo].[mDevice](RowID, wDeviceID, wCompNo, wCageCodeIn,wUsageType,wDeviceType,
									wRemarks, wCurDateTime, wUpdBy, wUpdDt, wStatus)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mDevice','','N','N','N','') to get below string
					RowID, wDeviceID, wCompNo, wCageCodeIn,wUsageType,wDeviceType,
					wRemarks, wCurDateTime, wUpdBy, wUpdDt, wStatus
				FROM
					#sDataSet
				--SET IDENTITY_INSERT [dbo].[mDevice] OFF;
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mDevice','','N','N','Y','tmp') to get below string
				wDeviceID = tmp.wDeviceID,
				wCompNo = tmp.wCompNo,
				wCageCodeIn = tmp.wCageCodeIn,
				wUsageType = tmp.wUsageType,
				wDeviceType = tmp.wDeviceType,
				wRemarks = tmp.wRemarks,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,
				wStatus = tmp.wStatus
	            FROM
	            	[dbo].[mDevice] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	
			-- Return RowID affected
			SELECT TOP 1 @pReturnRID = RowID
				FROM #sDataSet;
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
