--sp_helptext 'spa.[SetShowTicketBooking]'

CREATE PROCEDURE [spa].[SetShowTicketBooking]      
    (    
  @pXML XML ,    
  @pActionType CHAR(1) , -- I/U/D    
  @pMainCompNo INT, 
  @pNonceToken VARCHAR(64),   
  @pReturnResultSet CHAR(1) = 'N',   
  @pBookingRid BIGINT,  
  @pBookingShowRid BIGINT OUTPUT,
  @pErrCode INT = 0 OUTPUT ,
  @pErrMsg NVARCHAR(200) = '' OUTPUT  
 )    
AS    
    BEGIN    
        SET NOCOUNT ON;
  
     DECLARE @sThisTableName VARCHAR(50) = 'eBookingShow' ,-- For RowID    
            @sBeginTranCount INT = 0 ,    
            @sRecCount INT = 0 ,    
            @sRuningIndex INT = 1 ,    
            @sRowID BIGINT = 0 ,
			@vNow DATETIME2 = dbo.fnUTC8Now(),
			@vMthEndYearMth VARCHAR(6),
			@vDateUsingCRM DATETIME2,
            @sDocHandle INT;    
                
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );    
             
        SET @sBeginTranCount = @@trancount;    
           
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;    
         
     --      
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,    
                *    
        INTO    #sDataSet_SetShowTicketBooking    
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)    
  WITH (    
    RowID bigint,  
    wBookingRid bigint,  
    wShowRid bigint,  
    wOrderNo nvarchar(30),  
    wTravelAgencyRid bigint,  
    wSupplier varchar(2),  
    wShowDt datetime2,  
    wCurrCode varchar(6),  
    wTypeQuantity int,  
    wTicketType nvarchar(50),  
    wAmount numeric(18, 4),  
    wTotalQuantity int,  
    wTotalAmt numeric(18, 4),  
    wExpenseAmt numeric(18, 4),  
    wTotalCost numeric(18, 4),  
    wPaymentMethod varchar(4),  
    wReceiptNo NVARCHAR(50),
    wUseBlackCard char(1),  
    wRemark nvarchar(500),  
    wStatus varchar(2),  
    wBookingStatus varchar(5),
	wUnqualifiedRid BIGINT
	,wHaveTicket char(1)
	,wOtherName nvarchar(100)
	,wScalpedTicket	char(1)
	,wGetTicketTime	datetime2(7)
    ,wCrtBy bigint,  
    wCrtDt datetime2(7),  
    wUpdBy bigint,  
    wUpdDt datetime2(7)  
   );    
   
   UPDATE #sDataSet_SetShowTicketBooking SET wBookingRid = @pBookingRid WHERE wBookingRid <= 0 ;
   --better don't put everything within try, for example    
      --getting mSysTable value    
      --getting currency, period, mCompany ...    
                
    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
