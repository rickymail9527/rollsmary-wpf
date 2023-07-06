SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****121- eExpTran ****/
	 CREATE PROCEDURE [spa].[SetExpTran]
	(
	   /*
	   版面：消費-卡消費管理-記錄保存
	    2019-08-16 OP#29647,wShopName字段長度由NVARCHAR(30)改為NVARCHAR(100)
		2020-08-06 OP#39220, 新會籍SunPos消費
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
	        @sThisTableName			VARCHAR(50) = 'eExpTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

			@dXmlRowId BIGINT,
			@dAgentLineGrp AS nvarchar(10),
			@dAgentCodeIn AS varchar(14),
			@vXML					XML,
			@sExpTranXmlNew			XML, --TranLog
			@sExpTranXmlOrg			XML --TranLog
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    
		--SELECT * FROM @sReturnRowID; RETURN
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eExpTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetExpTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wDate date,
	                    wCurDateTime datetime2(7),wShift char(1),wAgentCodeIn varchar(14),wAgentCodeIn_Auth varchar(14),wCardCodeIn varchar(14),wCustName nvarchar(200),
	                    wShopName nvarchar(100),wExpTypeCode varchar(30),wExpTargetCode varchar(30),wExpCode varchar(30),wExpSubCode1 varchar(30),
	                    wCurCode varchar(3),wRoomNo nvarchar(200),wRoomCfmCode nvarchar(20),wRoomBookDt datetime2(7),wRoomCheckInDt datetime2(7),
	                    wRoomDeptDt datetime2(7),wNight int,wUnit int,wPrice numeric(18, 4),wRoomExpAmt numeric(18, 4),
	                    wAmount numeric(18, 4),wExpLocation varchar(2),wVoucherNo nvarchar(400),wVoucherDt datetime2(7),wRemark nvarchar(500),
	                    wPeriodCodeIn varchar(14),wExpType varchar(2),wExpGroup varchar(10),wDeductType varchar(2),wPrtPage int,
	                    wPrtRow int,wTotSetAmt numeric(18, 4),wUpdBy bigint,wUpdDt datetime2(7),wRefRid bigint,
	                    wReferId varchar(40),wExpSite varchar(10),wReferUpdBy nvarchar(30),wEliteCodeIn varchar(14),wSettleInstantTranNo varchar(20),
	                    wIsAdj char(1),wForeignTranRefNo varchar(20),wFxRateHKD numeric(12, 6),wFxRateRMB numeric(12, 6),wExpDesc nvarchar(200),
	                    wExtUpdBy nvarchar(50), 
						wInvoiceDateTime_CRM datetime2(7), wAmountActual_CRM numeric(18,4), wCardNo_CRM varchar(100), wAuthorizer_CRM nvarchar(200),
						wExpCategory nvarchar(20), 
						wGuid varchar(30), wRequestAgentCodeIn varchar(14), wIsDeposit CHAR(1), wIsDepositDone CHAR(1),
						wProductCategory NVARCHAR(40), wProductDetail NVARCHAR(200), wBookingRid BIGINT, wBookingActionRid BIGINT, wIsDepositExposed CHAR(1),
						wBookingStatus VARCHAR(30)
	    );
	    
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
				UPDATE #sDataSetExpTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSetExpTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSetExpTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
	

				-- MAIN Logic here, example here is inserting dataset to eExpTran
				INSERT INTO 
					[dbo].[eExpTran](RowID,wCompNo,wCageCodeIn,wTranNo,wDate,
	                    wCurDateTime,wShift,wAgentCodeIn,wAgentCodeIn_Auth,wCardCodeIn,wCustName,
	                    wShopName,wExpTypeCode,wExpTargetCode,wExpCode,wExpSubCode1,
	                    wCurCode,wRoomNo,wRoomCfmCode,wRoomBookDt,wRoomCheckInDt,
	                    wRoomDeptDt,wNight,wUnit,wPrice,wRoomExpAmt,
	                    wAmount,wExpLocation,wVoucherNo,wVoucherDt,wRemark,
	                    wPeriodCodeIn,wExpType,wExpGroup,wDeductType,wPrtPage,
	                    wPrtRow,wTotSetAmt,wUpdBy,wUpdDt,wRefRid,
	                    wReferId,wExpSite,wReferUpdBy,wEliteCodeIn,wSettleInstantTranNo,
	                    wIsAdj,wForeignTranRefNo,wFxRateHKD,wFxRateRMB,wExpDesc,
	                    wExtUpdBy,
	                    wInvoiceDateTime_CRM, wAmountActual_CRM, wCardNo_CRM, wAuthorizer_CRM,wExpCategory, wGuid, wRequestAgentCodeIn,
						wIsDeposit, wIsDepositDone, wProductCategory, wProductDetail
						,wBookingRid, wBookingActionRid, wIsDepositExposed, wBookingStatus
						)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eExpTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,CONVERT(VARCHAR(14),RowID),wDate,
	                    wCurDateTime,wShift,wAgentCodeIn,ISNULL(wAgentCodeIn_Auth,''),wCardCodeIn,wCustName, 
	                    wShopName,wExpTypeCode,wExpTargetCode,wExpCode,wExpSubCode1,
	                    wCurCode,wRoomNo,wRoomCfmCode,wRoomBookDt,wRoomCheckInDt,
	                    wRoomDeptDt,wNight,wUnit,wPrice,wRoomExpAmt,
	                    wAmount,wExpLocation,wVoucherNo,wVoucherDt,wRemark,
	                    wPeriodCodeIn,wExpType,wExpGroup,wDeductType,wPrtPage,
	                    wPrtRow,wTotSetAmt,wUpdBy,wUpdDt,wRefRid,
	                    wReferId,wExpSite,wReferUpdBy,wEliteCodeIn,wSettleInstantTranNo,
	                    ISNULL(wIsAdj,'N'),wForeignTranRefNo,wFxRateHKD,wFxRateRMB,wExpDesc,
	                    wExtUpdBy,
						wInvoiceDateTime_CRM, wAmountActual_CRM, wCardNo_CRM, wAuthorizer_CRM,ISNULL(wExpCategory,''), isnull(wGuid,''),
						CASE WHEN ISNULL(wRequestAgentCodeIn, '') = '' THEN wAgentCodeIn ELSE wRequestAgentCodeIn END,
						ISNULL(wIsDeposit, 'N'), ISNULL(wIsDepositDone, 'N'),
						wProductCategory, wProductDetail
						,wBookingRid, wBookingActionRid, wIsDepositExposed, wBookingStatus
				FROM
					#sDataSetExpTran
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				--Get Orig Data for TranLog

				SELECT @sExpTranXmlOrg = 
				 (SELECT c.RowID, c.wCompNo, c.wCageCodeIn, c.wTranNo, dbo.fnFormatDateTime(c.wDate) AS wDate, dbo.fnFormatDateTime(c.wCurDateTime) AS wCurDateTime, c.wShift, c.wAgentCodeIn, c.wAgentCodeIn_Auth,
						c.wCardCodeIn, c.wCustName, c.wShopName, c.wExpTypeCode, c.wExpTargetCode, c.wExpCode, c.wExpSubCode1, 
						c.wCurCode, c.wRoomNo, c.wRoomCfmCode, c.wRoomBookDt, c.wRoomCheckInDt, c.wRoomDeptDt, c.wNight, c.wUnit, c.wPrice, 
						c.wRoomExpAmt, c.wAmount, c.wExpLocation, c.wVoucherNo, c.wVoucherDt, c.wRemark, c.wPeriodCodeIn, c.wExpType, c.wExpGroup,
						 c.wDeductType, c.wPrtPage, c.wPrtRow, c.wTotSetAmt, c.wUpdBy, dbo.fnFormatDateTime(c.wUpdDt) AS wUpdDt, 
						c.wRefRid, c.wReferId, c.wExpSite, c.wReferUpdBy, c.wEliteCodeIn, c.wSettleInstantTranNo, c.wIsAdj, c.wForeignTranRefNo, c.wFxRateHKD, 
						c.wFxRateRMB, c.wExpDesc, c.wExtUpdBy, c.wInvoiceDateTime_CRM, c.wAmountActual_CRM, c.wCardNo_CRM, c.wAuthorizer_CRM ,c.wExpCategory, c.wGuid, c.wRequestAgentCodeIn,
						c.wProductCategory, c.wProductDetail, c.wBookingRid, c.wBookingActionRid, c.wIsDepositExposed, c.wBookingStatus
					FROM [dbo].[eExpTran] c   INNER JOIN
	            		#sDataSetExpTran tmp ON c.RowID = tmp.RowID
						FOR XML RAW('Record'), ROOT('DataSet'));

	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eExpTran','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wTranNo = tmp.wTranNo,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,
	                wShift = tmp.wShift,wAgentCodeIn = tmp.wAgentCodeIn, wAgentCodeIn_Auth = ISNULL(tmp.wAgentCodeIn_Auth,ct.wAgentCodeIn_Auth),
					wCardCodeIn = tmp.wCardCodeIn,wCustName = tmp.wCustName, wShopName = tmp.wShopName,
	                wExpTypeCode = tmp.wExpTypeCode,wExpTargetCode = tmp.wExpTargetCode,wExpCode = tmp.wExpCode,wExpSubCode1 = tmp.wExpSubCode1,wCurCode = tmp.wCurCode,
	                wRoomNo = tmp.wRoomNo,wRoomCfmCode = tmp.wRoomCfmCode,wRoomBookDt = tmp.wRoomBookDt,wRoomCheckInDt = tmp.wRoomCheckInDt,wRoomDeptDt = tmp.wRoomDeptDt,
	                wNight = tmp.wNight,wUnit = tmp.wUnit,wPrice = tmp.wPrice,wRoomExpAmt = tmp.wRoomExpAmt,wAmount = tmp.wAmount,
	                wExpLocation = tmp.wExpLocation,wVoucherNo = tmp.wVoucherNo,wVoucherDt = tmp.wVoucherDt,wRemark = tmp.wRemark,wPeriodCodeIn = tmp.wPeriodCodeIn,
	                wExpType = tmp.wExpType,wExpGroup = tmp.wExpGroup,wDeductType = tmp.wDeductType,wPrtPage = tmp.wPrtPage,wPrtRow = tmp.wPrtRow,
	                wTotSetAmt = tmp.wTotSetAmt,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wRefRid = tmp.wRefRid,wReferId = tmp.wReferId,
	                wExpSite = tmp.wExpSite,wReferUpdBy = tmp.wReferUpdBy,wEliteCodeIn = tmp.wEliteCodeIn,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wIsAdj = tmp.wIsAdj,
	                wForeignTranRefNo = tmp.wForeignTranRefNo,wFxRateHKD = tmp.wFxRateHKD,wFxRateRMB = tmp.wFxRateRMB,wExpDesc = tmp.wExpDesc,wExtUpdBy = tmp.wExtUpdBy,
					wInvoiceDateTime_CRM = tmp.wInvoiceDateTime_CRM, wAmountActual_CRM = tmp.wAmountActual_CRM, wCardNo_CRM = tmp.wCardNo_CRM, wAuthorizer_CRM = tmp.wAuthorizer_CRM,
					wExpCategory = ISNULL(tmp.wExpCategory,''),
					wGuid=isnull(tmp.wGuid,''),
					ct.wRequestAgentCodeIn = CASE WHEN ISNULL(tmp.wRequestAgentCodeIn, '') = '' THEN tmp.wAgentCodeIn ELSE tmp.wRequestAgentCodeIn END,
					wIsDeposit = ISNULL(tmp.wIsDeposit, ct.wIsDeposit), wIsDepositDone = ISNULL(tmp.wIsDepositDone, ct.wIsDepositDone),
					wProductCategory = tmp.wProductCategory, wProductDetail = tmp.wProductDetail
					,wBookingRid = tmp.wBookingRid, wBookingActionRid = tmp.wBookingActionRid, wIsDepositExposed = tmp.wIsDepositExposed, wBookingStatus = tmp.wBookingStatus
	            FROM
	            	[dbo].[eExpTran] ct 
	            INNER JOIN
	            	#sDataSetExpTran tmp ON ct.RowID = tmp.RowID

	        END
			ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eExpTran] WHERE RowID IN (SELECT RowID FROM #sDataSetExpTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			
			IF @pActionType IN('I','U','D') BEGIN
				--Tran Log
				SELECT @sExpTranXmlNew =
					(SELECT c.RowID, c.wCompNo, c.wCageCodeIn,  dbo.fnFormatDateTime(c.wDate) AS wDate, dbo.fnFormatDateTime(c.wCurDateTime) AS wCurDateTime, c.wShift, c.wAgentCodeIn, c.wAgentCodeIn_Auth,
							c.wCardCodeIn, c.wCustName, c.wShopName, c.wExpTypeCode, c.wExpTargetCode, c.wExpCode, c.wExpSubCode1, 
							c.wCurCode, c.wRoomNo, c.wRoomCfmCode, c.wRoomBookDt, c.wRoomCheckInDt, c.wRoomDeptDt, c.wNight, c.wUnit, c.wPrice, 
							c.wRoomExpAmt, c.wAmount, c.wExpLocation, c.wVoucherNo, c.wVoucherDt, c.wRemark, c.wPeriodCodeIn, c.wExpType, c.wExpGroup,
							 c.wDeductType, c.wPrtPage, c.wPrtRow, c.wTotSetAmt, c.wUpdBy, dbo.fnFormatDateTime(c.wUpdDt) AS wUpdDt, 
							c.wRefRid, c.wReferId, c.wExpSite, c.wReferUpdBy, c.wEliteCodeIn, c.wSettleInstantTranNo, c.wIsAdj, c.wForeignTranRefNo, c.wFxRateHKD, 
							c.wFxRateRMB, c.wExpDesc, c.wExtUpdBy, c.wInvoiceDateTime_CRM, c.wAmountActual_CRM, c.wCardNo_CRM, c.wAuthorizer_CRM ,c.wExpCategory, c.wGuid, c.wRequestAgentCodeIn,
							c.wProductCategory, c.wProductDetail, c.wBookingRid, c.wBookingActionRid, c.wIsDepositExposed, c.wBookingStatus
						FROM #sDataSetExpTran AS c 						
						FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC [spa].[ProcessTranLog] 'eExpTran', NULL, @pActionType, @sExpTranXmlNew, @sExpTranXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				--SetQueProcs
				SELECT @sRecCount = COUNT(*) FROM #sDataSetExpTran
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				WHILE @sRuningIndex <= @sRecCount BEGIN
				        SET @dSyncUrl = NULL;
						SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSetExpTran WHERE wRowNum=@sRuningIndex;
						SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
						SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');

						SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
                        IF @dSyncUrl IS NOT NULL
						BEGIN
							SELECT @vXML=
								(SELECT @pMainCompNo		AS pCompMainNo,
										'eExpTran'			AS pTableName,
										@dXmlRowId			AS pRowId,
										@pActionType		AS pActionType,
										@dAgentLineGrp		AS pAgentLineGrp,
										'DEFAULT'			AS pSyncType,
										0					AS pIsPostNow
								FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
						END
					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END

	        DECLARE @dAgentCodeIn_Settle AS varchar(14),
				@vXML_Settle XML,
				@dYearMth AS varchar(6),
				@dCompNo int;

			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSetExpTran
				SET @sRuningIndex=1;				

				WHILE @sRuningIndex <= @sRecCount BEGIN					
					SELECT @dAgentCodeIn_Settle = d.wAgentCodeIn, 
						   @dYearMth = ISNULL(msp.wYear + msp.wMonth, convert(varchar(4), YEAR(wDate), 100) + convert(varchar(2), FORMAT(MONTH(wDate), '00'), 10)), 
						   @dCompNo = d.wCompNo 
					FROM #sDataSetExpTran d 
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wPeriodCodeIn = d.wPeriodCodeIn
					WHERE d.wRowNum=@sRuningIndex;

					--EXEC spa.SetSettleTranGenUpdate
					--(
						/*
						@pAgentCodeIn	varchar(14),
						@pYearMth		varchar(6),
						@pCompNo		int,
						@pMainCompNo    int,
						@pErrCode		int = 0 OUTPUT,
						@pErrMsg		nvarchar(200) OUTPUT
						*/
					--)
					SELECT @vXML_Settle=
						(SELECT 
								@dAgentCodeIn_Settle		as pAgentCodeIn,
								@dYearMth					as pYearMth,
								@dCompNo					as pCompNo,
								@pMainCompNo				AS pMainCompNo									
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML_Settle,@pErrCode OUTPUT, @pErrMsg OUTPUT

					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END	
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSetExpTran
	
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


	--SELECT @sCatchErrorMessage, @pErrMsg
GO
