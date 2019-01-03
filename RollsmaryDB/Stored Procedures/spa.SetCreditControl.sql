SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****127- eCreditControl ****/
	 CREATE PROCEDURE [spa].[SetCreditControl]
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
	        @sThisTableName			VARCHAR(50) = 'eCreditControl', -- For RowID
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
	    
	    --  eCreditControl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                    wLocation varchar(15),wTaskName nvarchar(40),wTaskDesc nvarchar(1000),wUserLineGrp nvarchar(10),wRemark nvarchar(1000),
	                    wResponse nvarchar(20),wStatus varchar(20),wCrtBy bigint,wUpdBy bigint,wUpdDt datetime2(7),
	                    wFollowDate date,wDelayCount int,wRemind nvarchar(1000),wPaymentMethod nvarchar(1000),wPaymentRemark nvarchar(1000),
	                    wIOUHistory nvarchar(1000),wHoldCommission char(1),wType varchar(30)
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
				
				-- MAIN Logic here, example here is inserting dataset to eCreditControl
				INSERT INTO 
					[dbo].[eCreditControl](RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
	                    wLocation,wTaskName,wTaskDesc,wUserLineGrp,wRemark,
	                    wResponse,wStatus,wCrtBy,wUpdBy,wUpdDt,
	                    wFollowDate,wDelayCount,wRemind,wPaymentMethod,wPaymentRemark,
	                    wIOUHistory,wHoldCommission,wType)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControl','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
	                    wLocation,wTaskName,wTaskDesc,wUserLineGrp,wRemark,
	                    wResponse,wStatus,wCrtBy,wUpdBy,wUpdDt,
	                    wFollowDate,wDelayCount,wRemind,wPaymentMethod,wPaymentRemark,
	                    wIOUHistory,wHoldCommission,wType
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
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wLocation = tmp.wLocation,
	                    wTaskName = tmp.wTaskName,wTaskDesc = tmp.wTaskDesc,wUserLineGrp = tmp.wUserLineGrp,wRemark = tmp.wRemark,wResponse = tmp.wResponse,
	                    wStatus = tmp.wStatus,wCrtBy = tmp.wCrtBy,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wFollowDate = tmp.wFollowDate,
	                    wDelayCount = tmp.wDelayCount,wRemind = tmp.wRemind,wPaymentMethod = tmp.wPaymentMethod,wPaymentRemark = tmp.wPaymentRemark,wIOUHistory = tmp.wIOUHistory,
	                    wHoldCommission = tmp.wHoldCommission,wType = tmp.wType
	            FROM
	            	[dbo].[eCreditControl] ct 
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
