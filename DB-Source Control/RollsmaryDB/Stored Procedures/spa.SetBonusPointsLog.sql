SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****105- eBonusPointsLog ****/
	 CREATE PROCEDURE [spa].[SetBonusPointsLog]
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
	        @sThisTableName			VARCHAR(50) = 'eBonusPointsLog', -- For RowID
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
	    
	    --  eBonusPointsLog
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wBatchNo bigint,wYearMth char(6),wCurDateTime datetime2(7),wCompNo int,
	                    wLineGrp nvarchar(10),wAgentCodeIn varchar(14),wLineRolling numeric(22, 4),wPoints numeric(18, 4),wReceive numeric(18, 4),
	                    wSubReceive numeric(18, 4),wExpired int,wUpdBy bigint,wUpdDt datetime2(7),wApproveBy bigint,
	                    wApproveDt datetime2(7),wStatus char(1),wSMSStatus char(1),wIsVoid char(1),wRemark nvarchar(400),
	                    wRealReceive numeric(18, 4),wRolling numeric(22, 4)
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
				
				-- MAIN Logic here, example here is inserting dataset to eBonusPointsLog
				INSERT INTO 
					[dbo].[eBonusPointsLog](wBatchNo,wYearMth,wCurDateTime,wCompNo,
	                    wLineGrp,wAgentCodeIn,wLineRolling,wPoints,wReceive,
	                    wSubReceive,wExpired,wUpdBy,wUpdDt,wApproveBy,
	                    wApproveDt,wStatus,wSMSStatus,wIsVoid,wRemark,
	                    wRealReceive,wRolling)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBonusPointsLog','','N','N','N','') to get below string
						wBatchNo,wYearMth,wCurDateTime,wCompNo,
	                    wLineGrp,wAgentCodeIn,wLineRolling,wPoints,wReceive,
	                    wSubReceive,wExpired,wUpdBy,wUpdDt,wApproveBy,
	                    wApproveDt,wStatus,wSMSStatus,wIsVoid,wRemark,
	                    wRealReceive,wRolling
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBonusPointsLog','','N','N','Y','tmp') to get below string
	wBatchNo = tmp.wBatchNo,wYearMth = tmp.wYearMth,wCurDateTime = tmp.wCurDateTime,wCompNo = tmp.wCompNo,wLineGrp = tmp.wLineGrp,
	                    wAgentCodeIn = tmp.wAgentCodeIn,wLineRolling = tmp.wLineRolling,wPoints = tmp.wPoints,wReceive = tmp.wReceive,wSubReceive = tmp.wSubReceive,
	                    wExpired = tmp.wExpired,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wApproveBy = tmp.wApproveBy,wApproveDt = tmp.wApproveDt,
	                    wStatus = tmp.wStatus,wSMSStatus = tmp.wSMSStatus,wIsVoid = tmp.wIsVoid,wRemark = tmp.wRemark,wRealReceive = tmp.wRealReceive,
	                    wRolling = tmp.wRolling
	            FROM
	            	[dbo].[eBonusPointsLog] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBonusPointsLog] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
