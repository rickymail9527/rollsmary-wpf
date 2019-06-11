SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- mAgentBal(
        RowID bigint IDENTITY(1,1) NOT NULL, ****/
	 CREATE PROCEDURE [spa].[SetAgentBal]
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
	        @sThisTableName			VARCHAR(50) = 'mAgentBal', -- For RowID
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
	    
	    --  mAgentBal
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn varchar(14),wCompNo int,wCurrCode char(3),wStoreCashChip numeric(18, 6),wMthInterestAmt numeric(18, 6),
	                    wCapitalAmt numeric(18, 6),wForeignCapitalAmt numeric(18, 4),wFreezeAmt numeric(18, 6),wYellowAmt numeric(18, 6),wOperateAmt numeric(18, 4),
	                    wHoldChipAmt numeric(18, 4)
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
				
				-- MAIN Logic here, example here is inserting dataset to mAgentBal
				INSERT INTO 
					[dbo].[mAgentBal](wAgentCodeIn,wCompNo,wCurrCode,wStoreCashChip,wMthInterestAmt,
	                    wCapitalAmt,wForeignCapitalAmt,wFreezeAmt,wYellowAmt,wOperateAmt,
	                    wHoldChipAmt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','N','') to get below string
					wAgentCodeIn,wCompNo,wCurrCode,wStoreCashChip,wMthInterestAmt,
	                    wCapitalAmt,wForeignCapitalAmt,wFreezeAmt,wYellowAmt,wOperateAmt,
	                    wHoldChipAmt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					t
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','Y','tmp') to get below string
	wAgentCodeIn = tmp.wAgentCodeIn,wCompNo = tmp.wCompNo,wCurrCode = tmp.wCurrCode,wStoreCashChip = tmp.wStoreCashChip,wMthInterestAmt = tmp.wMthInterestAmt,
	                    wCapitalAmt = tmp.wCapitalAmt,wForeignCapitalAmt = tmp.wForeignCapitalAmt,wFreezeAmt = tmp.wFreezeAmt,wYellowAmt = tmp.wYellowAmt,wOperateAmt = tmp.wOperateAmt,
	                    wHoldChipAmt = tmp.wHoldChipAmt
	            FROM
	            	[dbo].[mAgentBal] t 
	            INNER JOIN
	            	#sDataSet tmp ON t.wAgentCodeIn = tmp.wAgentCodeIn
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgentBal] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	wAgentCodeIn = wAgentCodeIn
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
