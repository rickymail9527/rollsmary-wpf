SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetHotelChangeCheckIn]
@pXML XML,
@pActionType CHAR(1),
@pMainCompNo INT,
@pNonceToken VARCHAR(64),
@pReturnResultSet CHAR(1) = 'N',
@pNewBookingRoomRid BIGINT OUTPUT,
@pErrCode INT = 0 OUTPUT,
@pErrMsg NVARCHAR(200) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

	SET @pNewBookingRoomRid=-1;

	DECLARE @sThisTableName VARCHAR(50) = 'eHotelChange', @sRowID BIGINT = 0,@sDocHandle INT,@wSeqNo INT=0;

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SET NOCOUNT ON;

	IF OBJECT_ID('tempdb..#DataSet_SetHotelChange') IS NOT NULL DROP TABLE #DataSet_SetHotelChange
	   
	SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID ),*
	INTO #DataSet_SetHotelChange
	FROM OPENXML (@sDocHandle, 'DataSet/GetHotelChangeDateCheckInByBookingRoomIdResult', 1)
	WITH(
		 RowID BIGINT
		,wHotelBookingRid BIGINT
		,wRoomBookingRid BIGINT
		,wHotelRid BIGINT
		,wHotelRoomRid BIGINT
		,wAllotmentRid BIGINT
		,wAllotmentName VARCHAR(30)
		,wOrderNo VARCHAR(60)
		,wBedType VARCHAR(30)
		,wStartDate DATE
		,wEndtDate DATE
		,wDayOfStay INT
		,wPaymentMethod VARCHAR(30)
		,wCashReceiptNo VARCHAR(40)
		,wCashTransferReceiptNo VARCHAR(40)
		,wGetKeyMethod VARCHAR(30)
		,wCurrCode CHAR(3)
		,wIncludeBreakfast CHAR(1)
		,wUseExtraAllotment CHAR(1)
		,wUseUpAllotment CHAR(1)
		,wTotalAmount NUMERIC(18,4)
		,wTotalCost NUMERIC(18,4)                           
		,wRoomNo NVARCHAR(20)
		,wRemark NVARCHAR(500)
		,wUpdDt DATETIME2(7)
		,wUpdBy BIGINT
		,wReqUserRid BIGINT
		,wRequestStaffRid BIGINT
		,wStaffReqForAmendments VARCHAR(200)
		,wReqDepartment VARCHAR(30)
		,wDebitDate DATETIME2(7)
		,wAssistanceBookerName NVARCHAR(50)
		,wAssistanceBookerPhone VARCHAR(100)
		,wNewStartDate DATETIME2(7)
		,wNewEndDate DATETIME2(7)
		,UseBlackCard CHAR(1)
		,UpdateCheckInPass CHAR(1)
		,wAction VARCHAR(5)
		,wReGetKey CHAR(1)
		,wIsHotelChangeRecord CHAR(1)
		,wReqCounterRid	bigint
		,wAsstBooker nvarchar(50)	
		,wAssBookerTel	varchar(100)
		,wApprovalAgentCodeIn VARCHAR(14)
	);
	
	DECLARE @dayOfStay INT=0, @roomPrice NUMERIC(18,4)=0,@roomCoast NUMERIC(18,4)=0,@totalAmount NUMERIC(18,4)=0,@totalCost NUMERIC(18,4)=0,@breakFastCoast NUMERIC(18,4)=0;
	DECLARE @newStartDate DATE,@newEndDate DATE,@startDate DATE,@endDate DATE,@updateBy BIGINT,@reGetKey CHAR(1);
	DECLARE @roomBookingRowId BIGINT,@wIsHotelChangeRecord CHAR(1),@includeBreakfast CHAR(1),@updateCheckInPass CHAR(1),@action VARCHAR(5);

	DECLARE @keyPasscode VARCHAR(8) = 1000000-ceiling(rand()*100000),@paymentMethod VARCHAR(30)='';
	DECLARE @pwRequestIRId BIGINT=-1,@sHotelBookingRid BIGINT=-1,@sOriAmount NUMERIC(18,4)=0;

	SELECT @startDate=wStartDate, @endDate=wEndtDate, @newStartDate=wNewStartDate, @newEndDate=wNewEndDate, @roomBookingRowId=wRoomBookingRid,@dayOfStay=wDayOfStay,
			@includeBreakfast=wIncludeBreakfast,@wIsHotelChangeRecord=wIsHotelChangeRecord,@updateCheckInPass=UpdateCheckInPass
			,@totalAmount=wTotalAmount,@totalCost=wTotalCost, @action=wAction,@updateBy=wUpdBy,
			@paymentMethod=wPaymentMethod,@reGetKey=wReGetKey
	FROM #DataSet_SetHotelChange

	DECLARE @isChangedDates SMALLINT=0;
	IF (@startDate<>@newStartDate OR @endDate<>@newEndDate)
		SET @isChangedDates=1;
	ELSE 
		SET @updateCheckInPass='N';

	SELECT TOP 1 @pwRequestIRId=wRequestRid,@sOriAmount=wTotalAmount,@sHotelBookingRid=wHotelBookingRid FROM dbo.eBookingRoom WHERE RowID=@roomBookingRowId

	UPDATE #DataSet_SetHotelChange SET wStartDate=@newStartDate,wEndtDate=wNewEndDate;

	DECLARE @roomBookingStatus VARCHAR(3)= 'C';

	IF @action ='CL' SET @roomBookingStatus='RF';

