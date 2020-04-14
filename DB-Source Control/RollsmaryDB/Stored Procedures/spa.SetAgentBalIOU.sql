SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
    CREATE PROCEDURE [spa].[SetAgentBalIOU]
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
	        @sThisTableName			VARCHAR(50) = 'mAgentBalIOU', -- For RowID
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
	    
	    --  mAgentBalIOU
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn varchar(14),wCompNo int,wCurrCode char(3),wIOU numeric(22, 4),wCashIOU numeric(22, 4),
	                    wOperateIOU numeric(22, 4),wForeignIOU numeric(22, 4),wLocationGrp varchar(15)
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
				
				-- MAIN Logic here, example here is inserting dataset to mAgentBalIOU(
				INSERT INTO 
					[dbo].[mAgentBalIOU](wAgentCodeIn,wCompNo,wCurrCode,wIOU,wCashIOU,
	                    wOperateIOU,wForeignIOU,wLocationGrp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBalIOU','','N','N','N','') to get below string
					wAgentCodeIn,wCompNo,wCurrCode,wIOU,wCashIOU,
	                    wOperateIOU,wForeignIOU,wLocationGrp
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					t
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBalIOU','','N','N','Y','tmp') to get below string
	wAgentCodeIn = tmp.wAgentCodeIn,wCompNo = tmp.wCompNo,wCurrCode = tmp.wCurrCode,wIOU = tmp.wIOU,wCashIOU = tmp.wCashIOU,
	                    wOperateIOU = tmp.wOperateIOU,wForeignIOU = tmp.wForeignIOU,wLocationGrp = tmp.wLocationGrp
	            FROM
	            	[dbo].[mAgentBalIOU] t 
	            INNER JOIN
	            	#sDataSet tmp ON t.wAgentCodeIn = tmp.wAgentCodeIn
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgentBalIOU] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
