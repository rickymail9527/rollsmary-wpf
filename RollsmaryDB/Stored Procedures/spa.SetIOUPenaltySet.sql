SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****84- eIOUPenaltySet ****/
	 CREATE PROCEDURE [spa].[SetIOUPenaltySet]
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
	        @sThisTableName			VARCHAR(50) = 'eIOUPenaltySet', -- For RowID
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
	    
	    --  eIOUPenaltySet
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn_Group varchar(14),
	                    wAgentCodeIn_Share varchar(14),wCreditDay_Share int,wPenaltyRate_Share numeric(18, 4),wAgentCodeIn varchar(14),wCreditDay int,
	                    wPenaltyRate numeric(18, 4),wType char(1),wStatus char(1),wRemark nvarchar(200),wUpdBy bigint,
	                    wUpdDt datetime2(7), wCurrCode varchar(3), wRollSource varchar(15)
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
				-- Update old record status to 'C' when record already exist.
				UPDATE eips
				SET eips.wStatus = 'C'
				--SELECT * 
				FROM dbo.eIOUPenaltySet eips
				INNER JOIN #sDataSet ds
					ON ds.wAgentCodeIn = eips.wAgentCodeIn
						AND ds.wAgentCodeIn_Group = eips.wAgentCodeIn_Group
						AND ds.wAgentCodeIn_Share = eips.wAgentCodeIn_Share
						AND ds.wCompNo = eips.wCompNo
						AND ds.wCurrCode = eips.wCurrCode
						AND ds.wRollSource = eips.wRollSource
				WHERE eips.wStatus = 'O'

				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenaltySet
				INSERT INTO [dbo].[eIOUPenaltySet] (
					RowID,
					wCompNo,
					wCageCodeIn,
					wCurDateTime,
					wAgentCodeIn_Group,
					wAgentCodeIn_Share,
					wCreditDay_Share,
					wPenaltyRate_Share,
					wAgentCodeIn,
					wCreditDay,
					wPenaltyRate,
					wType,
					wStatus,
					wRemark,
					wUpdBy,
					wUpdDt,
					wCurrCode,
					wRollSource
					)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySet','','N','N','N','') to get below string
					RowID,
					wCompNo,
					wCageCodeIn,
					wCurDateTime,
					wAgentCodeIn_Group,
					wAgentCodeIn_Share,
					wCreditDay_Share,
					wPenaltyRate_Share,
					wAgentCodeIn,
					wCreditDay,
					wPenaltyRate,
					wType,
					wStatus,
					wRemark,
					wUpdBy,
					wUpdDt,
					wCurrCode,
					wRollSource
				FROM #sDataSet

	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE ct
				SET
					-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySet','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,
					wCageCodeIn = tmp.wCageCodeIn,
					wCurDateTime = tmp.wCurDateTime,
					wAgentCodeIn_Group = tmp.wAgentCodeIn_Group,
					wAgentCodeIn_Share = tmp.wAgentCodeIn_Share,
					wCreditDay_Share = tmp.wCreditDay_Share,
					wPenaltyRate_Share = tmp.wPenaltyRate_Share,
					wAgentCodeIn = tmp.wAgentCodeIn,
					wCreditDay = tmp.wCreditDay,
					wPenaltyRate = tmp.wPenaltyRate,
					wType = tmp.wType,
					wStatus = tmp.wStatus,
					wRemark = tmp.wRemark,
					wUpdBy = tmp.wUpdBy,
					wUpdDt = tmp.wUpdDt,
					wCurrCode = tmp.wCurrCode,
					wRollSource = tmp.wRollSource
				FROM [dbo].[eIOUPenaltySet] ct
				INNER JOIN #sDataSet tmp
					ON ct.RowID = tmp.RowID

	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eIOUPenaltySet] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	           -- SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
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
