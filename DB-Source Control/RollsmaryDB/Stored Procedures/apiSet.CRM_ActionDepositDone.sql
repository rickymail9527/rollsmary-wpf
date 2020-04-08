SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[CRM_ActionDepositDone] (
	@pXML				NVARCHAR(MAX),
	@pUpdBy				BIGINT,
	@pVoidDt			DATETIME2,
	@pMainCompNo		INT,
	@pNonceToken		VARCHAR(64),
	@pReturnResultSet	CHAR(1) = 'N',
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON; 
	DECLARE
        @vThisTableName			VARCHAR(50) = 'eExpTran', -- For RowID
    	@vBeginTranCount		INT = 0,
        @vRecCount				INT = 0,
        @vRuningIndex			INT = 1,
        @vRowID					BIGINT = 0,
		@vNow					DATETIME2 = dbo.fnUTC8Now(),
		@vPeriodCodeIn			VARCHAR(50) = '',
		@vOldPeriodCodeIn		VARCHAR(50) = '',
        @vCageCodeIn            VARCHAR(14) = '',
		@vIsDepositExposed		CHAR(1) = 'N',
		@vOldIsDepositDone		CHAR(1) = '',
		@vDate					DATE,
		@vShift					CHAR(1),
		@vXMLUpdate				NVARCHAR(MAX) = '',
		@vXMLInsert				NVARCHAR(MAX) = '',
        @vDocHandle				INT
	
        SET @vBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0, @pErrMsg = '';
	    
        -- dbml
		--declare @vRtnList table (
		--	RowID bigint not null
		--)
		--Select * from @vRtnList
		--return

		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wBookingRid ) ,
                *
        INTO    #sDataSet_ActionDepositDone
        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
		WITH (
			wBookingRid VARCHAR(40),
			wRefRid BIGINT
		);

        ---  use need to cancel record's compNo
        SELECT TOP 1 @pMainCompNo = e.wCompNo, @vOldPeriodCodeIn = e.wPeriodCodeIn, @vIsDepositExposed = e.wIsDepositExposed, @vOldIsDepositDone = e.wIsDepositDone
		FROM
			dbo.eExpTran e
		INNER JOIN
			#sDataSet_ActionDepositDone tmp ON e.wReferId = tmp.wBookingRid AND e.wRefRid = tmp.wRefRid
		WHERE
			e.wIsDeposit = 'Y'
		AND
			e.wIsDepositDone = 'N';

        SET @vCageCodeIn = (SELECT TOP(1) wCageCodeIn FROM RollsMary.dbo.mCage WHERE wCompNo = @pMainCompNo AND wCageCode = '001' AND wStatus = 'A');
        
		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
		
        SELECT @vDate = cs.wDate, @vShift = cs.wShift FROM RollsMary.dbo.eCompShift cs WHERE cs.wCompNo = @pMainCompNo AND cs.wCageCodeIn = @vCageCodeIn AND @vNow BETWEEN cs.wStartDateTime AND cs.wEndDateTime
		-- If there is no date shift, Shall we use following value?
        SELECT @vDate = ISNULL(@vDate, ISNULL(@pVoidDt, @vNow)), @vShift = ISNULL(@vShift, 1); 

		EXEC dbo.spqGetCompPeriod @pMainCompNo, @pMainCompNo, @vDate, 'Y', 'N'
        SELECT TOP 1 @vPeriodCodeIn = sp.wPeriodCodeIn FROM Rollsmary.dbo.mSettlePeriod sp WHERE wCompNo = @pMainCompNo AND sp.wCageCodeIn = @vCageCodeIn AND CAST(FORMAT(ISNULL(@vDate, dbo.fnUTC8Now()), 'yyyy-MM-dd') + ' 12:00:00' AS DATETIME2) BETWEEN sp.wStartDateTime AND sp.wEndDateTime ORDER BY sp.wPeriodCodeIn

		IF(@vOldPeriodCodeIn != '' AND @vOldIsDepositDone = 'N' AND @vOldPeriodCodeIn != @vPeriodCodeIn)  --- 跨月要在報表顯示
			SET @vIsDepositExposed = 'Y';

		IF (ISNULL(@vPeriodCodeIn, '') = '')
			THROW 50001, 'PeriodCodeIn cannot be null', 1;

        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @vBeginTranCount = 0 BEGIN
                    BEGIN TRAN;
			END;

			-- Insert the void record first
			SET @vXMLInsert = (			
				SELECT
					-- PRINT [dbo].[fnGetAllFieldNameInTable]('eExpTran', 'e', 'N', '', '', '')
					RowID = 0, e.wCompNo, e.wCageCodeIn, e.wTranNo, wDate = @vDate, wCurDateTime = @vNow, wShift = @vShift, e.wAgentCodeIn, 
					e.wCardCodeIn, e.wCustName, e.wRequestAgentCodeIn, e.wShopName, e.wExpTypeCode, e.wExpTargetCode, 
					e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt, e.wRoomCheckInDt, 
					e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, wAmount = -1 * e.wAmount, e.wExpLocation, e.wVoucherNo, 
					e.wVoucherDt, wRemark = IIF(CHARINDEX('<',e.wRemark) > 0, CONCAT(N'<取消', SUBSTRING(e.wRemark, 2, LEN(e.wRemark))), CONCAT(N'取消 ', e.wRemark)), 
                    wPeriodCodeIn = @vPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, 
					e.wTotSetAmt, wUpdBy = @pUpdBy, wUpdDt = @vNow, e.wRefRid, e.wReferId, e.wExpSite, e.wReferUpdBy, e.wEliteCodeIn, 
					e.wSettleInstantTranNo, e.wIsAdj, e.wForeignTranRefNo, e.wFxRateHKD, e.wFxRateRMB, e.wExpDesc, 
					e.wExtUpdBy, e.wInvoiceDateTime_CRM, wAmountActual_CRM = -1 * e.wAmountActual_CRM, e.wCardNo_CRM, e.wAuthorizer_CRM, 
					e.wExpCategory, wGuid = @pNonceToken, e.wIsDeposit, wIsDepositDone = 'Y', e.wProductCategory, e.wProductDetail,
					e.wBookingRid, e.wBookingActionRid, wIsDepositExposed = @vIsDepositExposed, e.wBookingStatus
				FROM
					dbo.eExpTran e
				INNER JOIN
					#sDataSet_ActionDepositDone tmp ON e.wReferId = tmp.wBookingRid AND e.wRefRid = tmp.wRefRid
				WHERE
					e.wIsDeposit = 'Y'
				AND
					e.wIsDepositDone = 'N'
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			SET @vXMLUpdate = (
				SELECT
					-- PRINT [dbo].[fnGetAllFieldNameInTable]('eExpTran', 'e', 'N', '', '', '')
					e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, 
					e.wCardCodeIn, e.wCustName, e.wRequestAgentCodeIn, e.wShopName, e.wExpTypeCode, e.wExpTargetCode, 
					e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt, e.wRoomCheckInDt, 
					e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, e.wAmount, e.wExpLocation, e.wVoucherNo, 
					e.wVoucherDt, e.wRemark, e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, 
					e.wTotSetAmt, wUpdBy = @pUpdBy, wUpdDt = @vNow, e.wRefRid, e.wReferId, e.wExpSite, e.wReferUpdBy, e.wEliteCodeIn, 
					e.wSettleInstantTranNo, e.wIsAdj, e.wForeignTranRefNo, e.wFxRateHKD, e.wFxRateRMB, e.wExpDesc, 
					e.wExtUpdBy, e.wInvoiceDateTime_CRM, e.wAmountActual_CRM, e.wCardNo_CRM, e.wAuthorizer_CRM, 
					e.wExpCategory, e.wGuid, e.wIsDeposit, wIsDepositDone = 'Y', e.wProductCategory, e.wProductDetail,
					e.wBookingRid, e.wBookingActionRid, wIsDepositExposed = @vIsDepositExposed, e.wBookingStatus
				FROM
					dbo.eExpTran e
				INNER JOIN
					#sDataSet_ActionDepositDone tmp ON e.wReferId = tmp.wBookingRid AND e.wRefRid = tmp.wRefRid
				WHERE
					e.wIsDeposit = 'Y'
				AND
					e.wIsDepositDone = 'N'
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			DECLARE 
				@pErrCodeInsertExp INT, @pErrMsgInsertExp NVARCHAR(200),
				@pErrCodeUpdateExp INT, @pErrMsgUpdateExp NVARCHAR(200);

			--EXEC spa.WriteErrorLog @pMainCompNo = 99, -- int
			--    @pCompNo = 99, -- int
			--    @pLogCode = N'DEPOSIT_AMT', -- nvarchar(50)
			--    @pLogInfo = @vXMLInsert, -- nvarchar(max)
			--    @pRtnCode = 0, -- int
			--    @pErrMsg = '' -- nvarchar(2000)
            
			EXEC spa.SetExpTran @pXML = @vXMLInsert, -- xml
			    @pActionType = 'I', -- char(1)
			    @pMainCompNo = @pMainCompNo, -- int
			    @pNonceToken = @pNonceToken, -- varchar(64)
			    @pErrCode = @pErrCodeInsertExp OUTPUT, -- int
			    @pErrMsg = @pErrMsgInsertExp OUTPUT -- nvarchar(200)
			IF @pErrCodeInsertExp != 0
            BEGIN
                SET @pErrMsg = @pErrMsgInsertExp;
                THROW @pErrCodeInsertExp, @pErrMsgInsertExp, 1;
            END;

			EXEC spa.SetExpTran @pXML = @vXMLUpdate, -- xml
			    @pActionType = 'U', -- char(1)
			    @pMainCompNo = @pMainCompNo, -- int
			    @pNonceToken = @pNonceToken, -- varchar(64)
			    @pErrCode = @pErrCodeUpdateExp OUTPUT, -- int
			    @pErrMsg = @pErrMsgUpdateExp OUTPUT -- nvarchar(200)

			IF @pErrCodeUpdateExp != 0
            BEGIN
                SET @pErrMsg = @pErrMsgUpdateExp;
                THROW @pErrCodeUpdateExp, @pErrMsgUpdateExp, 1;
            END;

			IF @vBeginTranCount = 0 BEGIN
               COMMIT;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @vErrorNum INT ,
                @vCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @vProcedureName VARCHAR(100) ,
                @vRtnCodeLog INT ,
                @vErrMessageLog NVARCHAR(4000);
	        
			SET  @vErrorNum = ERROR_NUMBER();
			SET  @vCatchErrorMessage = ERROR_MESSAGE();
			SET  @xstate = XACT_STATE();
			SET  @vProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
                                  @vCatchErrorMessage);
			
			IF @vBeginTranCount = 0 BEGIN
				IF @xstate != 0
					ROLLBACK;
	            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
			END
			ELSE
				THROW;

        END CATCH;
	
        EXEC sp_xml_removedocument @vDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_ActionDepositDone') IS NOT NULL
			DROP TABLE #sDataSet_ActionDepositDone
END;
GO
