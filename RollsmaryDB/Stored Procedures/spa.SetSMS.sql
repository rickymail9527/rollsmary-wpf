SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****86- eSMS ****/
	 CREATE PROCEDURE [spa].[SetSMS]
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
	        @sThisTableName			VARCHAR(50) = 'eSMS', -- For RowID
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
	    
	    --  eSMS
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	                    wShift char(10),wSendGrp varchar(1000),wMessage nvarchar(4000),wSendDateTime datetime2(7),wType varchar(50),
	                    wLineGrp nvarchar(10),wStatus varchar(2),wUpdBy bigint,wUpdDt datetime2(7),wRelatedAgentCodeIn varchar(1000),
	                    wRoomId smallint,wIsSentUpLvl char(1),wBatchNo varchar(20),wAgentLevel smallint,wReferRid bigint,
	                    wActionDt datetime2(7)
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
				---- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eSMS
				INSERT INTO 
					[dbo].[eSMS](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wSendGrp,wMessage,wSendDateTime,wType,
	                    wLineGrp,wStatus,wUpdBy,wUpdDt,wRelatedAgentCodeIn,
	                    wRoomId,wIsSentUpLvl,wBatchNo,wAgentLevel,wReferRid,
	                    wActionDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSMS','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wSendGrp,wMessage,wSendDateTime,wType,
	                    wLineGrp,wStatus,wUpdBy,wUpdDt,wRelatedAgentCodeIn,
	                    wRoomId,wIsSentUpLvl,wBatchNo,wAgentLevel,wReferRid,
	                    wActionDt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSMS','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
	                    wSendGrp = tmp.wSendGrp,wMessage = tmp.wMessage,wSendDateTime = tmp.wSendDateTime,wType = tmp.wType,wLineGrp = tmp.wLineGrp,
	                    wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wRelatedAgentCodeIn = tmp.wRelatedAgentCodeIn,wRoomId = tmp.wRoomId,
	                    wIsSentUpLvl = tmp.wIsSentUpLvl,wBatchNo = tmp.wBatchNo,wAgentLevel = tmp.wAgentLevel,wReferRid = tmp.wReferRid,wActionDt = tmp.wActionDt
	            FROM
	            	[dbo].[eSMS] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eSMS] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
