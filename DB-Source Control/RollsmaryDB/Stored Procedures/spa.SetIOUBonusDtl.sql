SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****131- eIOUBonusDtl ****/
	 CREATE PROCEDURE [spa].[SetIOUBonusDtl]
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
	        @sThisTableName			VARCHAR(50) = 'eIOUBonusDtl', -- For RowID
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
	    
	    --  eIOUBonusDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wRollTranNo varchar(14),wYearMth_Create varchar(6),wAgentCodeIn_Gain varchar(14),
	                    wRolling numeric(18, 6),wComm_Cash numeric(18, 6),wComm_IOU numeric(18, 6),wComm_Share numeric(18, 6),wComm_CIOU numeric(18, 6),
	                    wPartialPercentage numeric(5, 2),wCommGain_Cash numeric(18, 6),wCommGain_IOU numeric(18, 6),wCommGain_Share numeric(18, 6),wCommGain_CIOU numeric(18, 6),
	                    wYearMth_Complete varchar(6),wSettleTranNo varchar(14),wType varchar(10),wStatus char(1),wUpdBy bigint,
	                    wUpdDt datetime2(7),wRollTypeCode varchar(5),wCurrCode varchar(3),wFxRate numeric(12, 6),wFxRateCurrToLocal numeric(12, 6),
	                    wFxRateDivideCurrToLocal numeric(12, 6),wRollingOrg numeric (18, 4)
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
				
				-- MAIN Logic here, example here is inserting dataset to eIOUBonusDtl
				INSERT INTO 
					[dbo].[eIOUBonusDtl](RowID,wCompNo,wRollTranNo,wYearMth_Create,wAgentCodeIn_Gain,
	                    wRolling,wComm_Cash,wComm_IOU,wComm_Share,wComm_CIOU,
	                    wPartialPercentage,wCommGain_Cash,wCommGain_IOU,wCommGain_Share,wCommGain_CIOU,
	                    wYearMth_Complete,wSettleTranNo,wType,wStatus,wUpdBy,
	                    wUpdDt,wRollTypeCode,wCurrCode,wFxRate,wFxRateCurrToLocal,
	                    wFxRateDivideCurrToLocal,wRollingOrg)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUBonusDtl','','N','N','N','') to get below string
					RowID,wCompNo,wRollTranNo,wYearMth_Create,wAgentCodeIn_Gain,
	                    wRolling,wComm_Cash,wComm_IOU,wComm_Share,wComm_CIOU,
	                    wPartialPercentage,wCommGain_Cash,wCommGain_IOU,wCommGain_Share,wCommGain_CIOU,
	                    wYearMth_Complete,wSettleTranNo,wType,wStatus,wUpdBy,
	                    wUpdDt,wRollTypeCode,wCurrCode,wFxRate,wFxRateCurrToLocal,
	                    wFxRateDivideCurrToLocal,wRollingOrg
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUBonusDtl','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wRollTranNo = tmp.wRollTranNo,wYearMth_Create = tmp.wYearMth_Create,wAgentCodeIn_Gain = tmp.wAgentCodeIn_Gain,wRolling = tmp.wRolling,
	                    wComm_Cash = tmp.wComm_Cash,wComm_IOU = tmp.wComm_IOU,wComm_Share = tmp.wComm_Share,wComm_CIOU = tmp.wComm_CIOU,wPartialPercentage = tmp.wPartialPercentage,
	                    wCommGain_Cash = tmp.wCommGain_Cash,wCommGain_IOU = tmp.wCommGain_IOU,wCommGain_Share = tmp.wCommGain_Share,wCommGain_CIOU = tmp.wCommGain_CIOU,wYearMth_Complete = tmp.wYearMth_Complete,
	                    wSettleTranNo = tmp.wSettleTranNo,wType = tmp.wType,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wRollTypeCode = tmp.wRollTypeCode,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wFxRateCurrToLocal = tmp.wFxRateCurrToLocal,wFxRateDivideCurrToLocal = tmp.wFxRateDivideCurrToLocal,
						wRollingOrg=tmp.wRollingOrg
	            FROM
	            	[dbo].[eIOUBonusDtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eIOUBonusDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
