SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****136- eForeignTranDtl ****/
	 CREATE PROCEDURE [spa].[SetForeignTranDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eForeignTranDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sRollRowID				BIGINT = 0,
	        @sDocHandle				INT,

			@sForeignTranDtlXmlNew	XML, 
			@sForeignTranDtlXmlOrg	XML, --TranLog

			@sRollXmlStr			XML,
			@sInsertRollData		CHAR(1) = 'N'
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eForeignTranDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_ForeignTranDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranRID BIGINT, wSeqNo INT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE, wShift CHAR(1), 
			wGunterID VARCHAR(30), wPeriodCodeIn VARCHAR(14), wGameSite VARCHAR(30), wGameSiteTax NUMERIC, wAgentCodeIn VARCHAR(14), wRollTranNo VARCHAR(14), 
			wCommType VARCHAR(5), wCommRate NUMERIC(18, 4), wDrinkRate NUMERIC(18, 4), wDiscountRebateRate NUMERIC(18, 4), wTableName NVARCHAR(50), wPlayType VARCHAR(10), 
			wRemark NVARCHAR(1000), wStatusPlace CHAR(1), wStatusForeign VARCHAR(5), wStatusSMS CHAR(1), wCapitalType VARCHAR(15), wCapital NUMERIC, 
			wCapitalTypeTemp VARCHAR(15),wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode VARCHAR(3), wCapitalFxRate NUMERIC(18, 4), wCapitalFxRateDiv NUMERIC(18, 4), 
			wDateFxRate NUMERIC(18, 4), wDateFxRateDiv NUMERIC(18, 4), wCustAmount NUMERIC(18, 4), 
			wCustCurrCode VARCHAR(3), wCustFxRate NUMERIC(18, 4), wCustFxRateDiv NUMERIC(18, 4), wSettleCurrCode VARCHAR(3), wAmount NUMERIC(18, 4), wCapitalToCompFxRate NUMERIC(18, 4), 
			wCapitalToCompFxRateDiv NUMERIC, wCustToCompFxRate NUMERIC, wCustToCompFxRateDiv NUMERIC, wRolling NUMERIC, wWinLoss NUMERIC, wSendAgentSMS CHAR(1), 
			wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500), wStartBy BIGINT, wEndBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2, wGunterLogin VARCHAR(30), 
			wGunterPassword VARCHAR(30), wExternalAgentCodeName NVARCHAR(100), wFollowStaff NVARCHAR(100), wCapitalTempRemark NVARCHAR(100), wMainDailySeqNo INT, 
			wOnTableCapitalAmt NUMERIC(18, 4), wExpense NUMERIC(18, 4), wCashOut NUMERIC(18, 4), wCreditDay NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4), wInDateTime DATETIME2, wOutDateTime DATETIME2, 
			wAuthBy BIGINT, wPoint NUMERIC(18, 4), wFollowStaffTel NVARCHAR(100), wCapitalThisGame NUMERIC(18, 4), wCreditExpireDate DATETIME2, wQuickRepayDay INT, 
			wQuickRepayExpireDate DATETIME2, wQuickRepayCommRebateRate NUMERIC(18, 4), wForeignCashRollQuickRepayRebateRate NUMERIC(18, 4),
			wGambleTableDownAmt NUMERIC(18, 4), wGambleTableUpAmt NUMERIC(18, 4), wCapitalTmpStr VARCHAR(200), wIsTourFinish CHAR(1),
			wAddCustType VARCHAR(1) -- For v2 auto insert Rolling use			
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

		IF (SELECT mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_ENABLE_FOREIGNV2') = 'N'
		BEGIN
			SET @sInsertRollData = 'Y';
		END
        
		IF (SELECT ISNULL(wAddCustType, 'N') FROM #sDataSet_ForeignTranDtl sdsftd GROUP BY sdsftd.wAddCustType) = 'Y'
		BEGIN
			SET @sInsertRollData = 'Y';
		END
        

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
			
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_ForeignTranDtl SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_ForeignTranDtl
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_ForeignTranDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eForeignTranDtl
				INSERT INTO 
					[dbo].[eForeignTranDtl](
						RowID, wForeignTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
						wGameSite, wGameSiteTax, wAgentCodeIn, wRollTranNo, wCommType, wCommRate, wDrinkRate, wDiscountRebateRate, 
						wTableName, wPlayType, wRemark, wStatusPlace, wStatusForeign, wStatusSMS, wCapitalType, wCapital, wCapitalTypeTemp, wCapitalTemp, 
						wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wDateFxRate, wDateFxRateDiv, wCustAmount, wCustCurrCode, wCustFxRate, 
						wCustFxRateDiv, wSettleCurrCode, wAmount, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wCustToCompFxRate, 
						wCustToCompFxRateDiv, wRolling, wWinLoss, wSendAgentSMS, wOpenBalance, wOpenBalanceRemark, wStartBy, wEndBy, 
						wUpdBy, wUpdDt, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalTempRemark, 
						wMainDailySeqNo, wOnTableCapitalAmt, wExpense, wCashOut, wCreditDay, wAirTicketRebate, wInDateTime, wOutDateTime, 
						wAuthBy, wPoint, wFollowStaffTel, wCapitalThisGame, wCreditExpireDate, wQuickRepayDay, wQuickRepayExpireDate, 
						wQuickRepayCommRebateRate, wForeignCashRollQuickRepayRebateRate, wGambleTableDownAmt, wGambleTableUpAmt, wCapitalTmpStr, wIsTourFinish)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eForeignTranDtl','','N','N','N','') to get below string
						RowID, wForeignTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
						wGameSite, wGameSiteTax, wAgentCodeIn, wRollTranNo, wCommType, wCommRate, wDrinkRate, wDiscountRebateRate, 
						wTableName, wPlayType, ISNULL(wRemark, ''), wStatusPlace, wStatusForeign, wStatusSMS, wCapitalType, wCapital, ISNULL(wCapitalTypeTemp, ''), wCapitalTemp, 
						wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, ISNULL(wDateFxRate, 1), ISNULL(wDateFxRateDiv, 1), wCustAmount, wCustCurrCode, wCustFxRate, 
						wCustFxRateDiv, wSettleCurrCode, wAmount, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wCustToCompFxRate, 
						wCustToCompFxRateDiv, wRolling, wWinLoss, wSendAgentSMS, wOpenBalance, wOpenBalanceRemark, wStartBy, wEndBy, 
						wUpdBy, wUpdDt, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalTempRemark, 
						wMainDailySeqNo, wOnTableCapitalAmt, wExpense, wCashOut, wCreditDay, wAirTicketRebate, wInDateTime, wOutDateTime, 
						wAuthBy, wPoint, ISNULL(wFollowStaffTel, ''), ISNULL(wCapitalThisGame, 0), wCreditExpireDate, ISNULL(wQuickRepayDay, 0), wQuickRepayExpireDate, 
						ISNULL(wQuickRepayCommRebateRate, 0), ISNULL(wForeignCashRollQuickRepayRebateRate, 0), ISNULL(wGambleTableDownAmt, 0), ISNULL(wGambleTableUpAmt, 0), ISNULL(wCapitalTmpStr, ''),
						ISNULL(wIsTourFinish, 'N')
				FROM
					#sDataSet_ForeignTranDtl


				IF (@sInsertRollData = 'Y') BEGIN
					-- Start Insert eForeignTranDtlRoll --------------------------------------------------------------
					SET @sRollXmlStr = (SELECT 
							RowID = 0,
							wForeignTranDtlRID = f.RowID ,
							wCapitalType = f.wCapitalType,
							wCapital = f.wCapital ,
							wRolling = 0 ,
							wCommRate = 0 ,
							wUpdBy = f.wUpdBy,
							wUpdDt = f.wUpdDt,
							RecordState = 'I'
						FROM #sDataSet_ForeignTranDtl f
						FOR XML RAW('Record'), ROOT('DataSet'))

					--SELECT @sRollXmlStr
					--------------------EXEC Update ForeignTranDtlRoll --------------------------
					EXEC spa.SetForeignTranDtlRoll @sRollXmlStr, @pMainCompNo, @pNonceToken,'N',@sRollRowID output,@pErrCode output,@pErrMsg output;

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ForeignTranDtlRoll ERROR', 16, 1);
					END
					-- End Update eForeignTranDtlRoll --------------------------------------------------------------

					--UPDATE #sDataSet_ForeignTranDtl SET RowID = SCOPE_IDENTITY()
				END
			
	        END
	        ELSE IF @pActionType = 'U' BEGIN

				--Get Orig Data for TranLog
				SELECT @sForeignTranDtlXmlOrg = 
					(SELECT c.*
					FROM [dbo].[eForeignTranDtl] c   INNER JOIN
	            		#sDataSet_ForeignTranDtl tmp ON c.RowID = tmp.RowID
						FOR XML RAW('Record'), ROOT('DataSet'));

	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eForeignTranDtl','','N','N','Y','tmp') to get below string
						wForeignTranRID = tmp.wForeignTranRID, wSeqNo = tmp.wSeqNo, wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wCurDateTime = tmp.wCurDateTime, 
						wDate = tmp.wDate, wShift = tmp.wShift, wGunterID = tmp.wGunterID, wPeriodCodeIn = tmp.wPeriodCodeIn, wGameSite = tmp.wGameSite, 
						wGameSiteTax = tmp.wGameSiteTax, wAgentCodeIn = tmp.wAgentCodeIn, wRollTranNo = tmp.wRollTranNo, wCommType = tmp.wCommType, wCommRate = ISNULL(tmp.wCommRate, 0), 
						wDrinkRate = tmp.wDrinkRate, wDiscountRebateRate = tmp.wDiscountRebateRate, wTableName = tmp.wTableName, wPlayType = tmp.wPlayType, wRemark = ISNULL(tmp.wRemark, ''), 
						wStatusPlace = tmp.wStatusPlace, wStatusForeign = tmp.wStatusForeign, wStatusSMS = tmp.wStatusSMS, wCapitalType = tmp.wCapitalType, wCapital = tmp.wCapital, wCapitalTypeTemp = ISNULL(tmp.wCapitalTypeTemp, ''),
						wCapitalTemp = tmp.wCapitalTemp, wCapitalTempSMS = tmp.wCapitalTempSMS, wCapitalCurrCode = tmp.wCapitalCurrCode, wCapitalFxRate = tmp.wCapitalFxRate, wCapitalFxRateDiv = tmp.wCapitalFxRateDiv, 
						wDateFxRate = ISNULL(tmp.wDateFxRate, 1), wDateFxRateDiv = ISNULL(tmp.wDateFxRateDiv, 1), wCustAmount = tmp.wCustAmount, wCustCurrCode = tmp.wCustCurrCode, wCustFxRate = tmp.wCustFxRate, wCustFxRateDiv = tmp.wCustFxRateDiv, wSettleCurrCode = tmp.wSettleCurrCode, 
						wAmount = tmp.wAmount, wCapitalToCompFxRate = tmp.wCapitalToCompFxRate, wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv, wCustToCompFxRate = tmp.wCustToCompFxRate, wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv, 
						wRolling = tmp.wRolling, wWinLoss = tmp.wWinLoss, wSendAgentSMS = tmp.wSendAgentSMS, wOpenBalance = tmp.wOpenBalance, wOpenBalanceRemark = tmp.wOpenBalanceRemark, 
						wStartBy = tmp.wStartBy, wEndBy = tmp.wEndBy, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wGunterLogin = tmp.wGunterLogin, 
						wGunterPassword = tmp.wGunterPassword, wExternalAgentCodeName = tmp.wExternalAgentCodeName, wFollowStaff = tmp.wFollowStaff, 
						wCapitalTempRemark = tmp.wCapitalTempRemark, wMainDailySeqNo = tmp.wMainDailySeqNo, 
						wOnTableCapitalAmt = tmp.wOnTableCapitalAmt, wExpense = tmp.wExpense, wCashOut = tmp.wCashOut, wCreditDay = tmp.wCreditDay, wAirTicketRebate = tmp.wAirTicketRebate, 
						wInDateTime = tmp.wInDateTime, wOutDateTime = tmp.wOutDateTime, wAuthBy = tmp.wAuthBy, wPoint = tmp.wPoint, wFollowStaffTel = ISNULL(tmp.wFollowStaffTel, ''), 
						wCapitalThisGame = ISNULL(tmp.wCapitalThisGame, 0), wCreditExpireDate = tmp.wCreditExpireDate, wQuickRepayDay = ISNULL(tmp.wQuickRepayDay, 0), 
						wQuickRepayExpireDate = tmp.wQuickRepayExpireDate, wQuickRepayCommRebateRate = ISNULL(tmp.wQuickRepayCommRebateRate, 0), wForeignCashRollQuickRepayRebateRate = ISNULL(tmp.wForeignCashRollQuickRepayRebateRate, 0),
						wGambleTableDownAmt = ISNULL(tmp.wGambleTableDownAmt, 0), wGambleTableUpAmt = ISNULL(tmp.wGambleTableUpAmt, 0), wCapitalTmpStr = ISNULL(tmp.wCapitalTmpStr, ''), wIsTourFinish = ISNULL(tmp.wIsTourFinish, 'N')
	            FROM
	            	[dbo].[eForeignTranDtl] ct 
	            INNER JOIN
	            	#sDataSet_ForeignTranDtl tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eForeignTranDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet_ForeignTranDtl);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			--TranLog
			SELECT @sForeignTranDtlXmlNew = 
				(SELECT * FROM #sDataSet_ForeignTranDtl
					FOR XML RAW('Record'), ROOT('DataSet'))
				
			EXEC [spa].[ProcessTranLog] 'eForeignTranDtl', NULL, @pActionType, @sForeignTranDtlXmlNew, @sForeignTranDtlXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN				
				SELECT
					TOP 1
	        		RowID
				FROM
	        		#sDataSet_ForeignTranDtl
				ORDER BY RowID DESC
            END
			ELSE
			BEGIN
				SELECT
					TOP 1
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_ForeignTranDtl
				ORDER BY RowID DESC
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
