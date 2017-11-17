CREATE PROCEDURE [util].[InsertEBookingForHotelChnage]
AS
BEGIN
	DECLARE @sRowId AS bigint, @sRoomBookingRid AS bigint;
	DECLARE @sThisTableName VARCHAR(50) = 'eBooking' ,-- For RowID    
			@sAction varchar(10)= '' ,    
			@sRecCount INT = 0 ,
			@tRowId AS bigint = 0,
			@sRuningIndex INT = 1;
	DECLARE curT CURSOR
	FOR SELECT a.wRoomBookingRid, a.RowID, a.wAction FROM dbo.eHotelChange AS a 
			LEFT JOIN dbo.eBooking AS b ON a.wBookingRid = b.RowID
			WHERE a.wAction IN ('C','RF') AND b.RowID IS NULL
		UNION
		SELECT a.wRoomBookingRid, a.RowID, a.wAction FROM dbo.eBooking AS b INNER JOIN dbo.eHotelChange AS a ON b.RowID = a.wBookingRid
		WHERE b.wBookingType = 'ROOM';
	OPEN curT
		FETCH NEXT FROM curT INTO @sRoomBookingRid, @sRowId, @sAction
		WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE @sCnt AS int = 0;
			SELECT @sCnt = COUNT(1) 
				FROM dbo.eBookingRoom AS r INNER JOIN dbo.eBooking AS b ON  b.RowID = r.wBookingRid WHERE r.RowID = @sRoomBookingRid;
			IF @sCnt = 0
				SELECT @sCnt = COUNT(1) 
					FROM dbo.eBookingRoom AS r INNER JOIN dbo.eBookingHotel AS h ON r.wHotelBookingRid = h.RowID 
						 INNER JOIN dbo.eBooking AS b ON b.RowID = h.wBookingRid WHERE r.RowID = @sRoomBookingRid;

			IF @sCnt > 0
			BEGIN

				EXEC spq.GetRowID 99, @sThisTableName, @tRowId OUTPUT;			
				INSERT INTO [dbo].[eBooking]
				(
					[RowID]
					,[wBookingType]
					,[wRefNo]
					,[GUID]
					,[wReqCounterRid]
					,[wDebitCounterRid]
					,[wReqAgentCodeIn]
					,[wDebitAgentCodeIn]
					,[wReqCustomerRid]
					,[wDebitCustomerRid]
					,[wReqDepartment]
					,[wReqUserRid]
					,[wAsstBooker]
					,[wAssBookerTel]
					,[wApprovalAgentCodeIn]
					,[wDebitDt]
					,[wExpDt]
					,[wCancelDebitDt]
					,[wCancelReasonCd]
					,[wCancelBy]
					,[wCancelDt]
					,[wCrtDt]
					,[wCrtBy]
					,[wUpdDt]
					,[wUpdBy]
					,[wTravePkgRid]
					,[wEventCodeRid]
					,[wAsstBookerEmail]
					,[wDeptFollwedCd]
					,[wStaffFollwedRid]
					,[wStaffTelephone]
					,[wOwnerAuthTelephone]
					,[wOtherReason]
					,[wDepositAmt]
				)
				SELECT @tRowId, 'CHANGEHOTEL', CONCAT(b.wRefNo, '-', @sAction), b.[GUID], b.wReqCounterRid, b.wDebitCounterRid, b.wReqAgentCodeIn, b.wDebitAgentCodeIn, b.wReqCustomerRid
					 ,b.wDebitCustomerRid, b.wReqDepartment, b.wReqUserRid, b.wAsstBooker, b.wAssBookerTel, b.wApprovalAgentCodeIn, b.wDebitDt, b.wExpDt, b.wCancelDebitDt, b.wCancelReasonCd
					 ,b.wCancelBy, b.wCancelDt, dbo.fnUTC8Now(), b.wCrtBy, dbo.fnUTC8Now(), b.wUpdBy, b.wTravePkgRid, b.wEventCodeRid, b.wAsstBookerEmail, b.wDeptFollwedCd, b.wStaffFollwedRid
					 ,b.wStaffTelephone, b.wOwnerAuthTelephone, b.wOtherReason, b.wDepositAmt
					FROM dbo.eBookingRoom AS r INNER JOIN dbo.eBooking AS b ON  b.RowID = r.wBookingRid WHERE r.RowID = @sRoomBookingRid;			
				
				UPDATE dbo.eHotelChange SET wBookingRid = @tRowId WHERE RowID = @sRowId;
			END
			FETCH NEXT FROM curT INTO @sRoomBookingRid, @sRowId, @sAction
		END
	CLOSE curT;
	DEALLOCATE curT;

	--UPDATE b SET b.wBookingType = 'CHANGEHOTEL', b.wRefNo = CONCAT(b.wRefNo, '-', c.wAction) FROM dbo.eBooking AS b INNER JOIN dbo.eHotelChange AS c ON b.RowID = c.wBookingRid
	--	WHERE b.wBookingType = 'ROOM';

	UPDATE b SET b.wRefNo = CONCAT((SELECT eb.wRefNo FROM dbo.eBookingRoom AS br INNER JOIN dbo.eBooking AS eb ON eb.RowID = br.wBookingRid WHERE br.RowID = c.wRoomBookingRid), '-', c.wAction)
		FROM dbo.eBooking AS b INNER JOIN dbo.eHotelChange AS c ON b.RowID = c.wBookingRid
		WHERE b.wBookingType = 'CHANGEHOTEL' AND b.wRefNo = '';

	--- 新增的记录.. changeHotel 的 wRefNo 为空值，需要改回  -- 2017-09-08

	UPDATE b SET b.wCancelDebitDt = CAST(FORMAT(ISNULL(b.wCancelDebitDt, r.wCancelDebitDt), 'yyyy-MM-dd') + ' 12:00:00' AS DATETIME2),
			 b.wCancelDt = ISNULL(b.wCancelDt, r.wCancelDt), b.wCancelReasonCd = CASE WHEN ISNULL(b.wCancelReasonCd,'') = '' THEN r.wCancelReasonCd ELSE b.wCancelReasonCd END
		FROM dbo.eBooking AS b INNER JOIN dbo.eBookingRoom AS r ON b.RowID = r.wBookingRid
		WHERE r.wCancelDebitDt IS NOT NULL OR b.wCancelDt IS NOT NULL OR b.wCancelReasonCd IS NOT NULL;
END
