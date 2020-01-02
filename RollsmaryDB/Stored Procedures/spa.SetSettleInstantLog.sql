SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetSettleInstantLog]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 即出佣金V3
			用於記錄當即出介面Loading時系統取得的佣金率及實際即出佣金率
			--------------------------------------------------------
			Sample:

			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record wCompNo="97" wCageCodeIn="9700000001" wPage="SetSettleInstantV2" wDate="2018-01-05" 
									 wCurDateTime="2018-01-09 10:35:23.810" wShift="1" wYearMth="201801" wAgentCodeIn="9700021010" wLineGrp="" wShowType="D" 
									 wCreateRec="N" wMode="V" wSettleTranNo="" wUpdBy="10000000012098" wDeductExpOpt="3" wInstantCardCodeIn="" 
									 wLocationGrp="philip02" wGlobalPointFxRate="6.342" wCustomerRid="0" wRemark="" wCounter="1" wCurrLst="&lt;ArrayOfSettlementCurrList&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;AUD&quot; wFxRate=&quot;4.840500&quot; wFxRateDivide=&quot;0.206590&quot; wToCurr=&quot;CNY&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;AUD&quot; wFxRate=&quot;5.694700&quot; wFxRateDivide=&quot;0.175602&quot; wToCurr=&quot;HKD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;AUD&quot; wFxRate=&quot;768.784500&quot; wFxRateDivide=&quot;0.001301&quot; wToCurr=&quot;KRW&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;AUD&quot; wFxRate=&quot;36.134725&quot; wFxRateDivide=&quot;0.027674&quot; wToCurr=&quot;PHP&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;CNY&quot; wFxRate=&quot;7.427200&quot; wFxRateDivide=&quot;0.134640&quot; wToCurr=&quot;PHP&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;CNY&quot; wFxRate=&quot;156.470600&quot; wFxRateDivide=&quot;0.006391&quot; wToCurr=&quot;KRW&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;CNY&quot; wFxRate=&quot;1.173709&quot; wFxRateDivide=&quot;0.852000&quot; wToCurr=&quot;HKD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;CNY&quot; wFxRate=&quot;0.180287&quot; wFxRateDivide=&quot;5.546700&quot; wToCurr=&quot;AUD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;HKD&quot; wFxRate=&quot;0.153245&quot; wFxRateDivide=&quot;6.525500&quot; wToCurr=&quot;AUD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;HKD&quot; wFxRate=&quot;0.848000&quot; wFxRateDivide=&quot;1.179245&quot; wToCurr=&quot;CNY&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;HKD&quot; wFxRate=&quot;133.000000&quot; wFxRateDivide=&quot;0.007519&quot; wToCurr=&quot;KRW&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;HKD&quot; wFxRate=&quot;6.313100&quot; wFxRateDivide=&quot;0.158401&quot; wToCurr=&quot;PHP&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;KRW&quot; wFxRate=&quot;0.046764&quot; wFxRateDivide=&quot;21.384106&quot; wToCurr=&quot;PHP&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;KRW&quot; wFxRate=&quot;0.007299&quot; wFxRateDivide=&quot;137.000000&quot; wToCurr=&quot;HKD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;KRW&quot; wFxRate=&quot;0.006204&quot; wFxRateDivide=&quot;161.176471&quot; wToCurr=&quot;CNY&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;KRW&quot; wFxRate=&quot;0.001135&quot; wFxRateDivide=&quot;880.942500&quot; wToCurr=&quot;AUD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;PHP&quot; wFxRate=&quot;0.024151&quot; wFxRateDivide=&quot;41.406422&quot; wToCurr=&quot;AUD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;PHP&quot; wFxRate=&quot;0.133280&quot; wFxRateDivide=&quot;7.503000&quot; wToCurr=&quot;CNY&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;PHP&quot; wFxRate=&quot;0.156800&quot; wFxRateDivide=&quot;6.377551&quot; wToCurr=&quot;HKD&quot;/&gt;&lt;SettlementCurrList wTableType=&quot;&quot; wCurr=&quot;PHP&quot; wFxRate=&quot;21.168053&quot; wFxRateDivide=&quot;0.047241&quot; wToCurr=&quot;KRW&quot;/&gt;&lt;/ArrayOfSettlementCurrList&gt;"
									 wCommLst="&lt;ArrayOfCompCurrencyLstV2&gt;&lt;CompCurrencyLstV2 wShowType_Display=&quot;E&quot; wCompNo=&quot;30&quot; wCageCodeIn=&quot;&quot; wChipCode=&quot;CNYA&quot; wPlayType=&quot;TEL&quot; wCurrCode=&quot;CNY&quot; wCommRate=&quot;200.000000&quot; wCommRate_MI=&quot;0&quot; wDrinkRate=&quot;0&quot;/&gt;&lt;CompCurrencyLstV2 wShowType_Display=&quot;E&quot; wCompNo=&quot;34&quot; wCageCodeIn=&quot;&quot; wChipCode=&quot;HKDCNYA&quot; wPlayType=&quot;TEL&quot; wCurrCode=&quot;CNY&quot; wCommRate=&quot;200.000000&quot; wCommRate_MI=&quot;0&quot; wDrinkRate=&quot;0&quot;/&gt;&lt;/ArrayOfCompCurrencyLstV2&gt;" wTransferCentreDataSet=""/></DataSet>')
			EXEC [spa].[SetSettleInstantLog] @xml, 'I',0,'',@pErrCode output,@pErrMsg output

			SELECt @pErrCode, @pErrMsg
		*/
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
	        @sThisTableName			VARCHAR(50) = 'eSettleInstantLog', -- For RowID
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
	    
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT, wCageCodeIn VARCHAR(14), wPage VARCHAR(30), wDate DATE, wCurDateTime DATETIME2, wShift VARCHAR(1), wYearMth VARCHAR(6), wAgentCodeIn VARCHAR(14), 
			wLineGrp NVARCHAR(10), wShowType VARCHAR(5), wCreateRec VARCHAR(1), wMode VARCHAR(1), wSettleTranNo VARCHAR(20), wUpdBy BIGINT, wDeductExpOpt INT, wInstantCardCodeIn VARCHAR(14), 
			wLocationGrp VARCHAR(15), wGlobalPointFxRate NUMERIC(9,6), wCustomerRid BIGINT, wRemark NVARCHAR(100), wCounter VARCHAR(2), wCurrLst NVARCHAR(MAX), wCommLst NVARCHAR(MAX), wTransferCentreDataSet NVARCHAR(MAX),
			wSettleType VARCHAR(5), wHavePoint VARCHAR(1), wGuid VARCHAR(30)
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
				-- MAIN Logic here, example here is inserting dataset to eSettleInstantLog
				INSERT INTO 
					[dbo].[eSettleInstantLog](wCompNo, wCageCodeIn, wPage, wDate, wCurDateTime, wShift, wYearMth, wAgentCodeIn, wLineGrp, 
						wShowType, wCreateRec, wMode, wSettleTranNo, wUpdBy, wDeductExpOpt, wInstantCardCodeIn, wLocationGrp, 
						wGlobalPointFxRate, wCustomerRid, wRemark, wCounter, wCurrLst, wCommLst, wTransferCentreDataSet, wSettleType, wHavePoint, wGuid)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSettleInstantLog','','N','N','N','') to get below string
					wCompNo, wCageCodeIn, wPage, wDate, wCurDateTime, wShift, wYearMth, wAgentCodeIn, wLineGrp, wShowType, 
					wCreateRec, wMode, wSettleTranNo, wUpdBy, wDeductExpOpt, wInstantCardCodeIn, wLocationGrp, wGlobalPointFxRate, 
					wCustomerRid, wRemark, wCounter, wCurrLst, wCommLst, wTransferCentreDataSet, wSettleType, wHavePoint, wGuid
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				--Update is not allowed for SettleInstantLog log table
				SET @pErrCode = 1;
				RAISERROR ('Update operation is not allowed', 16, 1);
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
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
	END
GO