/*
				DECLARE @errorMsg varchar(max);	

				IF  @pActionType = 'U' BEGIN
											SELECT  @errorMsg = CASE 										
																	WHEN eb.wPaymentMethod<>sb.wPaymentMethod and eb.wBookingStatus IN ('C','CL','UQ','CO','RF')  then 'Can not be updated PaymentMethod when booking status is '+sb.wBookingStatus  										
																	WHEN eb.wBookingStatus in ('RF','CL','UQ') AND  eb.wBookingStatus <> sb.wBookingStatus then eb.wBookingStatus + ' status can not be changed to status code ' + sb.wBookingStatus
																	WHEN eb.wBookingStatus ='C' AND  sb.wBookingStatus in ('P','CL','UQ') then eb.wBookingStatus + ' status can not be changed to status code ' + sb.wBookingStatus
																	WHEN eb.wBookingStatus ='P' AND  sb.wBookingStatus in ('RF','CO') then eb.wBookingStatus + ' status can not be changed to status code ' + sb.wBookingStatus								  
																END
											FROM eBookingShow eb inner join
											#sDataSet_SetShowTicketBooking sb ON eb.wBookingRid=sb.wBookingRid 		
										END
				ELSE IF @pActionType = 'D' BEGIN
												SELECT  @errorMsg =CASE 								  
																	  WHEN sb.wBookingStatus <> ('P') THEN 'Booking can not be deleted if it not "In-Progress"' 
																	END
												FROM eBookingShow eb inner join
												 #sDataSet_SetShowTicketBooking sb ON eb.wBookingRid=sb.wBookingRid			   
											END
			IF @errorMsg <> ''
				THROW 50001, @errorMsg, 1;

				IF  @pActionType IN ('I', 'U') BEGIN
					SELECT  @errorMsg = case 
								  when RTRIM(ISNULL(ebh.wOrderNo,'')) = '' then 'Order No is Missing' 
								  when ebh.wTravelAgencyRid <= 0 then 'Supplier is Missing'
								  when ebh.wShowRid <= 0  then 'Show is Missing'
								  when RTRIM(ISNULL(ebh.wPaymentMethod,'')) = '' then 'Payment Method is missing'	
								  when RTRIM(ISNULL(ebh.wOtherName,'')) = '' then 'Other name is missing'																  					 
							end
				from #sDataSet_SetShowTicketBooking ebh
			END
			IF @errorMsg <> ''
				THROW 50001, @errorMsg, 1;
*/

		    

			---------------------------------------------------------------------------------------------
			-- Sync Expense to rollsmary
			---------------------------------------------------------------------------------------------
			SELECT @vMthEndYearMth = MAX(wYearMth) FROM RollsMary.dbo.eSettleTran (NOLOCK);	
			SET @vDateUsingCRM = (SELECT TOP 1 wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'DATE_USING_CRM');
			SET @vDateUsingCRM = ISNULL(@vDateUsingCRM, '2099-12-31');

			IF @pActionType IN ('I', 'U') BEGIN
				DECLARE
					@vXMLInsertExp	NVARCHAR(MAX) = '',
					@vXMLRefundExp	NVARCHAR(MAX) = '',

					@vErrCode		INT = 0,
					@vErrMsg		NVARCHAR(MAX);

				ALTER TABLE #sDataSet_SetShowTicketBooking ADD 
					wPeriodCodeIn	VARCHAR(50) NOT NULL DEFAULT '',
					wYearMth		VARCHAR(6),
					wDate			DATE,
					wShift			CHAR(1)

				UPDATE
					tmp
				SET
					wPeriodCodeIn = ISNULL(sp.wPeriodCodeIn, CONCAT(sc.wRollexCompNo, '_', FORMAT(CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END, 'yyyyMM'), '_01')),
					wYearMth = ISNULL(sp.wYear + sp.wMonth, FORMAT(CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END, 'yyyyMM')),
					wDate = ISNULL(cs.wDate, CAST(CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END AS DATE)),
					wShift = ISNULL(cs.wShift, '1')
				FROM
					#sDataSet_SetShowTicketBooking tmp
				LEFT JOIN
					dbo.eBookingShow bf ON tmp.wBookingRid = bf.wBookingRid AND bf.wStatus = 'A'
				INNER JOIN
					dbo.eBooking b ON tmp.wBookingRid = b.RowID
				LEFT JOIN
					dbo.mServiceCounter sc ON b.wDebitCounterRid = sc.RowID
				LEFT JOIN
					RollsMary.dbo.mSettlePeriod sp ON wCompNo = sc.wRollexCompNo AND CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END BETWEEN sp.wStartDateTime AND sp.wEndDateTime
				LEFT JOIN
					RollsMary.dbo.eCompShift cs ON cs.wCompNo = sc.wRollexCompNo AND CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END BETWEEN cs.wStartDateTime AND cs.wEndDateTime
				WHERE
					(
						tmp.wBookingStatus = 'C' AND ISNULL(bf.wBookingStatus, 'P') != 'C'
					OR
						tmp.wBookingStatus = 'RF' AND ISNULL(bf.wBookingStatus, 'P') != 'RF'
					)
				
				SELECT 
					b.wCancelDebitDt, b.wDebitDt, sp.wYear + sp.wMonth, sp.*, cs.*
				FROM
					#sDataSet_SetShowTicketBooking tmp
				LEFT JOIN
					dbo.eBookingShow bf ON tmp.wBookingRid = bf.wBookingRid AND bf.wStatus = 'A'
				INNER JOIN
					dbo.eBooking b ON tmp.wBookingRid = b.RowID
				LEFT JOIN
					dbo.mServiceCounter sc ON b.wReqCounterRid = sc.RowID
				LEFT JOIN
					RollsMary.dbo.mSettlePeriod sp ON wCompNo = sc.wRollexCompNo AND CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END BETWEEN sp.wStartDateTime AND sp.wEndDateTime
				LEFT JOIN
					RollsMary.dbo.eCompShift cs ON cs.wCompNo = sc.wRollexCompNo AND CASE WHEN tmp.wBookingStatus = 'RF' THEN ISNULL(b.wCancelDebitDt, b.wDebitDt) ELSE b.wDebitDt END BETWEEN cs.wStartDateTime AND cs.wEndDateTime
				WHERE
					(
						tmp.wBookingStatus = 'C' AND ISNULL(bf.wBookingStatus, 'P') != 'C'
					OR
						tmp.wBookingStatus = 'RF' AND ISNULL(bf.wBookingStatus, 'P') != 'RF'
					)

				SELECT * FROM #sDataSet_SetShowTicketBooking;
				-- Check is already Mth end or not	
				IF EXISTS(SELECT 1 FROM #sDataSet_SetShowTicketBooking tmp WHERE wYearMth < @vMthEndYearMth) BEGIN
					SET @pErrMsg = CONCAT(@vMthEndYearMth, ' already month end, cannot insert expense on or before that.');
					THROW 50001, @pErrMsg, 1;
				END

				IF @vNow >= @vDateUsingCRM
				-- Changed Status To CONFIRM, ADD expense tran
				SET @vXMLInsertExp = (
					SELECT 
						RowID = 0, wCompNo = sc.wRollexCompNo, wCageCodeIn = c.wCageCodeIn, wTranNo = '', wDate = tmp.wDate,
						wCurDateTime = b.wExpDt, wShift = tmp.wShift, wAgentCodeIn = b.wDebitAgentCodeIn, wCardCodeIn = '', wCustName = ISNULL(a.wCName, ''),
						wShopName = '', wExpTypeCode = 'TICKET 1', wExpTargetCode = '', wExpCode = 'TICKET 1', wExpSubCode1 = '', wCurCode = tmp.wCurrCode,
						wRoomNo = '', wRoomCfmCode = '', wRoomBookDt = NULL, wRoomCheckInDt = NULL, wRoomDeptDt = NULL, wNight = 0, wUnit = 1,
						wPrice = CASE tmp.wBookingStatus WHEN 'RF' THEN -1 ELSE 1 END * CASE WHEN ISNULL(bh.wPaymentMethod, '') IN ('DA', 'GC') THEN tmp.wExpenseAmt ELSE 0 END,
						wRoomExpAmt = 0, 
						wAmount = CASE tmp.wBookingStatus WHEN 'RF' THEN -1 ELSE 1 END * CASE WHEN ISNULL(bh.wPaymentMethod, '') IN ('DA', 'GC') THEN tmp.wExpenseAmt ELSE 0 END,
						wExpLocation = sc.wDefaultHotelCode, wVoucherNo = '', wVoucherDt = tmp.wDate,
						wRemark = CONCAT(N'門票預訂: ', b.wRefNo, CASE tmp.wBookingStatus WHEN 'RF' THEN N'退款' ELSE N'' END), 
						wPeriodCodeIn = tmp.wPeriodCodeIn, wExpType = 'I', wExpGroup = 'RCRM', wDeductType = 'DC', wPrtPage = 0, wPrtRow = 0,
						wTotSetAmt = 0, wUpdBy = tmp.wUpdBy, wUpdDt = @vNow, wRefRid = tmp.wBookingRid, wReferId = tmp.wBookingRid, wExpSite = '',
						wReferUpdBy = '', wEliteCodeIn = '', wSettleInstantTranNo = '', wIsAdj = 'N', wForeignTranRefNo = '',
						wFxRateHKD = 1, wFxRateRMB = 1, 
						wExpDesc = N'',
						wExtUpdBy = ISNULL(u.wCName, ''), wInvoiceDateTime_CRM = b.wExpDt, 
						wAmountActual_CRM = CASE tmp.wBookingStatus WHEN 'RF' THEN -1 ELSE 1 END * tmp.wTotalAmt,
						wCardNo_CRM = '', 
						wAuthorizer_CRM = aAuth.wCName, wExpCategory = N'樂', wGuid = '', wRequestAgentCodeIn = b.wReqAgentCodeIn,
						wIsDeposit = 'N', wIsDepositDone = 'N', wProductCategory = '', wProductDetail = ''
					FROM
						#sDataSet_SetShowTicketBooking tmp
					LEFT JOIN
						dbo.eBookingShow bh ON tmp.wBookingRid = bh.wBookingRid AND bh.wStatus = 'A'
					LEFT JOIN
						dbo.eBooking b ON tmp.wBookingRid = b.RowID
					LEFT JOIN
						RollsMary.dbo.mAgent a ON b.wReqAgentCodeIn = a.wAgentCodeIn
					LEFT JOIN
						RollsMary.dbo.mAgent aAuth ON b.wApprovalAgentCodeIn = aAuth.wAgentCodeIn
					LEFT JOIN
						dbo.mServiceCounter sc ON b.wDebitCounterRid = sc.RowID
					LEFT JOIN
						RollsMary.dbo.mCage c ON c.wCompNo = sc.wRollexCompNo AND c.wCageCode = '001' AND c.wStatus = 'A'
					LEFT JOIN
						RollsMary.dbo.mUsr u ON tmp.wUpdBy = u.RowID
					WHERE
						(
							tmp.wBookingStatus = 'C' AND ISNULL(bh.wBookingStatus, 'P') != 'C'
						OR
							tmp.wBookingStatus = 'RF' AND ISNULL(bh.wBookingStatus, 'P') != 'RF'
						)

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
					
					IF @vErrCode != 0 BEGIN
						SET @pErrMsg = @vErrMsg;
						THROW 50001, @pErrMsg, 1;
					END
				END
			END

			---------------------------------------------------------------------------------------------
			-- End Sync Expense
			---------------------------------------------------------------------------------------------

        IF @pActionType = 'I'    
            BEGIN    
   -- Set RowID by Sequence    
                UPDATE  #sDataSet_SetShowTicketBooking    
                SET     RowID = 0;    
                SELECT  @sRecCount = COUNT(*)    
                FROM    #sDataSet_SetShowTicketBooking;    
                WHILE @sRuningIndex <= @sRecCount    
                    BEGIN    
                        EXEC spq.GetRowID @pMainCompNo, @sThisTableName,    
                            @sRowID OUTPUT;    
         
                        UPDATE  #sDataSet_SetShowTicketBooking    
                        SET     RowID = @sRowID    
                        WHERE   wRowNum = @sRuningIndex;    
                        SET @sRuningIndex = @sRuningIndex + 1;    
                    END;
    
   -- MAIN Logic here, example here is inserting dataset to eIOUPenalty    
                INSERT INTO [dbo].[eBookingShow]  
          (  
        RowID,   
        wBookingRid,   
        wShowRid,   
        wOrderNo,   
        wTravelAgencyRid,   
        wSupplier,   
        wShowDt,   
        wCurrCode,   
        --wTypeQuantity,   
        --wTicketType,   
        --wAmount,   
        wTotalQuantity,   
        wTotalAmt,   
        wExpenseAmt,   
        wTotalCost,   
        wPaymentMethod,   
        wReceiptNo,  
        wUseBlackCard,   
        wRemark,   
		wStatus,   
        wBookingStatus
		,wUnqualifiedRid
		,wHaveTicket 
		,wOtherName 
		,wScalpedTicket	
		,wGetTicketTime	
        ,wCrtBy,
        wCrtDt,   
        wUpdBy,   
	wUpdDt)   
     SELECT  
        ers.RowID,   
        @pBookingRid,   
        ers.wShowRid,   
        ers.wOrderNo,   
        ers.wTravelAgencyRid,   
        ers.wSupplier,   
        ers.wShowDt,   
        ers.wCurrCode,   
        --ers.wTypeQuantity,   
        --ers.wTicketType,   
        --ers.wAmount,   
        ers.wTotalQuantity,   
        ers.wTotalAmt,   
        ers.wExpenseAmt,   
        ers.wTotalCost,   
        ers.wPaymentMethod,   
        ers.wReceiptNo,   
        ers.wUseBlackCard,   
        ers.wRemark,   
        ers.wStatus,   
        ers.wBookingStatus
		,ISNULL(ers.wUnqualifiedRid, 0)
		,ers.wHaveTicket 
		,ers.wOtherName 
		,ers.wScalpedTicket	
		,ers.wGetTicketTime	
        ,ers.wCrtBy,   
        ers.wCrtDt,   
        ers.wUpdBy,   
        ers.wUpdDt           
          FROM #sDataSet_SetShowTicketBooking ers;  
    
            END;    
    
  ELSE IF @pActionType = 'U'    
  BEGIN    
        UPDATE  ers  
                        SET                
       --ers.RowID = tmp.RowID,   
       --ers.wBookingRid = tmp.wBookingRid,   
       ers.wShowRid = tmp.wShowRid,  
       ers.wOrderNo =  tmp.wOrderNo,  
       ers.wTravelAgencyRid = tmp.wTravelAgencyRid,  
       ers.wSupplier = tmp.wSupplier,    
       ers.wShowDt = tmp.wShowDt,   
       ers.wCurrCode = tmp.wCurrCode,   
       --ers.wTypeQuantity = tmp.wTypeQuantity,   
       --ers.wTicketType = tmp.wTicketType,   
       --ers.wAmount = tmp.wAmount,   
       ers.wTotalQuantity = tmp.wTotalQuantity,    
       ers.wTotalAmt = tmp.wTotalAmt,   
       ers.wExpenseAmt = tmp.wExpenseAmt,   
       ers.wTotalCost = tmp.wTotalCost,  
       ers.wPaymentMethod = tmp.wPaymentMethod,   
       ers.wReceiptNo = tmp.wReceiptNo,   
       ers.wUseBlackCard = tmp.wUseBlackCard,    
       ers.wRemark = tmp.wRemark,   
       ers.wStatus = tmp.wStatus,   
       ers.wBookingStatus = tmp.wBookingStatus
	   ,ers.wUnqualifiedRid = ISNULL(tmp.wUnqualifiedRid, 0)
	   ,ers.wHaveTicket = tmp.wHaveTicket 
	   ,ers.wOtherName = tmp.wOtherName
	   ,ers.wScalpedTicket	= tmp.wScalpedTicket	
	   ,ers.wGetTicketTime	= tmp.wGetTicketTime
       
       ,ers.wCrtBy = tmp.wCrtBy,    
       ers.wCrtDt = tmp.wCrtDt,   
       ers.wUpdBy = tmp.wUpdBy,   
       ers.wUpdDt = tmp.wUpdDt  
  
                        FROM    dbo.eBookingShow AS ers  
                                INNER JOIN #sDataSet_SetShowTicketBooking tmp ON ers.RowID = tmp.RowID  
                        WHERE   ers.RowID = tmp.RowID;  
    
  END;    
  
   ELSE IF @pActionType = 'D'  
                        BEGIN  
       UPDATE  ers  
       SET  
       ers.wBookingStatus = 'DL',
	     ers.wStatus = 'T',
	   ers.wUpdDt = dbo.fnUTC8Now()
       FROM    dbo.eBookingShow AS ers  
		INNER JOIN #sDataSet_SetShowTicketBooking tmp ON ers.RowID = tmp.RowID  
        WHERE   ers.RowID = tmp.RowID;                              
  END;             
  IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
		
		SELECT TOP 1 @pBookingShowRid = RowID FROM #sDataSet_SetShowTicketBooking;
		-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID FROM    #sDataSet_SetShowTicketBooking;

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

		IF OBJECT_ID('tempdb..#sDataSet_SetShowTicketBooking') IS NOT NULL
			DROP TABLE #sDataSet_SetShowTicketBooking

    END;