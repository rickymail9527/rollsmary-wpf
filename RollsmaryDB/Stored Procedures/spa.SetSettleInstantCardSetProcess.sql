SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetSettleInstantCardSetProcess]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 即出佣金V3 - 即出佣金管理 (Update)
			更新現有即出卡，將舊Record Terminate (wStatus O -> T) & Insert 新Record
			--------------------------------------------------------
			Sample:
			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record RowID="28" wCompNo="0" wCageCodeIn="" wType="INST_CARD" wLevel="2" wInstantCodeIn="1000038978" wDesc="Instant Card OK224 市場部-韓國線即出咭 for Line OK Test Term" wLineGrp="O" wLvlAgentCodeIn="1000038817" wCustomerRID="2400023494" wValue="" wStatus="O" wUpdBy="1000000000" wUpdDt="2018-01-11 10:59:29.340" /></DataSet>')
			EXEC [spa].[SetSettleInstantCardSetProcess] @xml,0,@pErrCode output,@pErrMsg output

			SELECt @pErrCode, @pErrMsg
		*/
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sXML					XML,
	    	@sBeginTranCount		INT = 0,
	        @sDocHandle				INT	   

		DECLARE @sDataSet TABLE (
	    	RowID BIGINT, 
			wCompNo INT, 
			wCageCodeIn VARCHAR(14), 
			wType VARCHAR(20), 
			wLevel INT, 
			wInstantCodeIn VARCHAR(14), 
			wDesc NVARCHAR(300), 
			wLineGrp NVARCHAR(10), 
			wLvlAgentCodeIn VARCHAR(14), 
			wCustomerRID BIGINT, 
			wValue VARCHAR(100), 
			wStatus VARCHAR(1), 
			wUpdBy BIGINT, 
			wUpdDt DATETIME2,
			RecordState VARCHAR(1)
	    )

		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID

		--RETURN;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    SELECT
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wType VARCHAR(20), wLevel INT, wInstantCodeIn VARCHAR(14), wDesc NVARCHAR(300), 
			wLineGrp NVARCHAR(10), wLvlAgentCodeIn VARCHAR(14), wCustomerRID BIGINT, wValue VARCHAR(100), wStatus VARCHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END	      

			--Terminate Old Rate Record
			;WITH cteDataSet AS
			(
				SELECT
					RowID, 
					wCompNo, 
					wCageCodeIn, 
					wType, 
					wLevel, 
					wInstantCodeIn, 
					wDesc, 
					wLineGrp, 
					wLvlAgentCodeIn, 
					wCustomerRID, 
					wValue, 
					'T' AS wStatus,
					wUpdBy, 
					wUpdDt,
					'U' AS RecordState
				FROM #sDataSet ds
				UNION
				SELECT
					0 AS RowID,
					wCompNo, 
					wCageCodeIn, 
					wType, 
					wLevel, 
					wInstantCodeIn, 
					wDesc, 
					wLineGrp, 
					wLvlAgentCodeIn, 
					wCustomerRID, 
					wValue, 
					'O' AS wStatus,
					wUpdBy, 
					wUpdDt,
					'I' AS RecordState
				FROM #sDataSet ds
			)
			INSERT INTO @sDataSet
			SELECT
				RowID, 
				wCompNo, 
				wCageCodeIn, 
				wType, 
				wLevel, 
				wInstantCodeIn, 
				wDesc, 
				wLineGrp, 
				wLvlAgentCodeIn, 
				wCustomerRID, 
				wValue, 
				wStatus, 
				wUpdBy, 
				wUpdDt,
				RecordState
			FROM
				cteDataSet

			SET @sXML = (
				SELECT
					RowID, 
					wCompNo, 
					wCageCodeIn, 
					wType, 
					wLevel, 
					wInstantCodeIn, 
					wDesc, 
					wLineGrp, 
					wLvlAgentCodeIn, 
					wCustomerRID, 
					wValue, 
					wStatus, 
					wUpdBy, 
					wUpdDt,
					RecordState
				FROM @sDataSet
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC [spa].[SetSettleInstantCardSet] @sXML, 0,'', @pErrCode OUTPUT, @pErrMsg OUTPUT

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
