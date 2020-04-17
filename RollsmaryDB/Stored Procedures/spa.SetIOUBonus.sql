SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****4- eIOUBonus ****/
	 CREATE PROCEDURE [spa].[SetIOUBonus]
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
	        @sThisTableName			VARCHAR(50) = 'eIOUBonus', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eIOUBonus
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wRollTranNo varchar(14),wDiffAmt numeric(18, 6),wHoldAgentCodeIn varchar(14),wHoldDatetime datetime2(7),
	                    wCompleteDatetime datetime2(7),wCompleteYear varchar(4),wCompleteMonth varchar(2),wStatus char(1),wPartialPercentage numeric(5, 2),
	                    wShareRolling numeric(18, 6),wIOURolling numeric(18, 6),wCIOURolling numeric(18, 6),wUpdBy bigint,wUpdDt datetime2(7),
	                    wCurrCode varchar(3),wFxRate numeric(12, 6)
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
				
				-- MAIN Logic here, example here is inserting dataset to eIOUBonus
				INSERT INTO 
					[dbo].[eIOUBonus](RowID,wRollTranNo,wDiffAmt,wHoldAgentCodeIn,wHoldDatetime,
	                    wCompleteDatetime,wCompleteYear,wCompleteMonth,wStatus,wPartialPercentage,
	                    wShareRolling,wIOURolling,wCIOURolling,wUpdBy,wUpdDt,
	                    wCurrCode,wFxRate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUBonus','','N','N','N','') to get below string
					RowID,wRollTranNo,wDiffAmt,wHoldAgentCodeIn,wHoldDatetime,
	                    wCompleteDatetime,wCompleteYear,wCompleteMonth,wStatus,wPartialPercentage,
	                    wShareRolling,wIOURolling,wCIOURolling,wUpdBy,wUpdDt,
	                    wCurrCode,wFxRate
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUBonus','','N','N','Y','tmp') to get below string
	wRollTranNo = tmp.wRollTranNo,wDiffAmt = tmp.wDiffAmt,wHoldAgentCodeIn = tmp.wHoldAgentCodeIn,wHoldDatetime = tmp.wHoldDatetime,wCompleteDatetime = tmp.wCompleteDatetime,
	                    wCompleteYear = tmp.wCompleteYear,wCompleteMonth = tmp.wCompleteMonth,wStatus = tmp.wStatus,wPartialPercentage = tmp.wPartialPercentage,wShareRolling = tmp.wShareRolling,
	                    wIOURolling = tmp.wIOURolling,wCIOURolling = tmp.wCIOURolling,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wCurrCode = tmp.wCurrCode,
	                    wFxRate = tmp.wFxRate
	            FROM
	            	[dbo].[eIOUBonus] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eIOUBonus] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