BEGIN TRY

	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN;
	END;

	---------- Insert and updates
	DECLARE @newBookingRoomRowId BIGINT=0;

	IF @isChangedDates=1 OR @action = 'CL'
	BEGIN
		UPDATE ALT
		SET	ALT.wBookedQty = (CASE WHEN (ALT.wBookedQty-1) < 0 THEN 0 ELSE (ALT.wBookedQty-1) END),
		ALT.wExtraQty = (CASE WHEN CHK.wExtraRoom='Y' THEN (CASE WHEN (ALT.wExtraQty-1) < 0 THEN 0 ELSE (ALT.wExtraQty-1) END)
									ELSE ALT.wExtraQty
									END),
		wUpdBy=@updateBy,
		wUpdDt=dbo.fnUTC8Now()
		FROM dbo.eAllotmentHotelDaily ALT
		INNER JOIN dbo.eHotelCheckIn CHK ON ALT.wDate = CHK.wBookingDate
			AND CHK.wRoomBookingRid= @roomBookingRowId
			AND ALT.wAllotmentGroupRid=CHK.wAllotmentGroupRid
			AND ALT.wRoomRid=CHK.wRoomRid
			AND ALT.wDate=CHK.wBookingDate
			AND CHK.wStatus='A'
		INNER JOIN dbo.eBookingRoom EBR ON EBR.RowID = CHK.wRoomBookingRid 
			AND (EBR.wBookingStatus='C' OR EBR.wBookingStatus='CI');
	
		IF @action = 'CL'
		BEGIN
			UPDATE dbo.eHotelCheckIn
			SET wStatus='T',
				wUpdBy=@updateBy,
				wUpdDt=dbo.fnUTC8Now()
			WHERE wRoomBookingRid=@roomBookingRowId AND wStatus='A';
		END
		ELSE
		BEGIN
			UPDATE dbo.eHotelCheckIn
			SET wStatus='T',
				wUpdBy=@updateBy,
				wUpdDt=dbo.fnUTC8Now()
			WHERE wRoomBookingRid=@roomBookingRowId
			AND (wBookingDate<@newStartDate OR wBookingDate>@newEndDate);

			DELETE FROM dbo.eHotelCheckIn WHERE wRoomBookingRid=@roomBookingRowId AND wStatus='A';
		END
	END

	IF @isChangedDates=1 AND @action<>'CL'
	BEGIN
		SET @wIsHotelChangeRecord='N'
		EXEC spq.GetRowID @pMainCompNo, 'eBookingRoom',@newBookingRoomRowId OUTPUT;
		SET @pNewBookingRoomRid=@newBookingRoomRowId
		INSERT INTO [dbo].[eBookingRoom]
				   ([RowID]
				   ,[wHotelBookingRid]
				   ,[wRequestRid]
				   ,[wHotelRid]
				   ,[wHotelRoomRid]
				   ,[wTravelAgencyRid]
				   ,[wOrderNo]
				   ,[wBedType]
				   ,[wStartDate]
				   ,[wEndtDate]
				   ,[wDayOfStay]
				   ,[wPaymentMethod]
				   ,[wReceiptNo]
				   ,[wVoucherNo]
				   ,[wConfirmationNo]
				   ,[wCashReceiptNo]
				   ,[wCashTransferReceiptNo]
				   ,[wGetKeyMethod]
				   ,[wCurrCode]
				   ,[wUseMemberCard]
				   ,[wIncludeBreakfast]
				   ,[wUseExtraAllotment]
				   ,[wUseUpAllotment]
				   ,[wTotalAmount]
				   ,[wAdditionalFee]
				   ,[wActualTotalAmount]
				   ,[wTotalCost]
				   ,[wRoomNo]
				   ,[wGetKeyPasscode]
				   ,[wHasStaffGetKey]
				   ,[wHasClientGetKey]
				   ,[wReGetKeyDate]
				   ,[wSmsCount]
				   ,[wIsConsigned]
				   ,[wSameFloor]
				   ,[wRoomExpenseState]
				   ,[wCallCustomer]
				   ,[wQuickCollectKey]
				   ,[wIsCleaning]
				   ,[wWarmReminderSMS]
				   ,[wNoteRemark]
				   ,[wIsConnectedRoom]
				   ,[wRemark]
				   ,[wCrtDt]
				   ,[wCrtBy]
				   ,[wUpdDt]
				   ,[wUpdBy]
				   ,[wStatus]
				   ,[wAllotmentGroupRid]
				   ,[wRoomSMSSent]
				   ,[wDisplayAgencyHotel]
				   ,[wUseAgencyAllotment]
				   ,wBookingStatus
				   ,[wCounterRid]
				   ,[wSeqNo]
				   ,wReqCounterRid
				   ,wAsstBooker
				   ,wAssBookerTel
				   ,wReqDepartment
				   ,wReqUserRid
				   ,wApprovalAgentCodeIn
				  )
			SELECT 
					@newBookingRoomRowId
					,BR.wHotelBookingRid
					,BR.wRequestRid
					,BR.wHotelRid
					,BR.wHotelRoomRid
					,BR.wTravelAgencyRid
					,TMP.wOrderNo
					,BR.wBedType
					,@newStartDate
					,@newEndDate
					,TMP.wDayOfStay
					,TMP.wPaymentMethod
					,BR.wReceiptNo
					,BR.wVoucherNo
					,BR.wConfirmationNo
					,BR.wCashReceiptNo
					,BR.wCashTransferReceiptNo
					,TMP.wGetKeyMethod
					,BR.wCurrCode
					,TMP.UseBlackCard
					,TMP.wIncludeBreakfast
					,TMP.wUseExtraAllotment
					,TMP.wUseUpAllotment
					,@totalAmount
					,BR.wAdditionalFee
					,(CASE WHEN (@paymentMethod='DA' OR @paymentMethod='RC' OR @paymentMethod='GC') THEN @totalAmount ELSE 0 END)
					,@totalCost
					,BR.wRoomNo
					,(CASE WHEN @updateCheckInPass = 'Y' THEN @keyPasscode ELSE BR.wGetKeyPasscode END)
					,(CASE WHEN @reGetKey = 'Y' THEN 'N' ELSE BR.wHasStaffGetKey END)
					,(CASE WHEN @reGetKey = 'Y' THEN 'N' ELSE BR.wHasClientGetKey END)					
					,BR.wReGetKeyDate
					,BR.wSmsCount
					,BR.wIsConsigned
					,BR.wSameFloor
					,BR.wRoomExpenseState
					,BR.wCallCustomer
					,BR.wQuickCollectKey
					,BR.wIsCleaning
					,BR.wWarmReminderSMS
					,BR.wNoteRemark
					,BR.wIsConnectedRoom
					,TMP.wRemark
					,dbo.fnUTC8Now()
					,TMP.wUpdBy
					,dbo.fnUTC8Now()
					,TMP.wUpdBy
					,'A'
					,TMP.wAllotmentRid
					,BR.wRoomSMSSent
					,BR.wDisplayAgencyHotel
					,BR.wUseAgencyAllotment
					,'C'
					,BR.wCounterRid
					,BR.wSeqNo
					,TMP.wReqCounterRid
					,TMP.wAsstBooker
					,TMP.wAssBookerTel
					,TMP.wReqDepartment
					,TMP.wReqUserRid
					,TMP.wApprovalAgentCodeIn
			FROM (SELECT * FROM dbo.eBookingRoom WHERE RowID=@roomBookingRowId AND wStatus='A') BR
			INNER JOIN #DataSet_SetHotelChange TMP ON BR.RowID = TMP.wRoomBookingRid

		UPDATE BKR
		SET BKR.wStatus='T'
			,BKR.wBookingStatus='CL'
			,BKR.[wUpdDt] = dbo.fnUTC8Now()
			,BKR.[wUpdBy] = TMP.wUpdBy
			,BKR.[wCancelDebitDt] = dbo.fnUTC8Now()
			,BKR.[wCancelDt] = dbo.fnUTC8Now()
			,BKR.[wCancelBy] = TMP.wUpdBy			  
		FROM dbo.[eBookingRoom] BKR
		INNER JOIN #DataSet_SetHotelChange TMP ON BKR.RowID = TMP.[wRoomBookingRid];

		UPDATE #DataSet_SetHotelChange SET [wRoomBookingRid]=@newBookingRoomRowId,RowId=@newBookingRoomRowId;
	END

	-- Check Record Is present in eHotelChange
	IF @wIsHotelChangeRecord='N'
	BEGIN
		-- Set RowID by Sequence
		EXEC spq.GetRowID @pMainCompNo, @sThisTableName,@sRowID OUTPUT;
		INSERT INTO [dbo].[eHotelChange]
			   ([RowID]
			   ,[wRoomBookingRid]
			   ,[wAllotmentRid]
			   ,[wAction]
			   ,[wRequestDeptCd]
			   ,[wRequestStaffRid]
			   ,[wAsstBooker]
			   ,[wAsstBookerPhone]
			   ,[wOriStartDate]
			   ,[wOriEndDate]
			   ,[wNewStartDate]
			   ,[wNewEndDate]
			   ,[wDayOfStay]
			   ,[wDebitDt]
			   ,[wExpDt]
			   ,[wVoucherNo]
			   ,[wCashReceiptNo]
			   ,[wCashTransferReceiptNo]
			   ,[wUseMemeberCard]
			   ,[wUseExtraAllotment]
			   ,[wUseUpAllotment]
			   ,[wGetKeyMethod]
			   ,[wReGetKey]
			   ,[wChangeCheckinPwd]
			   ,[wCurrCode]
			   ,[wPaymentMethod]
			   ,[wRemark]
			   ,[wCrtDt]
			   ,[wCrtBy]
			   ,[wUpdDt]
			   ,[wUpdBy]
			   ,[wReqCounterRid]
			   ,[wOrderNo]
			   ,[wAmountChange])
		 SELECT
			   @sRowID
			   ,hotelChange.RowId
			   ,hotelChange.wAllotmentRid
			   ,hotelChange.wAction
				,hotelChange.wReqDepartment
			   ,hotelChange.wRequestStaffRid 
			   ,hotelChange.wAsstBooker 
			   ,hotelChange.wAssBookerTel
			   ,hotelChange.wStartDate
			   ,hotelChange.wEndtDate
			   ,hotelChange.wNewStartDate
			   ,hotelChange.wNewEndDate
			   ,hotelChange.wDayOfStay
			   ,hotelChange.wUpdDt
			   ,hotelChange.wUpdDt
			   ,''--wVoucherNo --- pending
			   ,hotelChange.wCashReceiptNo
			  ,hotelChange.wCashTransferReceiptNo
			  ,hotelChange.UseBlackCard  
			  ,hotelChange.wUseExtraAllotment
			  ,hotelChange.wUseUpAllotment
			  ,hotelChange.wGetKeyMethod
			  ,hotelChange.wReGetKey
			  ,hotelChange.UpdateCheckInPass
			  ,hotelChange.wCurrCode
			  ,hotelChange.wPaymentMethod
			  ,hotelChange.wRemark
			  ,dbo.fnUTC8Now()
			  ,hotelChange.wUpdBy
			  ,dbo.fnUTC8Now()
			  ,hotelChange.wUpdBy
			  ,hotelChange.wReqCounterRid
			  ,hotelChange.wOrderNo
			  ,(@totalAmount-@sOriAmount)
		FROM #DataSet_SetHotelChange hotelChange

		----if new record not inserted into eBookingRoom then update eBooking
		IF @newBookingRoomRowId <= 0
		BEGIN
			--update eBookingRoom
			IF @action='CL'
			BEGIN
				SET @roomBookingStatus='RF';
				EXEC spa.SetBookingStatus @pwRequestIRId,@updateBy,@sHotelBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				UPDATE BKR
				   SET 
					   BKR.wBookingStatus = @roomBookingStatus
					  ,BKR.[wUpdDt] = dbo.fnUTC8Now()
					  ,BKR.[wUpdBy] = @updateBy
					  ,BKR.[wCancelDebitDt] = dbo.fnUTC8Now()
					  ,BKR.[wCancelDt] = dbo.fnUTC8Now()
					  ,BKR.[wCancelBy] = @updateBy	
				FROM dbo.[eBookingRoom] BKR
				WHERE BKR.RowID = @roomBookingRowId;
			END
			ELSE
			BEGIN
				SET @roomBookingStatus='C';
				UPDATE BKR
				   SET 
					 BKR.wTotalAmount = @totalAmount
					  ,BKR.wActualTotalAmount = (CASE WHEN (@paymentMethod='DA' OR @paymentMethod='RC' OR @paymentMethod='GC') THEN @totalAmount ELSE 0 END)
					  ,BKR.wStartDate= @newStartDate
					  ,BKR.wEndtDate= @newEndDate
					  ,BKR.wTotalCost = @totalCost
					  ,BKR.wIncludeBreakfast=@includeBreakfast
					  ,BKR.wBookingStatus = @roomBookingStatus
					  ,BKR.wUpdDt = dbo.fnUTC8Now()
					  ,BKR.wUpdBy = @updateBy
					  ,BKR.wReqCounterRid = TMP.wReqCounterRid
					  ,BKR.wReqDepartment = TMP.wReqDepartment
					  ,BKR.wReqUserRid = TMP.wReqUserRid
					  ,BKR.wAsstBooker = TMP.wAsstBooker
					  ,BKR.wAssBookerTel =TMP.wAssBookerTel
					  ,BKR.wApprovalAgentCodeIn =TMP.wApprovalAgentCodeIn
				FROM dbo.eBookingRoom BKR
				INNER JOIN #DataSet_SetHotelChange TMP ON BKR.RowID = TMP.wRoomBookingRid
				WHERE BKR.RowID = @roomBookingRowId
			END
		END
	END
	ELSE
	BEGIN
		IF @action='CL'
		BEGIN
			UPDATE HTCNG
			   SET 
				   HTCNG.[wAction] = @action		  
				  ,HTCNG.[wRemark] = TMP.wRemark
				  ,HTCNG.[wUpdDt] = dbo.fnUTC8Now()
				  ,HTCNG.[wUpdBy] = TMP.wUpdBy
			FROM dbo.eHotelChange HTCNG
			INNER JOIN #DataSet_SetHotelChange TMP ON HTCNG.wRoomBookingRid = TMP.wRoomBookingRid	
	
			EXEC spa.SetBookingStatus @pwRequestIRId,@updateBy,@sHotelBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
		
			UPDATE BKR
				SET 
				   BKR.wBookingStatus='RF'
				  ,BKR.wUpdDt = dbo.fnUTC8Now()
				  ,BKR.wUpdBy = @updateBy
				  ,BKR.wCancelDebitDt = dbo.fnUTC8Now()
				  ,BKR.wCancelDt = dbo.fnUTC8Now()
				  ,BKR.wCancelBy = @updateBy
			FROM dbo.eBookingRoom BKR
			WHERE RowID = @roomBookingRowId
		END
		ELSE
		BEGIN	
			--update eBookingRoom
			UPDATE BKR
			   SET 				
				   BKR.wTotalAmount = @totalAmount
				  ,BKR.wActualTotalAmount = (CASE WHEN (@paymentMethod='DA' OR @paymentMethod='RC' OR @paymentMethod='GC') THEN @totalAmount ELSE 0 END)
				  ,BKR.wBookingStatus=@roomBookingStatus			
				  ,BKR.wTotalCost = @totalCost
				  ,BKR.wIncludeBreakfast = @includeBreakfast
				  ,BKR.wOrderNo = TMP.wOrderNo
				  ,BKR.wUpdDt = dbo.fnUTC8Now()
				  ,BKR.wAllotmentGroupRid=TMP.wAllotmentRid
				  ,BKR.wGetKeyMethod=TMP.wGetKeyMethod
				  ,BKR.wUpdBy = TMP.wUpdBy
				  ,BKR.wReqCounterRid = TMP.wReqCounterRid
				  ,BKR.wReqDepartment = TMP.wReqDepartment
				  ,BKR.wReqUserRid = TMP.wReqUserRid
				  ,BKR.wAsstBooker = TMP.wAsstBooker
				  ,BKR.wAssBookerTel =TMP.wAssBookerTel
				  ,BKR.wApprovalAgentCodeIn =TMP.wApprovalAgentCodeIn
			FROM dbo.[eBookingRoom] BKR
			INNER JOIN #DataSet_SetHotelChange TMP ON BKR.RowID = TMP.[wRoomBookingRid]

			---update change check in
			UPDATE HTCNG
			   SET 
				   HTCNG.wAction = TMP.wAction
				  ,HTCNG.wOriStartDate= TMP.wNewStartDate
				  ,HTCNG.wOriEndDate = TMP.wNewEndDate
				  ,HTCNG.wNewStartDate = TMP.wNewStartDate
				  ,HTCNG.wNewEndDate = TMP.wNewEndDate
				  ,HTCNG.wDayOfStay = TMP.wDayOfStay			  
				  ,HTCNG.wAllotmentRid =TMP.wAllotmentRid
				  ,HTCNG.wUseMemeberCard = TMP.UseBlackCard
				  ,HTCNG.wUseExtraAllotment = TMP.wUseExtraAllotment
				  ,HTCNG.wUseUpAllotment = TMP.wUseUpAllotment
				  ,HTCNG.wGetKeyMethod = TMP.wGetKeyMethod
				  ,HTCNG.wReGetKey = TMP.wReGetKey
				  ,HTCNG.wChangeCheckinPwd = TMP.UpdateCheckInPass			  
				  ,HTCNG.wPaymentMethod = TMP.wPaymentMethod
				  ,HTCNG.wRemark = TMP.wRemark
				  ,HTCNG.wUpdDt = dbo.fnUTC8Now()
				  ,HTCNG.wUpdBy = TMP.wUpdBy
				  ,HTCNG.wAsstBookerPhone=TMP.wAssBookerTel
				  ,HTCNG.wAsstBooker=TMP.wAsstBooker
				  ,HTCNG.wRequestStaffRid =TMP.wRequestStaffRid
				  ,HTCNG.wRequestDeptCd =TMP.wReqDepartment
				  ,HTCNG.wReqCounterRid=TMP.wReqCounterRid
				  ,HTCNG.wOrderNo=TMP.wOrderNo
				  ,HTCNG.wAmountChange=(@totalAmount-@sOriAmount)
			FROM dbo.[eHotelChange] HTCNG
			INNER JOIN #DataSet_SetHotelChange TMP ON HTCNG.[wRoomBookingRid] = TMP.[wRoomBookingRid]	
			END	
		END


		IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
             COMMIT;
                END;
   
        -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #DataSet_SetHotelChange;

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

		IF OBJECT_ID('tempdb..#DataSet_SetHotelChange') IS NOT NULL DROP TABLE #DataSet_SetHotelChange;
END;
GO
