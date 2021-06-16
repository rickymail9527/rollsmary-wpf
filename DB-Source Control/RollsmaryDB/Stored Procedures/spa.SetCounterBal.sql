SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****119- eCounterBal ****/
	 CREATE PROCEDURE [spa].[SetCounterBal]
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
	        @sThisTableName			VARCHAR(50) = 'eCounterBal', -- For RowID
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
	    
	    --  eCounterBal
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wDate date,
	                    wCurDateTime datetime2(7),wShift char(1),wCounter varchar(2),wCompCapital numeric(18, 4),wCompCapital_Lend numeric(18, 4),
	                    wNNChip_Cur numeric(18, 4),wNNChip_Safes numeric(18, 4),wNNChip_BF numeric(18, 4),wNNChip_Buy numeric(18, 4),wCChip_Cur numeric(18, 4),
	                    wCChip_Safes numeric(18, 4),wCChip_BF numeric(18, 4),wCash numeric(18, 4),wCheque numeric(18, 4),wRolling_Cur numeric(18, 4),
	                    wIOU numeric(18, 4),wStoreChip_CC numeric(18, 4),wStoreChip_NN numeric(18, 4),wStoreChip_Lend numeric(18, 4),wRollingBalAmt numeric(18, 4),
	                    wCounterBalAmt numeric(18, 4),wLineGrp nvarchar(10),wLastUpdateTime datetime2(7),wUpdBy bigint,wUpdDt datetime2(7),
	                    wPeriodCodeIn varchar(14),wCurrCode varchar(3),wFxRate numeric(12, 6),wShowType varchar(3),wChipCode varchar(10)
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
				
				-- MAIN Logic here, example here is inserting dataset to eCounterBal
				INSERT INTO 
					[dbo].[eCounterBal](RowID,wCompNo,wCageCodeIn,wTranNo,wDate,
	                    wCurDateTime,wShift,wCounter,wCompCapital,wCompCapital_Lend,
	                    wNNChip_Cur,wNNChip_Safes,wNNChip_BF,wNNChip_Buy,wCChip_Cur,
	                    wCChip_Safes,wCChip_BF,wCash,wCheque,wRolling_Cur,
	                    wIOU,wStoreChip_CC,wStoreChip_NN,wStoreChip_Lend,wRollingBalAmt,
	                    wCounterBalAmt,wLineGrp,wLastUpdateTime,wUpdBy,wUpdDt,
	                    wPeriodCodeIn,wCurrCode,wFxRate,wShowType,wChipCode)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCounterBal','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wTranNo,wDate,
	                    wCurDateTime,wShift,wCounter,wCompCapital,wCompCapital_Lend,
	                    wNNChip_Cur,wNNChip_Safes,wNNChip_BF,wNNChip_Buy,wCChip_Cur,
	                    wCChip_Safes,wCChip_BF,wCash,wCheque,wRolling_Cur,
	                    wIOU,wStoreChip_CC,wStoreChip_NN,wStoreChip_Lend,wRollingBalAmt,
	                    wCounterBalAmt,wLineGrp,wLastUpdateTime,wUpdBy,wUpdDt,
	                    wPeriodCodeIn,wCurrCode,wFxRate,wShowType,wChipCode
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCounterBal','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wTranNo = tmp.wTranNo,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,
	                    wShift = tmp.wShift,wCounter = tmp.wCounter,wCompCapital = tmp.wCompCapital,wCompCapital_Lend = tmp.wCompCapital_Lend,wNNChip_Cur = tmp.wNNChip_Cur,
	                    wNNChip_Safes = tmp.wNNChip_Safes,wNNChip_BF = tmp.wNNChip_BF,wNNChip_Buy = tmp.wNNChip_Buy,wCChip_Cur = tmp.wCChip_Cur,wCChip_Safes = tmp.wCChip_Safes,
	                    wCChip_BF = tmp.wCChip_BF,wCash = tmp.wCash,wCheque = tmp.wCheque,wRolling_Cur = tmp.wRolling_Cur,wIOU = tmp.wIOU,
	                    wStoreChip_CC = tmp.wStoreChip_CC,wStoreChip_NN = tmp.wStoreChip_NN,wStoreChip_Lend = tmp.wStoreChip_Lend,wRollingBalAmt = tmp.wRollingBalAmt,wCounterBalAmt = tmp.wCounterBalAmt,
	                    wLineGrp = tmp.wLineGrp,wLastUpdateTime = tmp.wLastUpdateTime,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wPeriodCodeIn = tmp.wPeriodCodeIn,
	                    wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wShowType = tmp.wShowType,wChipCode = tmp.wChipCode
	            FROM
	            	[dbo].[eCounterBal] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCounterBal] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
