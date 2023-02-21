SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****110- eBFControl ****/
	 CREATE PROCEDURE [spa].[SetBFControl]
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
	        @sThisTableName			VARCHAR(50) = 'eBFControl', -- For RowID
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
	    
	    --  eBFControl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                    wDept varchar(15),wUserLineGrp nvarchar(10),wItemGrp varchar(15),wPaymentMethod nvarchar(1000),wRemark nvarchar(1000),
	                    wHistory nvarchar(1000),wResponse varchar(20),wStatus varchar(20),wCrtBy bigint,wUpdBy bigint,
	                    wUpdDt datetime2(7),wStartDate datetime2(7),wEndDate datetime2(7),wManageBy bigint,wStartBy bigint,
	                    wEndBy bigint,wAssignedCompNo int,wNotifyDateTime datetime2(7)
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
				
				-- MAIN Logic here, example here is inserting dataset to eBFControl
				INSERT INTO 
					[dbo].[eBFControl](RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
	                    wDept,wUserLineGrp,wItemGrp,wPaymentMethod,wRemark,
	                    wHistory,wResponse,wStatus,wCrtBy,wUpdBy,
	                    wUpdDt,wStartDate,wEndDate,wManageBy,wStartBy,
	                    wEndBy,wAssignedCompNo,wNotifyDateTime)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBFControl','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
	                    wDept,wUserLineGrp,wItemGrp,wPaymentMethod,wRemark,
	                    wHistory,wResponse,wStatus,wCrtBy,wUpdBy,
	                    wUpdDt,wStartDate,wEndDate,wManageBy,wStartBy,
	                    wEndBy,wAssignedCompNo,wNotifyDateTime
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBFControl','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wDept = tmp.wDept,
	                    wUserLineGrp = tmp.wUserLineGrp,wItemGrp = tmp.wItemGrp,wPaymentMethod = tmp.wPaymentMethod,wRemark = tmp.wRemark,wHistory = tmp.wHistory,
	                    wResponse = tmp.wResponse,wStatus = tmp.wStatus,wCrtBy = tmp.wCrtBy,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wStartDate = tmp.wStartDate,wEndDate = tmp.wEndDate,wManageBy = tmp.wManageBy,wStartBy = tmp.wStartBy,wEndBy = tmp.wEndBy,
	                    wAssignedCompNo = tmp.wAssignedCompNo,wNotifyDateTime = tmp.wNotifyDateTime
	            FROM
	            	[dbo].[eBFControl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBFControl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
