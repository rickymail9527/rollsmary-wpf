SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetSettleInstantCardSet]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 即出佣金V3 - 即出卡 (Insert)
			
			此SP只會Insert新的即出卡，當User更新現有即出卡將會執行[spa].[SetSettleInstantCardSetProcess]
			--------------------------------------------------------
			Sample:
			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record RowID="" wCompNo="0" wCageCodeIn="" wType="INST_CARD" wLevel="2" wInstantCodeIn="1000038978" wDesc="Instant Card OK224 市場部-韓國線即出咭 for Line OK" wLineGrp="O" wLvlAgentCodeIn="1000038817" wCustomerRID="2400023494" wValue="" wStatus="O" wUpdBy="1000000000" wUpdDt="2018-01-11 10:59:29.340" RecordState="I" /></DataSet>')
			EXEC [spa].[SetSettleInstantCardSet] @xml,0,'',@pErrCode output,@pErrMsg output

			SELECT @pErrCode, @pErrMsg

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
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wType VARCHAR(20), wLevel INT, wInstantCodeIn VARCHAR(14), wDesc NVARCHAR(300), 
			wLineGrp NVARCHAR(10), wLvlAgentCodeIn VARCHAR(14), wCustomerRID BIGINT, wValue VARCHAR(100), wStatus VARCHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2,
			RecordState VARCHAR(1)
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
				
				SELECT @sActionType = RecordState 
				FROM #sDataSetLst ds
				WHERE ds.wRowNum = @sRuningIndex;

				IF @sActionType = 'I' BEGIN
					-- MAIN Logic here, example here is inserting dataset to eSettleInstantCommSet
					INSERT INTO 
						[dbo].[mSettleInstantCardSet](wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wDesc, wLineGrp, 
						wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eSettleInstantCommSet','','N','N','N','') to get below string
						wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wDesc, wLineGrp, 
						wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt
					FROM
						#sDataSetLst ds
					WHERE ds.wRowNum = @sRuningIndex 
				END
				ELSE IF @sActionType = 'U' BEGIN
					-- Only Update status
					UPDATE 
						sics
					SET
						wStatus = tmp.wStatus,
						wUpdDt = GETDATE()
					FROM
	            		[dbo].[mSettleInstantCardSet] sics 
					INNER JOIN
	            		#sDataSetLst tmp ON sics.RowID = tmp.RowID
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
