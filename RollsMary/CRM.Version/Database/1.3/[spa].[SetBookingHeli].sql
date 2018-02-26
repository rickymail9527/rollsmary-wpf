USE [CRM]
GO

/****** Object:  StoredProcedure [spa].[SetBookingHeli]    Script Date: 7/19/2017 6:41:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [spa].[SetBookingHeli]
(
  @pXML XML,
  @pActionType CHAR(1) ,  -- I/U/D
  @pMainCompNo INT,
  @pNonceToken VARCHAR(64),	  
  @pReturnResultSet CHAR(1) = 'N',
  @pBookingRid BigINT,
  @pTicketId BIGINT OUTPUT,
  @pErrCode INT = 0 OUTPUT ,
  @pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
    BEGIN
        SET NOCOUNT ON;

	    DECLARE 
			@vXMLText NVARCHAR(MAX),
			@sThisTableName VARCHAR(50) = 'eBookingHeli' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
			@vNow DATETIME2 = dbo.fnUTC8Now(),
			@sActionAffectedXML NVARCHAR(MAX) = '',
            @sDocHandle INT,
			@sSeqNo INT = 0,
			@sTicketNo INT = 0,
			@vMthEndYearMth VARCHAR(6);
		    
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

		SET @sBeginTranCount = @@trancount;
	 --   SET @vXMLText = CAST(@pXML AS NVARCHAR(MAX));
		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'SetBookingHeli', @vXMLText, 0 , '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetBookingHeli
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wBookingRid BIGINT,
				wTicketId BIGINT,
				wOrderNo NVARCHAR(20),
				wBookingLocation VARCHAR(20),
				wUseBlackCardFlag CHAR(1),
				wPaymentMethod  VARCHAR(10) ,
				wReceiptNo NVARCHAR(50),
				wRouteRid BIGINT,
				wDepartDt DATETIME2(7),
				wUnitAmt NUMERIC(18,4),
				wQuantity INT,
				wExpAmt NUMERIC(18,4),
				wTotalAmt NUMERIC(18,4),
				wCost NUMERIC(18,4),
				wHandlingFee NUMERIC(18,4),
				wCurrCode VARCHAR(6),
				wAdditionalExp NUMERIC(18,4),
				wRemark NVARCHAR(500),
				wBookingStatus VARCHAR (30),
				wUnqualifiedRid BIGINT,
				wSeqNo int,
				
				wCrtDt  DATETIME2(7),
				wCrtBy BIGINT,
				wUpdDt DATETIME2(7),
				wUpdBy BIGINT,
				wIsCharteredFlight CHAR(1),
				wChangeOrderCount INT
			);

		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
			IF EXISTS( SELECT 1 FROM eBookingHeli As HELI INNER JOIN #sDataSet_SetBookingHeli TEMPHELI ON TEMPHELI.wOrderNo = HELI.wOrderNo AND TEMPHELI.wBookingRid != HELI.wBookingRid  )
				throw 50001, 'Order Number already exist.', 1;		

			SELECT @vMthEndYearMth = MAX(wYearMth) FROM RollsMary.dbo.eSettleTran (NOLOCK);
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			---------------------------------------------------------------------------------------------
			-- Sync Expense to rollsmary
			---------------------------------------------------------------------------------------------
			IF @pActionType IN ('I', 'U') BEGIN
				DECLARE
					@vXMLInsertExp	NVARCHAR(MAX) = '',
					@vXMLRefundExp	NVARCHAR(MAX) = '',

					--@vPeriodCodeIn	VARCHAR(18),
					--@vPeriodYearMth	VARCHAR(6),
					--@vDate			DATE,
					--@vShift			INT,

					@vErrCode		INT = 0,
					@vErrMsg		NVARCHAR(MAX);

				--SELECT TOP 1 @vPeriodCodeIn = wPeriodCodeIn, @vPeriodYearMth = CONCAT(sp.wYear, sp.wMonth) FROM Rollsmary.dbo.mSettlePeriod sp WHERE wCompNo = @pMainCompNo AND @vNow BETWEEN sp.wStartDateTime AND sp.wEndDateTime;
				--SELECT TOP 1 @vShift = wShift, @vDate = wDate FROM RollsMary.dbo.eCompShift cs WHERE @vNow BETWEEN cs.wStartDateTime AND cs.wEndDateTime;

				ALTER TABLE #sDataSet_SetBookingHeli ADD 
					wPeriodCodeIn	VARCHAR(50) NOT NULL DEFAULT '',
					wYearMth		VARCHAR(6),
					wDate			DATE,
					wShift			CHAR(1)

				UPDATE
					tmp
				SET
					wPeriodCodeIn = sp.wPeriodCodeIn,
					wYearMth = CONCAT(sp.wYear, sp.wMonth),
					wDate = cs.wDate,
					wShift = cs.wShift
				FROM
					#sDataSet_SetBookingHeli tmp
				INNER JOIN
					dbo.eBooking b ON tmp.wBookingRid = b.RowID
				LEFT JOIN
					dbo.mServiceCounter sc ON b.wReqCounterRid = sc.RowID
				LEFT JOIN
					RollsMary.dbo.mSettlePeriod sp ON wCompNo = sc.wRollexCompNo AND b.wExpDt BETWEEN sp.wStartDateTime AND sp.wEndDateTime
				LEFT JOIN
					RollsMary.dbo.eCompShift cs ON cs.wCompNo = sc.wRollexCompNo AND b.wExpDt BETWEEN cs.wStartDateTime AND sp.wEndDateTime
				WHERE
					tmp.wPaymentMethod = 'DA'
				
				-- Check is already Mth end or not	
				IF EXISTS(SELECT 1 FROM #sDataSet_SetBookingHeli tmp WHERE wYearMth > @vMthEndYearMth) BEGIN
					SET @pErrMsg = CONCAT(@vMthEndYearMth, ' already month end, cannot insert expense on or before that.');
					THROW 50001, @pErrMsg, 1;
				END

				-- Changed Status To CONFIRM, ADD expense tran
				SET @vXMLInsertExp = (
					SELECT 
						RowID = 0, wCompNo = sc.wRollexCompNo, wCageCodeIn = c.wCageCodeIn, wTranNo = '', wDate = tmp.wDate,
						wCurDateTime = b.wExpDt, wShift = tmp.wShift, wAgentCodeIn = b.wDebitAgentCodeIn, wCardCodeIn = '', wCustName = ISNULL(a.wCName, ''),
						wShopName = '', wExpTypeCode = 'SHIP', wExpTargetCode = '', wExpCode = 'SHIP', wExpSubCode1 = '', wCurCode = tmp.wCurrCode,
						wRoomNo = '', wRoomCfmCode = '', wRoomBookDt = NULL, wRoomCheckInDt = NULL, wRoomDeptDt = NULL, wNight = 0, wUnit = tmp.wQuantity,
						wPrice = tmp.wUnitAmt, wRoomExpAmt = 0, wAmount = tmp.wTotalAmt, wExpLocation = sc.wDefaultHotelCode, wVoucherNo = '', wVoucherDt = NULL,
						wRemark = CONCAT(N'船票預訂: ', b.wRefNo), 
						wPeriodCodeIn = tmp.wPeriodCodeIn, wExpType = 'I', wExpGroup = 'CRM', wDeductType = '', wPrtPage = 0, wPrtRow = 0,
						wTotSetAmt = 0, wUpdBy = tmp.wUpdBy, wUpdDt = @vNow, wRefRid = tmp.RowID, wReferId = tmp.RowID, wExpSite = '',
						wReferUpdBy = '', wEliteCodeIn = '', wSettleInstantTranNo = '', wIsAdj = 'N', wForeignTranRefNo = '',
						wFxRateHKD = 1, wFxRateRMB = 1, 
						wExpDesc = N'',
						wExtUpdBy = ISNULL(u.wCName, ''), wInvoiceDateTime_CRM = b.wExpDt, wAmountActual_CRM = tmp.wExpAmt, wCardNo_CRM = '', 
						wAuthorizer_CRM = aAuth.wCName, wExpCategory = N'行', wGuid = '', wRequestAgentCodeIn = b.wReqAgentCodeIn,
						wIsDeposit = 'N', wIsDepositDone = 'N'
					FROM
						#sDataSet_SetBookingHeli tmp
					LEFT JOIN
						dbo.eBookingHeli bh ON tmp.RowID = bh.RowID
					LEFT JOIN
						dbo.eBooking b ON tmp.wBookingRid = b.RowID
					LEFT JOIN
						RollsMary.dbo.mAgent a ON b.wReqAgentCodeIn = a.wAgentCodeIn
					LEFT JOIN
						RollsMary.dbo.mAgent aAuth ON b.wApprovalAgentCodeIn = aAuth.wAgentCodeIn
					LEFT JOIN
						dbo.mServiceCounter sc ON b.wReqCounterRid = sc.RowID
					LEFT JOIN
						RollsMary.dbo.mCage c ON c.wCompNo = sc.wRollexCompNo AND c.wCageCode = '001' AND c.wStatus = 'A'
					LEFT JOIN
						RollsMary.dbo.mUsr u ON tmp.wUpdBy = u.RowID
					WHERE
						tmp.wBookingStatus = 'C' AND ISNULL(bh.wBookingStatus, '') != 'C'
					AND
						tmp.wPaymentMethod IN ('DA')
					FOR XML RAW('Record'), ROOT ('DataSet')
				)
				
				IF @vXMLInsertExp != '' BEGIN
					EXEC RollsMary.spa.SetExpTran 
						@pXML = @vXMLInsertExp, -- xml
						@pActionType = 'I', -- char(1)
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = @pNonceToken, -- varchar(64)
					    @pErrCode = @vErrCode OUTPUT, -- int
					    @pErrMsg = @vErrMsg OUTPUT -- nvarchar(200)	
				END
			END

			IF @pActionType IN ('U') BEGIN
				-- Changed Status From CONFIRM TO REFUND, VOID expense tran
				SET @vXMLRefundExp = (
					SELECT 
						RowID = 0, wCompNo = sc.wRollexCompNo, wCageCodeIn = c.wCageCodeIn, wTranNo = '', wDate = tmp.wDate,
						wCurDateTime = b.wExpDt, wShift = tmp.wShift, wAgentCodeIn = b.wDebitAgentCodeIn, wCardCodeIn = '', wCustName = ISNULL(a.wCName, ''),
						wShopName = '', wExpTypeCode = 'SHIP', wExpTargetCode = '', wExpCode = 'SHIP', wExpSubCode1 = '', wCurCode = tmp.wCurrCode,
						wRoomNo = '', wRoomCfmCode = '', wRoomBookDt = NULL, wRoomCheckInDt = NULL, wRoomDeptDt = NULL, wNight = 0, wUnit = tmp.wQuantity,
						wPrice = tmp.wUnitAmt, wRoomExpAmt = 0, wAmount = (-1 * tmp.wTotalAmt), wExpLocation = sc.wDefaultHotelCode, wVoucherNo = '', wVoucherDt = NULL,
						wRemark = CONCAT(N'船票預訂編號: ', b.wRefNo, N' 退款'), 
						wPeriodCodeIn = tmp.wPeriodCodeIn, wExpType = 'I', wExpGroup = 'CRM', wDeductType = '', wPrtPage = 0, wPrtRow = 0,
						wTotSetAmt = 0, wUpdBy = tmp.wUpdBy, wUpdDt = @vNow, wRefRid = tmp.RowID, wReferId = tmp.RowID, wExpSite = '',
						wReferUpdBy = '', wEliteCodeIn = '', wSettleInstantTranNo = '', wIsAdj = 'N', wForeignTranRefNo = '',
						wFxRateHKD = 1, wFxRateRMB = 1, 
						wExpDesc = N'',
						wExtUpdBy = ISNULL(u.wCName, ''), wInvoiceDateTime_CRM = b.wExpDt, wAmountActual_CRM = tmp.wExpAmt, wCardNo_CRM = '', 
						wAuthorizer_CRM = aAuth.wCName, wExpCategory = N'行', wGuid = '', wRequestAgentCodeIn = b.wReqAgentCodeIn,
						wIsDeposit = 'N', wIsDepositDone = 'N'
					FROM
						#sDataSet_SetBookingHeli tmp
					INNER JOIN
						dbo.eBookingHeli bh ON tmp.RowID = bh.RowID
					LEFT JOIN
						dbo.eBooking b ON tmp.wBookingRid = b.RowID
					LEFT JOIN
						RollsMary.dbo.mAgent a ON b.wReqAgentCodeIn = a.wAgentCodeIn
					LEFT JOIN
						RollsMary.dbo.mAgent aAuth ON b.wApprovalAgentCodeIn = aAuth.wAgentCodeIn
					LEFT JOIN
						dbo.mServiceCounter sc ON b.wReqCounterRid = sc.RowID
					LEFT JOIN
						RollsMary.dbo.mCage c ON c.wCompNo = sc.wRollexCompNo AND c.wCageCode = '001' AND c.wStatus = 'A'
					LEFT JOIN
						RollsMary.dbo.mUsr u ON tmp.wUpdBy = u.RowID
					WHERE
						tmp.wBookingStatus = 'RF' AND bh.wBookingStatus = 'C' AND tmp.wPaymentMethod IN ('DA')
					FOR XML RAW('Record'), ROOT ('DataSet')
				)

				IF @vXMLRefundExp != '' BEGIN
					EXEC RollsMary.spa.SetExpTran 
						@pXML = @vXMLRefundExp, -- xml
					    @pActionType = 'I', -- char(1)
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @vErrCode OUTPUT, -- int
					    @pErrMsg = @vErrMsg OUTPUT -- nvarchar(200)
				END
			END
			---------------------------------------------------------------------------------------------
			-- End Sync Expense
			---------------------------------------------------------------------------------------------

            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetBookingHeli
                    SET     RowID = 0,wSeqNo = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetBookingHeli;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
							IF @sSeqNo = 0
								BEGIN
									Select @sSeqNo = ISNULL(MAX(wSeqNo),1) From dbo.eBookingHeli 
									SET @sSeqNo = @sSeqNo + 1
								END
							ELSE
								BEGIN
									SET @sSeqNo = @sSeqNo + 1
								END
								 
							IF @sTicketNo = 0
							BEGIN
								Select @sTicketNo = ISNULL(MAX(wTicketId),1000000) From dbo.eBookingHeli 
								SET @sTicketNo = @sTicketNo + 1	
							END
							ELSE
								 SET @sTicketNo = @sTicketNo + 1	

                            UPDATE  #sDataSet_SetBookingHeli
                            SET     RowID = @sRowID,
									wBookingRid = @pBookingRid,
									wSeqNo = @sSeqNo,
									wTicketId = @sTicketNo
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
						
				   SET @pTicketId = @sTicketNo;
										
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
        INSERT  INTO dbo.[eBookingHeli]
                            (
								RowID,
								wBookingRid,
								wTicketId,
								wOrderNo,
								wBookingLocation,
								wUseBlackCardFlag,
								wPaymentMethod,
								wReceiptNo,
								wRouteRid,
								wDepartDt,
								wUnitAmt,
								wQuantity,
								wExpAmt,
								wTotalAmt,
								wCost,
								wHandlingFee,
								wCurrCode,
								wAdditionalExp,
								wRemark,	
								wStatus,
								wSeqNo,
								wCrtDt,
								wCrtBy,
								wUpdDt,
								wUpdBy,
								wBookingStatus,
								wUnqualifiedRid,
								wIsCharteredFlight,
								wChangeOrderCount
							)
                            SELECT
	            	            s.RowID,
								s.wBookingRid,
								s.wTicketId,
								s.wOrderNo,
								s.wBookingLocation,
								s.wUseBlackCardFlag,
								s.wPaymentMethod,
								s.wReceiptNo,
								s.wRouteRid,
								s.wDepartDt,
								s.wUnitAmt,
								s.wQuantity,
								s.wExpAmt,
								s.wTotalAmt,
								s.wCost,
								s.wHandlingFee,
								s.wCurrCode,
								s.wAdditionalExp,
								s.wRemark,
								'A',
								s.wSeqNo,
								s.wCrtDt,
								s.wUpdBy,
								s.wUpdDt,
								s.wUpdBy,
								s.wBookingStatus,
								ISNULL(s.wUnqualifiedRid, 0),
								s.wIsCharteredFlight,
								s.wChangeOrderCount
                            FROM    #sDataSet_SetBookingHeli s;
                END;
			ELSE IF @pActionType = 'U'
				BEGIN
					UPDATE bh
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
								bh.wRouteRid = tmp.wRouteRid,
								bh.wDepartDt = tmp.wDepartDt,
								bh.wAdditionalExp = tmp.wAdditionalExp,
								bh.wUnitAmt = tmp.wUnitAmt,
								bh.wQuantity = tmp.wQuantity,
								bh.wExpAmt = tmp.wExpAmt,
								bh.wTotalAmt = tmp.wTotalAmt,
								bh.wHandlingFee = tmp.wHandlingFee,
								bh.wRemark = tmp.wRemark, 
								bh.wBookingStatus = tmp.wBookingStatus,
								bh.wUnqualifiedRid = ISNULL(tmp.wUnqualifiedRid, 0),
								bh.wCost = tmp.wCost,
								bh.wPaymentMethod = tmp.wPaymentMethod,
								bh.wBookingLocation = tmp.wBookingLocation,
								bh.wUseBlackCardFlag = tmp.wUseBlackCardFlag,
								bh.wCurrCode = tmp.wCurrCode,
								bh.wOrderNo = tmp.wOrderNo,
								bh.wUpdBy = tmp.wUpdBy ,
                                bh.wUpdDt = @vNow,
								bh.wIsCharteredFlight = tmp.wIsCharteredFlight,
								bh.wChangeOrderCount = tmp.wChangeOrderCount,
								bh.wReceiptNo = tmp.wReceiptNo
                        FROM    dbo.eBookingHeli AS bh
                                INNER JOIN #sDataSet_SetBookingHeli tmp ON bh.wBookingRid = tmp.wBookingRid
                        WHERE   bh.wBookingRid = tmp.wBookingRid;	
				END
				Else IF @pActionType = 'D'
                        BEGIN	
						
						UPDATE bh
						SET 	bh.wUpdBy = tmp.wUpdBy,
                                bh.wUpdDt = @vNow,
								bh.wBookingStatus=tmp.wBookingStatus
                        FROM dbo.eBookingHeli AS bh
						INNER JOIN #sDataSet_SetBookingHeli tmp ON bh.RowID = tmp.RowID;
														
                        END;

			---------------------------------------------------------------------------------------------
			-- SetActionAffectedTableLog
			---------------------------------------------------------------------------------------------
			SET @sActionAffectedXML = (
				SELECT
					wActionSp = OBJECT_NAME(@@PROCID), wActionType = @pActionType, wNonceToken = @pNonceToken, 
					wRefTableName = @sThisTableName, wRefRid = tmp.RowID, wType = '', wCrtDt = @vNow
				FROM
					#sDataSet_SetBookingHeli tmp
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			EXEC spa.SetActionAffectedTableLog @sActionAffectedXML, 'I', @pMainCompNo, '', 0, ''

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

			-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
  FROM    #sDataSet_SetBookingHeli;
           
            RETURN;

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
			
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate != 0
					ROLLBACK;
	            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
			END
			ELSE
				THROW;

        END CATCH;
    
     EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetBookingHeli') IS NOT NULL DROP TABLE #sDataSet_SetBookingHeli
    END;

GO


