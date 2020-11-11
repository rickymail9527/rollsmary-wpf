SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetHotelDailyCheckInAftereHotelChange]
@pXML XML,
@pActionType CHAR(1),
@pMainCompNo INT,
@pNonceToken VARCHAR(64),
@pNewBookingRoomRid BIGINT,
@pReturnResultSet CHAR(1) = 'N',
@pErrCode INT = 0 OUTPUT ,
@pErrMsg NVARCHAR(200) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle INT;
  
	DECLARE @sBeginTranCount INT = 0;

	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
			  @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SET NOCOUNT ON;

	IF OBJECT_ID('tempdb..#DataSet_SetHotelCheckIn') IS NOT NULL DROP TABLE #DataSet_SetHotelCheckIn

	SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID ),*
	INTO #DataSet_SetHotelCheckIn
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
	);

	DECLARE @dayOfStay INT=1,@roomPrice NUMERIC(18,4)=0,@roomCoast NUMERIC(18,4)=0,@totalAmount NUMERIC(18,4)=0,@breakFastCoast NUMERIC(18,4)=0,@newStartDate DATE,@newEndDate DATE,@startDate DATE,@endDate DATE,
		@roomBookingRowId BIGINT=0,@wIsHotelChangeRecord CHAR(1)='N',@updateBy BIGINT=0,@totalCostRoomBooking NUMERIC(18,4)=0,@totalCost NUMERIC(18,4)=0;
	DECLARE @includeBreakfast CHAR(1)='',@updateCheckInPass CHAR(1),@action VARCHAR(5),@roomId BIGINT,@allotmentRid BIGINT,@roomBookingRid BIGINT,@IsUseSetUpAllotments CHAR(1)='N',@paymentMethod VARCHAR(30)='';

	SELECT @startDate=wStartDate, @endDate=wEndtDate, @newStartDate=wNewStartDate, @newEndDate=wNewEndDate, @roomBookingRowId=wRoomBookingRid, @roomId=wHotelRoomRid, @allotmentRid=wAllotmentRid,@includeBreakfast=wIncludeBreakfast,@totalAmount=wTotalAmount,
		@wIsHotelChangeRecord=wIsHotelChangeRecord,@wIsHotelChangeRecord=wIsHotelChangeRecord,@updateCheckInPass=UpdateCheckInPass,@action=wAction,@roomBookingRid=wRoomBookingRid,@IsUseSetUpAllotments=wUseUpAllotment,@updateBy=wUpdBy,@dayOfStay=wDayOfStay
		,@paymentMethod = wPaymentMethod
	FROM #DataSet_SetHotelCheckIn

	SELECT @totalCostRoomBooking = wTotalCost FROM dbo.eBookingRoom WHERE RowID = @roomBookingRid

	DECLARE @isExtension CHAR(1)='N';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

		IF @pNewBookingRoomRid<=0
			BEGIN
		-- terminate all records in hotel check in which are not in new dates
		UPDATE HTCHK
		   SET 
			   HTCHK.wStatus = 'T'
			  ,HTCHK.[wUpdDt] = dbo.fnUTC8Now()
			  ,HTCHK.[wUpdBy] = TMP.wUpdBy
		FROM dbo.[eHotelCheckIn] HTCHK
		INNER JOIN #DataSet_SetHotelCheckIn TMP ON TMP.wRoomBookingRid=HTCHK.wRoomBookingRid
		WHERE HTCHK.wRoomBookingRid=@roomBookingRid 
			AND (HTCHK.wBookingDate < @newStartDate OR HTCHK.wBookingDate > @newEndDate)
	END
		ELSE
			BEGIN
		-- terminate all records in hotel check in which are not in new dates
		UPDATE HTCHK
		   SET 
			   HTCHK.wStatus = 'T'
			  ,HTCHK.[wUpdDt] = dbo.fnUTC8Now()
			  ,HTCHK.[wUpdBy] = TMP.wUpdBy
		FROM dbo.[eHotelCheckIn] HTCHK
		INNER JOIN #DataSet_SetHotelCheckIn TMP ON TMP.wRoomBookingRid=HTCHK.wRoomBookingRid
		WHERE HTCHK.wRoomBookingRid = @roomBookingRid

		UPDATE #DataSet_SetHotelCheckIn SET RowId=@pNewBookingRoomRid, wRoomBookingRid=@pNewBookingRoomRid;
		SET @roomBookingRid=@pNewBookingRoomRid;
	END

		DECLARE @dayOfStayCounter INT=1;
		---Insert and update records
		WHILE @dayOfStayCounter <= @dayOfStay
																																																																																				BEGIN
		IF @roomId>0
		BEGIN
	
			SELECT @roomPrice=wRoomPrice,@roomCoast=wRoomCost, @breakFastCoast=wBreakfastPrice FROM dbo.eAllotmentHotelDaily
			WHERE wDate = @newStartDate AND wAllotmentGroupRid = @allotmentRid AND wRoomRid=@roomId AND wStatus='A'
		
			IF @includeBreakfast='Y' SET @roomPrice=@roomPrice+@breakFastCoast;

		END
		ELSE
		BEGIN
			SET @roomPrice = @totalAmount/@dayOfStay;
			IF @roomPrice<0 SET @roomPrice=0;
			SET @roomCoast=@totalCostRoomBooking/@dayOfStay;
			IF @roomCoast<0 SET @roomCoast=0;
		END

		IF NOT EXISTS(SELECT * FROM dbo.[eHotelCheckIn] WHERE wRoomBookingRid = @roomBookingRid AND wBookingDate = @newStartDate AND wStatus='A')
		BEGIN
			-- insert into [eHotelCheckIn]
			DECLARE @eHotelCheckInRowId BIGINT=0;
			EXEC spq.GetRowID @pMainCompNo,'eHotelCheckIn',@eHotelCheckInRowId OUTPUT;
			INSERT INTO [dbo].[eHotelCheckIn]
						   ([RowID]
						   ,[wRoomBookingRid]
						   ,[wHotelRid]
						   ,[wRoomRid]
						   ,[wAllotmentGroupRid]
						   ,[wRoomNo]
						   ,[wBookingDate]
						   ,[wCurrCode]
						   ,[wPrice]
						   ,[wCost]
						   ,[wIncludeBreakfast]
						   ,[wExtraRoom]
						   ,[wDismiss]
						   ,[wExtent]
						   ,[wAgencyRoom]
						   ,[wStatus]
						   ,[wCrtDt]
						   ,[wCrtBy]
						   ,[wUpdDt]
						   ,[wUpdBy])
					 SELECT 
							@eHotelCheckInRowId
						   ,@roomBookingRid
						   ,BR.wHotelRid
						   ,BR.wHotelRoomRid
						   ,HOTELCHANGE.wAllotmentRid
						   ,BR.wRoomNo
						   ,@newStartDate
						   ,BR.wCurrCode
						   ,@roomPrice
						   ,@roomCoast
						   ,HOTELCHANGE.wIncludeBreakfast
						   ,HOTELCHANGE.wUseExtraAllotment
						   ,'Y'
						   ,@isExtension
						   ,(CASE WHEN @roomId<=0 THEN 'Y' ELSE 'N' END)
						   ,'A'
						   ,dbo.fnUTC8Now()
						  ,HOTELCHANGE.wUpdBy
						  ,dbo.fnUTC8Now()
						  ,HOTELCHANGE.wUpdBy
					FROM #DataSet_SetHotelCheckIn HOTELCHANGE
					INNER JOIN dbo.eBookingRoom BR ON BR.RowID = HOTELCHANGE.wRoomBookingRid
		END
		ELSE
		BEGIN
			---update records
			UPDATE dbo.eHotelCheckIn
				SET
					 [wPrice]=@roomPrice
					,[wCost]=@roomCoast
					,[wIncludeBreakfast]=@includeBreakfast
					,[wExtent]=@isExtension
					,[wUpdBy]= @updateBy
					,[wUpdDt]= dbo.fnUTC8Now()
			WHERE wRoomBookingRid=@roomBookingRowId AND wBookingDate=@newStartDate AND wStatus='A'

		END
	
		SET @newStartDate=DATEADD(DAY,1,@newStartDate);
		SET @dayOfStayCounter = @dayOfStayCounter+1;
	END


		--EXEC sp_xml_removedocument @sDocHandle

		IF @action='EX'
		BEGIN
			-- Update all records in old date range if is Extension
			SET @isExtension='Y';
			UPDATE dbo.eHotelCheckIn
			SET
				 [wExtent]=@isExtension
				,[wUpdBy]= @updateBy
				,[wUpdDt]= dbo.fnUTC8Now()
			WHERE wRoomBookingRid = @pNewBookingRoomRid 
				AND (CAST(wBookingDate AS DATE) < @startDate OR CAST(wBookingDate AS DATE) > @endDate)
				AND wStatus='A'
		END

			IF @sBeginTranCount = 0
						AND @@trancount > 0
						BEGIN
							COMMIT;
						END;

			-- Return RowID affected
				IF @pReturnResultSet = 'Y'
					SELECT  RowID
					FROM    #DataSet_SetHotelCheckIn;

			RETURN;
			END TRY
			BEGIN CATCH
				DECLARE @sErrorNum INT ,
					@sCatchErrorMessage NVARCHAR(4000) ,
					@xstate INT ,
					@sProcedureName VARCHAR(100) ,
					@sRtnCodeLog INT ,
					@sErrMessageLog NVARCHAR(4000);
	        
				SELECT  @sErrorNum = ERROR_NUMBER() ,
						@sCatchErrorMessage = ERROR_MESSAGE() ,
						@xstate = XACT_STATE() ,
						@sProcedureName = OBJECT_NAME(@@PROCID);
			
				IF ISNULL(@pErrCode, 0) = 0
					BEGIN
						SET @pErrCode = 999;
					END;
				SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
									  @sCatchErrorMessage);
			
				IF @sBeginTranCount = 0
					AND ( @xstate = 1
						  OR @xstate = -1
						)
					BEGIN
					-- transaction created within this sp
						ROLLBACK;
					END;
	        
				-- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
					@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END CATCH;
	
			EXEC sp_xml_removedocument @sDocHandle;		
		
			IF OBJECT_ID('tempdb..#DataSet_SetHotelCheckIn') IS NOT NULL DROP TABLE #DataSet_SetHotelCheckIn;

END
GO
