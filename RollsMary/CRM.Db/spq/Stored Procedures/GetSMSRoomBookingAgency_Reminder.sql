CREATE PROCEDURE [spq].[GetSMSRoomBookingAgency_Reminder]
	/*
		exec spq.GetSMSRoomBookingAgency_Reminder '1000044076', '<DataSet><Record wRoomBookingRid="19000000010175" wBookingDate="2017-07-03"/></DataSet>' , '','zh-TW'
	*/
	
    @pAgentCodeIn		VARCHAR(14),	
	@pBookingRoomRidXML	XML,
	@pGuid				VARCHAR(50) ,		
    @pLangCd			VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  
		
		SET @pLangCd = LOWER(@pLangCd);  
		
		DECLARE @sDocHandle			INT

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pBookingRoomRidXML;    
       
	    SELECT
		       *
        INTO    #sData_BookingRoomRid FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (wRoomBookingRid BIGINT, wBookingDate Date);     

	    ;WITH cteReminderList as
            (SELECT 
				b.wApprovalAgentCodeIn, 					
				hc.wHotelRid,
				hc.wBookingDate,
				count(*) as wNoOfRoom
			FROM 
				CRM.dbo.eBookingRoom br 
				INNER JOIN CRM.dbo.eHotelCheckIn hc ON hc.wRoomBookingRid=br.RowID
				INNER JOIN #sData_BookingRoomRid rmbkg ON rmbkg.wRoomBookingRid = hc.wRoomBookingRid and rmbkg.wBookingDate = hc.wBookingDate
				INNER JOIN eBookingHotel bh ON bh.RowID=br.wHotelRoomRid
				INNER JOIN eBooking b ON b.RowID =bh.wBookingRid
				LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
				LEFT JOIN mHotel h ON h.RowID = hc.wHotelRid
			WHERE b.wApprovalAgentCodeIn<>''
					and br.wBookingStatus='C'
					and br.wStatus='A'
					and hc.wStatus='A'
					and hc.wExtent='N'
					and hc.wAgencyRoom='Y'
			GROUP BY 
				b.wApprovalAgentCodeIn, hc.wHotelRid, hc.wBookingDate
		)Select 
			lst.wBookingDate,
			lst.wHotelRid, 
			h.wName AS wHotelName,
			lst.wNoOfRoom,
			a_a.wAgentCodeIn,
			a_a.wCName AS wApprovalCName ,
            a_a.wEName AS wApprovalEName ,
            a_a.wAgentCode_Display AS wApprovalAgentCode_Display 
		 FROM 
			cteReminderList lst
		 LEFT JOIN 
			RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = lst.wApprovalAgentCodeIn
		 LEFT JOIN 
			mHotel h ON h.RowID = lst.wHotelRid

		EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sData_BookingRoomRid') IS NOT NULL
            DROP TABLE #sData_BookingRoomRid;
  END;