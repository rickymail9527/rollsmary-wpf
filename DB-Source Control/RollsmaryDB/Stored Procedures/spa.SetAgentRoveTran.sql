SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****111- eAgentRoveTran ****/
	 CREATE PROCEDURE [spa].[SetAgentRoveTran]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eAgentRoveTran', -- For RowID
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
	    
	    --  eAgentRoveTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCustomerRID bigint,wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                    wSalesOfNNChips numeric(18, 4),wFrontMoneyDeposit numeric(18, 4),wRepayment numeric(18, 4),wOtherInflow numeric(18, 4),wOtherInflowDesc nvarchar(200),
	                    wRedemptionOfNNChips numeric(18, 4),wFrontMoneyWithdrawal numeric(18, 4),wGrantingOfGamingCredit numeric(18, 4),wTableVerifiedWinnings numeric(18, 4),wOtherOutflow numeric(18, 4),
	                    wOtherOutflowDesc nvarchar(200),wRemark nvarchar(200),wVouNo nvarchar(20),wPayeeOnCheque nvarchar(20),wStatus varchar(1),
	                    wUpdBy bigint,wUpdDt datetime2(7),wAuthBy bigint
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
				
				--SET IDENTITY_INSERT [dbo].[eAgentRoveTran] ON;
				-- MAIN Logic here, example here is inserting dataset to eAgentRoveTran
				INSERT INTO 
					[dbo].[eAgentRoveTran](wCompNo,wCustomerRID,wCurDateTime,wAgentCodeIn,
	                    wSalesOfNNChips,wFrontMoneyDeposit,wRepayment,wOtherInflow,wOtherInflowDesc,
	                    wRedemptionOfNNChips,wFrontMoneyWithdrawal,wGrantingOfGamingCredit,wTableVerifiedWinnings,wOtherOutflow,
	                    wOtherOutflowDesc,wRemark,wVouNo,wPayeeOnCheque,wStatus,
	                    wUpdBy,wUpdDt,wAuthBy)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eAgentRoveTran','','N','N','N','') to get below string
					    wCompNo,wCustomerRID,wCurDateTime,wAgentCodeIn,
	                    wSalesOfNNChips,wFrontMoneyDeposit,wRepayment,wOtherInflow,wOtherInflowDesc,
	                    wRedemptionOfNNChips,wFrontMoneyWithdrawal,wGrantingOfGamingCredit,wTableVerifiedWinnings,wOtherOutflow,
	                    wOtherOutflowDesc,wRemark,wVouNo,wPayeeOnCheque,wStatus,
	                    wUpdBy,wUpdDt,wAuthBy
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eAgentRoveTran','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCustomerRID = tmp.wCustomerRID,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wSalesOfNNChips = tmp.wSalesOfNNChips,
	                    wFrontMoneyDeposit = tmp.wFrontMoneyDeposit,wRepayment = tmp.wRepayment,wOtherInflow = tmp.wOtherInflow,wOtherInflowDesc = tmp.wOtherInflowDesc,wRedemptionOfNNChips = tmp.wRedemptionOfNNChips,
	                    wFrontMoneyWithdrawal = tmp.wFrontMoneyWithdrawal,wGrantingOfGamingCredit = tmp.wGrantingOfGamingCredit,wTableVerifiedWinnings = tmp.wTableVerifiedWinnings,wOtherOutflow = tmp.wOtherOutflow,wOtherOutflowDesc = tmp.wOtherOutflowDesc,
	                    wRemark = tmp.wRemark,wVouNo = tmp.wVouNo,wPayeeOnCheque = tmp.wPayeeOnCheque,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wAuthBy = tmp.wAuthBy
	            FROM
	            	[dbo].[eAgentRoveTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eAgentRoveTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			
			SELECT TOP 1 @pReturnRID = RowID
				FROM #sDataSet;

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
