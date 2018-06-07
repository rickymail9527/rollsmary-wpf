SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****151- eMonthlyInterest ****/
	 CREATE PROCEDURE [spa].[SetMonthlyInterest]
	(
		/*
			版面: 月息派發管理 (??)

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
	        @sThisTableName			VARCHAR(50) = 'eMonthlyInterest', -- For RowID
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
	    
	    --  eMonthlyInterest
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wShift CHAR(1), wAgentCodeIn VARCHAR(14), wCapitalTranRid BIGINT, wCustomerRid BIGINT, 
			wRefNo VARCHAR(15), wDepositDateTime DATETIME2(7), wInterestDate DATE, wCapitalAmount NUMERIC(18, 4), wRate NUMERIC(7, 4), 
			wInterestAmount NUMERIC(18, 4), wTtlPenalty NUMERIC(18, 4), wChargePenalty NUMERIC(18, 4), wRealPenalty NUMERIC(18, 4), wRealInterestAmount NUMERIC(18, 4), 
			wConfrimInterestAmount NUMERIC(18, 4), wConfrimPenalty NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14), wCurDateTime DATETIME2(7), wRemark NVARCHAR(1000), 
			wStatus CHAR(1), wCrtBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2(7), wPenaltyID BIGINT, wCurrCode VARCHAR(3), wFxRate NUMERIC(12,6), 
			wTtlRolling NUMERIC(22, 4), wYearMth VARCHAR(6), wTtlCapitalAmount NUMERIC(18, 4), wPoint NUMERIC(18, 4), wIsPartialPoint CHAR(1), wPointID BIGINT, 
			wOrgInterestAmount NUMERIC(18, 4), wConfrimPoint NUMERIC(18, 4), wOrgPoint NUMERIC(18, 4), wOrgChargePenalty NUMERIC(18, 4), wGuid VARCHAR(30), 
			wBFExpAmount NUMERIC(18, 4), wRealBFExpAmount NUMERIC(18, 4), wChargeBFExpAmount NUMERIC(18, 4), wConfrimBFExpAmount NUMERIC(18, 4),
			wBFExpCardAmount NUMERIC(18, 4), wRealBFExpCardAmount NUMERIC(18, 4), wChargeBFExpCardAmount NUMERIC(18, 4), wConfrimBFExpCardAmount NUMERIC(18, 4)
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
				
				-- MAIN Logic here, example here is inserting dataset to eMonthlyInterest
				INSERT INTO 
					[dbo].[eMonthlyInterest](RowID, wCompNo, wCageCodeIn, wShift, wAgentCodeIn, wCapitalTranRid, wCustomerRid, wRefNo, 
					wDepositDateTime, wInterestDate, wCapitalAmount, wRate, wInterestAmount, wTtlPenalty, wChargePenalty, wRealPenalty, 
					wRealInterestAmount, wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, wCurDateTime, wRemark, wStatus, wCrtBy, 
					wUpdBy, wUpdDt, wPenaltyID, wCurrCode, wFxRate, wTtlRolling, wYearMth, wTtlCapitalAmount, wPoint, wIsPartialPoint, 
					wPointID, wOrgInterestAmount, wConfrimPoint, wOrgPoint, wOrgChargePenalty, wGuid, 
					wBFExpAmount, wRealBFExpAmount, wChargeBFExpAmount, wConfrimBFExpAmount,
					wBFExpCardAmount, wRealBFExpCardAmount, wChargeBFExpCardAmount, wConfrimBFExpCardAmount)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eMonthlyInterest','','N','N','N','') to get below string
					RowID, wCompNo, wCageCodeIn, wShift, wAgentCodeIn, wCapitalTranRid, wCustomerRid, wRefNo, 
					wDepositDateTime, wInterestDate, wCapitalAmount, wRate, wInterestAmount, wTtlPenalty, wChargePenalty, wRealPenalty, 
					wRealInterestAmount, wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, wCurDateTime, wRemark, wStatus, wCrtBy, 
					wUpdBy, wUpdDt, wPenaltyID, wCurrCode, wFxRate, wTtlRolling, wYearMth, wTtlCapitalAmount, wPoint, wIsPartialPoint, 
					wPointID, wOrgInterestAmount, wConfrimPoint, wOrgPoint, wOrgChargePenalty, wGuid, 
					wBFExpAmount, wRealBFExpAmount, wChargeBFExpAmount, wConfrimBFExpAmount,
					wBFExpCardAmount, wRealBFExpCardAmount, wChargeBFExpCardAmount, wConfrimBFExpCardAmount
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eMonthlyInterest','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wShift = tmp.wShift, wAgentCodeIn = tmp.wAgentCodeIn, 
					wCapitalTranRid = tmp.wCapitalTranRid, wCustomerRid = tmp.wCustomerRid, wRefNo = tmp.wRefNo, wDepositDateTime = tmp.
					wDepositDateTime, wInterestDate = tmp.wInterestDate, wCapitalAmount = tmp.wCapitalAmount, wRate = tmp.wRate, wInterestAmount = 
					tmp.wInterestAmount, wTtlPenalty = tmp.wTtlPenalty, wChargePenalty = tmp.wChargePenalty, wRealPenalty = tmp.wRealPenalty, 
					wRealInterestAmount = tmp.wRealInterestAmount, wConfrimInterestAmount = tmp.wConfrimInterestAmount, wConfrimPenalty = tmp.
					wConfrimPenalty, wPeriodCodeIn = tmp.wPeriodCodeIn, wCurDateTime = tmp.wCurDateTime, wRemark = tmp.wRemark, wStatus = tmp.
					wStatus, wCrtBy = tmp.wCrtBy, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wPenaltyID = tmp.wPenaltyID, wCurrCode = tmp.wCurrCode, 
					wFxRate = tmp.wFxRate, wTtlRolling = tmp.wTtlRolling, wYearMth = tmp.wYearMth, wTtlCapitalAmount = tmp.wTtlCapitalAmount, wPoint 
					= tmp.wPoint, wIsPartialPoint = tmp.wIsPartialPoint, wPointID = tmp.wPointID, wOrgInterestAmount = tmp.wOrgInterestAmount, 
					wConfrimPoint = tmp.wConfrimPoint, wOrgPoint = tmp.wOrgPoint, wOrgChargePenalty = tmp.wOrgChargePenalty, wGuid = tmp.wGuid,
					wBFExpAmount = tmp.wBFExpAmount, wRealBFExpAmount = tmp.wBFExpAmount, wChargeBFExpAmount = tmp.wChargeBFExpAmount, wConfrimBFExpAmount = tmp.wConfrimBFExpAmount,
					wBFExpCardAmount = tmp.wBFExpCardAmount, wRealBFExpCardAmount = tmp.wRealBFExpCardAmount, wChargeBFExpCardAmount = tmp.wChargeBFExpCardAmount, wConfrimBFExpCardAmount = tmp.wConfrimBFExpCardAmount
	            FROM
	            	[dbo].[eMonthlyInterest] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eMonthlyInterest] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet
	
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
