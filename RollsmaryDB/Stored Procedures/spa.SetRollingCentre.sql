SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetRollingCentre]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRowID			BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollingCentre', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetRollingCentre
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
		    wBatchGuid varchar(30),
			wSystage int,
			wStatus char(1),
		    wAgentCodeIn varchar(14),
		    wChipCode varchar(14),
			wCurrCode varchar(14),
			wRateType varchar(14),
			wIsSkipNation varchar(14) 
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
				UPDATE #sDataSet_SetRollingCentre SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollingCentre;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetRollingCentre SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END 
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[eRollingCentre](
						RowID,
						wBatchGuid,
						wSystage,
						wStatus,
						wAgentCodeIn,
						wChipCode,
						wCurrCode,
						wRateType,
						wIsSkipNation)
				SELECT
	            		RowID,
						wBatchGuid,
						wSystage,
						wStatus,
						wAgentCodeIn,
						wChipCode,
						wCurrCode,
						wRateType,
						wIsSkipNation
				FROM
					#sDataSet_SetRollingCentre rc
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				UPDATE 
					rc
	            SET
						wBatchGuid = tmp.wBatchGuid,
						wSystage = tmp.wSystage,
						wStatus = tmp.wStatus,
						wAgentCodeIn = tmp.wAgentCodeIn,
						wChipCode = tmp.wChipCode,
						wCurrCode = tmp.wCurrCode,
						wRateType = tmp.wRateType,
						wIsSkipNation = tmp.wIsSkipNation
	            FROM
	            	[dbo].[eRollingCentre] rc
	            INNER JOIN
	            	#sDataSet_SetRollingCentre tmp ON rc.RowID = tmp.RowID
	        END
	   --     ELSE IF @pActionType = 'D' BEGIN

				--UPDATE 
				--	rc
				-- SET
	   --         	    wStatus = 'D'
				-- FROM
	   --         	    [dbo].[eRollingCentre] rc
				-- INNER JOIN
	   --         	    #sDataSet_SetRollingCentre tmp ON rc.RowID = tmp.RowID;
	   --     END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment

			SELECT @pRowID = RowID FROM #sDataSet_SetRollingCentre
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetRollingCentre') IS NOT NULL 
			DROP TABLE #sDataSet_SetRollingCentre
	END


GO
