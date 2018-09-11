SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetSettleInstantCommSet]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 即出佣金V3 - 即出佣金管理 (Insert)
			
			此SP只會Insert新的佣金率，當User更新現有佣金率將會執行[spa].[SetSettleInstantCommSetProcess]
			--------------------------------------------------------
			Sample:
			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record RowID= "0" wCompNo= "10" wCageCodeIn= "1000000001" wLineGrp= "" wAgentCodeIn= "1000010877" wSettleType= "I" wCurrCode= "CNY" wChipCode= "HKD" wPlayType= "" wCommRate_C= "190" 
			wCommRate_S= "0" wCommRate_I= "0" wCommRate_CI= "0" wCommRate_MI= "190" wDrinkRate_C= "0" wDrinkRate_S= "0" wDrinkRate_I= "0" wDrinkRate_CI= "0" wDrinkRate_MI= "0" 
			wType= "I" wStatus= "O" wHaveMthInstant= "N" wHavePoint= "N" wUpdBy= "1000000000" wUpdDt="1900-01-01T00:00:00" wRecordState="I" /></DataSet>')
			EXEC [spa].[SetSettleInstantCommSet] @xml,0,'',@pErrCode output,@pErrMsg output

			SELECt @pErrCode, @pErrMsg

		*/
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT OFF;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sRuningIndex			INT = 1,
	    	@sBeginTranCount		INT = 0,
			@sRecCount				INT,
			@sActionType			CHAR(1),
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	       
		--SELECT RowID FROM @sReturnRowID

		--RETURN;

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetLst
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wLineGrp NVARCHAR(10), wAgentCodeIn VARCHAR(14), wSettleType VARCHAR(5), wCurrCode VARCHAR(3), 
			wChipCode VARCHAR(10), wPlayType VARCHAR(10), wCommRate_C NUMERIC, wCommRate_S NUMERIC, wCommRate_I NUMERIC, wCommRate_CI NUMERIC, wCommRate_MI NUMERIC, 
			wDrinkRate_C NUMERIC, wDrinkRate_S NUMERIC, wDrinkRate_I NUMERIC, wDrinkRate_CI NUMERIC, wDrinkRate_MI NUMERIC, wType VARCHAR(1), wStatus VARCHAR(1), 
			wHaveMthInstant VARCHAR(1), wHavePoint VARCHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, wRecordState VARCHAR(1)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			SELECT @sRecCount = COUNT(*) FROM #sDataSetLst
			WHILE @sRuningIndex <= @sRecCount BEGIN
				
				SELECT @sActionType = wRecordState 
				FROM #sDataSetLst ds
				WHERE ds.wRowNum = @sRuningIndex;

				IF @sActionType = 'I' BEGIN
					-- MAIN Logic here, example here is inserting dataset to eSettleInstantCommSet
					INSERT INTO 
						[dbo].[eSettleInstantCommSet](wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C, 
						wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI, wDrinkRate_MI, wType, 
						wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eSettleInstantCommSet','','N','N','N','') to get below string
						wCompNo, wCageCodeIn, wLineGrp, wAgentCodeIn, wSettleType, wCurrCode, wChipCode, wPlayType, wCommRate_C, 
						wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI, wDrinkRate_MI, wType, 
						wStatus, wHaveMthInstant, wHavePoint, wUpdBy, wUpdDt
					FROM
						#sDataSetLst ds
					WHERE ds.wRowNum = @sRuningIndex 
				END
				ELSE IF @sActionType = 'U' BEGIN
					-- Only Update status
					UPDATE 
						sisc
					SET
						wStatus = tmp.wStatus,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = tmp.wUpdDt
					FROM
	            		[dbo].[eSettleInstantCommSet] sisc 
					INNER JOIN
	            		#sDataSetLst tmp ON sisc.RowID = tmp.RowID
					WHERE tmp.wRowNum = @sRuningIndex
				END
				ELSE IF @sActionType = 'D' BEGIN
	        		-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END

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

		IF OBJECT_ID('tempdb..#sDataSetLst') IS NOT NULL
			DROP TABLE #sDataSetLst
	END
GO
