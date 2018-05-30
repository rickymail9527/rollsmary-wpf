SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****144- eOperateTranSettle ****/
	 CREATE PROCEDURE [spa].[SetOperateTranSettle]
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
	        @sThisTableName			VARCHAR(50) = 'eOperateTranSettle', -- For RowID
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
	    
	    --  eOperateTranSettle
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wOperateTranRID bigint,wCompNo int,wCurDateTime datetime2(7),wDate date,
	                    wShift char(1),wOperateCompRID bigint,wOperateCompDtlRID bigint,wAgentCodeIn varchar(14),wShare numeric(18, 4),
	                    wCommRate numeric(18, 4),wRatio numeric(18, 4),wCapitalCurrCode varchar(3),wCapitalCommission numeric(18, 4),wCapitalRealWinLoss_Org numeric(18, 4),
	                    wCapitalRealWinLoss numeric(18, 4),wCustCurrCode varchar(3),wCustCommission numeric(18, 4),wCustRealWinLoss numeric(18, 4),wCommissionHKD numeric(18, 4),
	                    wRealWinLossHKD numeric(18, 4),wRealWinLossDiffHKD numeric(18, 4),wCommissionDiffHKD numeric(18, 4),wExchangeDiffHKD numeric(18, 4),wProfitRatio numeric(18, 4),
	                    wSettleDateTime datetime2(7),wType varchar(15),wUpdBy bigint,wUpdDt datetime2(7)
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
				
				-- MAIN Logic here, example here is inserting dataset to eOperateTranSettle
				INSERT INTO 
					[dbo].[eOperateTranSettle](RowID,wOperateTranRID,wCompNo,wCurDateTime,wDate,
	                    wShift,wOperateCompRID,wOperateCompDtlRID,wAgentCodeIn,wShare,
	                    wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,wCapitalRealWinLoss_Org,
	                    wCapitalRealWinLoss,wCustCurrCode,wCustCommission,wCustRealWinLoss,wCommissionHKD,
	                    wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,wExchangeDiffHKD,wProfitRatio,
	                    wSettleDateTime,wType,wUpdBy,wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateTranSettle','','N','N','N','') to get below string
					RowID,wOperateTranRID,wCompNo,wCurDateTime,wDate,
	                    wShift,wOperateCompRID,wOperateCompDtlRID,wAgentCodeIn,wShare,
	                    wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,wCapitalRealWinLoss_Org,
	                    wCapitalRealWinLoss,wCustCurrCode,wCustCommission,wCustRealWinLoss,wCommissionHKD,
	                    wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,wExchangeDiffHKD,wProfitRatio,
	                    wSettleDateTime,wType,wUpdBy,wUpdDt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateTranSettle','','N','N','Y','tmp') to get below string
	wOperateTranRID = tmp.wOperateTranRID,wCompNo = tmp.wCompNo,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wOperateCompRID = tmp.wOperateCompRID,wOperateCompDtlRID = tmp.wOperateCompDtlRID,wAgentCodeIn = tmp.wAgentCodeIn,wShare = tmp.wShare,wCommRate = tmp.wCommRate,
	                    wRatio = tmp.wRatio,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalCommission = tmp.wCapitalCommission,wCapitalRealWinLoss_Org = tmp.wCapitalRealWinLoss_Org,wCapitalRealWinLoss = tmp.wCapitalRealWinLoss,
	                    wCustCurrCode = tmp.wCustCurrCode,wCustCommission = tmp.wCustCommission,wCustRealWinLoss = tmp.wCustRealWinLoss,wCommissionHKD = tmp.wCommissionHKD,wRealWinLossHKD = tmp.wRealWinLossHKD,
	                    wRealWinLossDiffHKD = tmp.wRealWinLossDiffHKD,wCommissionDiffHKD = tmp.wCommissionDiffHKD,wExchangeDiffHKD = tmp.wExchangeDiffHKD,wProfitRatio = tmp.wProfitRatio,wSettleDateTime = tmp.wSettleDateTime,
	                    wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt
	            FROM
	            	[dbo].[eOperateTranSettle] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eOperateTranSettle] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
