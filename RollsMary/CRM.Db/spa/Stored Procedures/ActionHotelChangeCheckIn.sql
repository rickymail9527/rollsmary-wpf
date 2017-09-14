CREATE PROCEDURE [spa].[ActionHotelChangeCheckIn] 
	@pXMLBooking XML = NULL,
	@pXML XML,
	@pActionType CHAR(1), 
	@pMainCompNo INT,	
	@pNonceToken VARCHAR(64),
	@pIsUpdateChangeCheckIn BIT=NULL,
	@pBookingRoomRowId BIGINT = -1 OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT	
AS
BEGIN
SET NOCOUNT ON;

	--Select Count(*) from dbo.[eHotelChange]	
	DECLARE @sThisTableName VARCHAR(50) = 'eHotelChange', @sDocHandle INT,@recordCount INT=0;

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,@pXML;

	IF OBJECT_ID('tempdb..#DataSet_HotelChange') IS NOT NULL DROP TABLE #DataSet_HotelChange

	SELECT wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),*
	INTO #DataSet_HotelChange
	FROM OPENXML (@sDocHandle, 'DataSet/GetHotelChangeDateCheckInByBookingRoomIdResult', 1)
	WITH(
		 RowID BIGINT
		,wHotelBookingRid BIGINT
		,wRoomBookingRid BIGINT
		,wHotelRid BIGINT
		,wHotelRoomRid BIGINT
		,wAllotmentRid BIGINT
		,wAllotmentName VARCHAR(30)
		,wOrderNo NVARCHAR(60)
		,wBedType VARCHAR(30)
		,wStartDate DATE
		,wEndtDate DATE
		,wDayOfStay INT
		,wPaymentMethod VARCHAR(30)
		,wCashReceiptNo NVARCHAR(40)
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
	);

	DECLARE @sBeginTranCount INT = 0	
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0 ,@pErrMsg = '';

BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN;
	END;
	
	DECLARE @pBookingRid BigINT = 0;
	IF @pXMLBooking IS NOT NULL
		EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

	DECLARE @pRoomBookingRId BIGINT = 0,@pHotelChangeRId BIGINT = 0 ,@updatedBy BIGINT=0, @oldRoomBookingRid BIGINT=0;
	SET @pActionType = 'I'

	--Total Amount	
	DECLARE @totalAmount DECIMAL=0,@newStartDate DATE,@newEndDate DATE,@startDate DATE,@endDate DATE,@wIsHotelChangeRecord CHAR(1),@action VARCHAR(5)='',@UpdatedDt DATETIME2(7);

	SELECT @startDate=wStartDate, @endDate=wEndtDate, @newStartDate=wNewStartDate, @newEndDate=wNewEndDate,@updatedBy=wUpdBy,@wIsHotelChangeRecord = wIsHotelChangeRecord,
		  @oldRoomBookingRid=wRoomBookingRid,@action=wAction, @UpdatedDt = wUpdDt
	FROM #DataSet_HotelChange
	
	DECLARE @pUpdatedDate DATETIME2(7), @updatedUsr VARCHAR(50)
	
	SELECT @pUpdatedDate = br.wUpdDt,  @updatedUsr = u.wName FROM eBookingRoom br
			INNER JOIN RollsMary.dbo.mUsr u ON u.RowID = br.wUpdBy
	WHERE br.RowID = @oldRoomBookingRid

	--DECLARE @pD1 DATETIME= CONVERT(DATETIME, CONVERT(VARCHAR(20), @UpdatedDt, 120)) 
	--DECLARE @pD2 DATETIME= CONVERT(DATETIME, CONVERT(VARCHAR(20), @pUpdatedDate, 120)) 

	--IF  @pD1 < @pD2
	IF  @UpdatedDt < @pUpdatedDate
	BEGIN		 
		 SET @pErrMsg = CONCAT('This record is already updated by ',@updatedUsr) 
		 ROLLBACK;
		 RETURN;
	END
	
	EXEC [spa].[SetHotelChange] @pXML, @pMainCompNo, 0, @pNonceToken, 'Y', @pBookingRid, @pErrCode OUT, @pErrMsg OUT;
	EXEC [spa].[SetBookingRoomByHotelChange] @pXML, @pMainCompNo, @pErrCode OUT, @pErrMsg OUT;

	IF @pIsUpdateChangeCheckIn=1
		BEGIN
			---update only change check in date record
			------UPDATE HTCNG
			------SET 
			------	 HTCNG.wUseMemeberCard = TMP.UseBlackCard
			------	,HTCNG.wRemark = TMP.wRemark
			------	,HTCNG.wUpdDt = dbo.fnUTC8Now()
			------	,HTCNG.wUpdBy = TMP.wUpdBy
			------	,HTCNG.wRequestStaffRid =TMP.wRequestStaffRid
			------	,HTCNG.wRequestDeptCd =TMP.wReqDepartment
			------	,HTCNG.wOrderNo=TMP.wOrderNo
			------	,HTCNG.wCashReceiptNo = TMP.wCashReceiptNo
			------	,HTCNG.wReqCounterRid=TMP.wReqCounterRid
			------FROM dbo.[eHotelChange] HTCNG
			------INNER JOIN #DataSet_HotelChange TMP ON HTCNG.RowID = TMP.RowId
			------	AND TMP.wIsHotelChangeRecord='Y';

			SELECT TOP 1 RowId FROM #DataSet_HotelChange WHERE wIsHotelChangeRecord='Y';
			SET @pBookingRoomRowId = @oldRoomBookingRid;
		END
	ELSE
		BEGIN		
			--EXEC [spa].[SetHotelChangeCheckIn] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRoomRowId OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			--EXEC [spa].[SetHotelChange] @pXML, @pMainCompNo, 0, @pNonceToken, 'Y', @pBookingRid, @pErrCode OUT, @pErrMsg OUT;
			--EXEC [spa].[SetBookingRoomByHotelChange] @pXML, @pMainCompNo, @pErrCode OUT, @pErrMsg OUT;

			IF @wIsHotelChangeRecord='Y' SET @pActionType='U' ELSE SET @pActionType='I'
			--set activity log
			IF @pBookingRoomRowId>0
			BEGIN
				SET @pActionType='I';
				IF @action<> 'CL' EXEC [spa].[SetHotelCheckIn] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'Y', 'N', @pBookingRoomRowId, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT TOP 1 @pHotelChangeRId=RowID FROM dbo.eHotelChange WHERE wRoomBookingRid=@pBookingRoomRowId ORDER BY wUpdDt DESC

				--Add addional expenses
				EXEC [spa].[SetAdditionaExpensesFromChangeCheckInDate] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @oldRoomBookingRid,@pBookingRoomRowId,@updatedBy, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				--Add Client details
				EXEC [spa].[SetClientDetailsFromChangeCheckInDate] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @oldRoomBookingRid, @pBookingRoomRowId, @updatedBy, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				--- Add related document
				EXEC [CRM_Doc].[spa].[SetRelatedDocumentFromChangeCheckIn] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @oldRoomBookingRid,@pBookingRoomRowId,@updatedBy, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			END
			ELSE
			BEGIN
				IF @action<> 'CL' EXEC [spa].[SetHotelCheckIn] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'Y', 'N', @oldRoomBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT TOP 1 @pHotelChangeRId=RowID FROM dbo.eHotelChange WHERE wRoomBookingRid=@pRoomBookingRId ORDER BY wUpdDt DESC;
				SET @pBookingRoomRowId=@oldRoomBookingRid;
			END
		END

	--EXEC [spa].[SetActivityLog] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pHotelChangeRId, @pErrCode OUTPUT, @pErrMsg OUTPUT; 	

	--小單改變不影響大單改變，故注釋掉
	--IF (@newStartDate < @startDate OR @newEndDate > @endDate) AND @action<>'CL'
	--BEGIN
	--	UPDATE HBK
	--	SET HBK.wStartDate=(CASE WHEN @newStartDate < @startDate THEN @newStartDate ELSE HBK.wStartDate END)
	--				,HBK.wEndDate=(CASE WHEN @newEndDate > @endDate THEN @newEndDate ELSE HBK.wEndDate END),
	--				HBK.wUpdDt= dbo.fnUTC8Now()
	--				,HBK.wUpdBy=CHANGE.wUpdBy
	--	FROM dbo.eBookingHotel HBK
	--	INNER JOIN #DataSet_HotelChange CHANGE ON CHANGE.wHotelBookingRid = HBK.RowID
	--END

		-- Need to call below procedue to update amount in rolls mary

		/*EXEC PROCEDURE [apiSet].[CRM_SetExpTran]
         @pRowID			BIGINT,				-- ACS RowID
         @pCRMRefSysId		VARCHAR(40),		-- CRM Record ID
         @pCompNo			INT,
         @pAgentCodeIn		VARCHAR(14),
         @pCustName			NVARCHAR(30),
         @pExpenseDateTime	DATETIME2(7),
         @pInvoiceDatetime	DATETIME2(7),
         @pExpType			VARCHAR(2),
         @pRoomNo			VARCHAR(200),
         @pUnit				INT,
		 @pPrice			NUMERIC(18,4),
         @pExpDesc			NVARCHAR(200),
		 @pAmount			NUMERIC(18,4),
         @pAmountActual_CRM	NUMERIC(18,4),		-- CRM Actual expense Amount
         @pVoucherNo		NVARCHAR(400),
         @pCardNo			VARCHAR(100),
         @pExtUpdBy			NVARCHAR(50),
         @pRemark			NVARCHAR(500),
		 @pAuthorizerName	NVARCHAR(200)='',
		 @pAcsId_In			bigint OUTPUT,		-- return ACS Rowid
	     @pErrCode_In		INT = 0 OUTPUT,
	     @pErrMsg_In		NVARCHAR(200) OUTPUT
		 */	
		SET @recordCount=1;
	--END
	IF @sBeginTranCount = 0 AND @@trancount > 0
	BEGIN
		COMMIT;		
	END;
	
	SELECT @recordCount AS wRecordCount

	RETURN ;
END TRY
BEGIN CATCH
	DECLARE @sErrorNum INT,	@sCatchErrorMessage NVARCHAR(4000),@xstate INT,@sProcedureName VARCHAR(100),@sRtnCodeLog INT ,@sErrMessageLog NVARCHAR(4000);
	        
    SELECT  @sErrorNum = ERROR_NUMBER(),@sCatchErrorMessage = ERROR_MESSAGE(),@xstate = XACT_STATE(),@sProcedureName = OBJECT_NAME(@@PROCID);
			
    IF ISNULL(@pErrCode, 0) = 0
    BEGIN
		SET @pErrCode = 999;
    END;
    SET @pErrMsg = CONCAT(@pErrMsg,CHAR(10),'(', @sErrorNum,') ',@sCatchErrorMessage);
	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
	BEGIN
		ROLLBACK;
   END;
	-- Write Log
    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
END CATCH;

END