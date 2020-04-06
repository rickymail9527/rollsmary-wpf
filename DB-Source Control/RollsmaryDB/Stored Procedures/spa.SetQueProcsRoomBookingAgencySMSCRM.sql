SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsRoomBookingAgencySMSCRM]
	/*
		exec spa.SetQueProcsRoomBookingAgencySMSCRM 2
	*/
    @pReminderDay INT ,			-- Before 2 Days to remind	 
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
        DECLARE @vXML XML ,
            @sDefaultMainCompNo INT ,
            @vUserId BIGINT ,
            @sCurrDate DATE ,
            @sCheckInDate DATE;	
    
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
	
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';

		
        SET @sCurrDate = GETDATE();
		
	-- Test
	--SET @sCurrDate= '2017-08-31' 

        SET @sCheckInDate = DATEADD(DAY, @pReminderDay, @sCurrDate);
        
        WITH    cteHotelCheckIn
                  AS ( SELECT   hc.wRoomBookingRid
                       FROM     CRM.dbo.eHotelCheckIn hc
                                INNER JOIN CRM.dbo.eBookingRoom br ON hc.wRoomBookingRid = br.RowID
                       WHERE    br.wStartDate = @sCheckInDate
                                AND hc.wStatus = 'A'
                                AND hc.wExtent = 'N'
                                AND hc.wAgencyRoom = 'Y'
                                AND br.wBookingStatus = 'C'
                                AND br.wStatus = 'A'
                       GROUP BY hc.wRoomBookingRid
                     ),
                cteTranList
                  AS ( SELECT   b.wApprovalAgentCodeIn AS wAgentCodeIn ,
                                hc.wRoomBookingRid ,
                                br.wStartDate
                       FROM     CRM.dbo.eBookingRoom br
                                INNER JOIN cteHotelCheckIn hc ON hc.wRoomBookingRid = br.RowID
                                INNER JOIN CRM.dbo.eBookingHotel bh ON bh.RowID = br.wHotelBookingRid
                                INNER JOIN CRM.dbo.eBooking b ON b.RowID = bh.wBookingRid
                                LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                       WHERE    b.wApprovalAgentCodeIn <> ''
                                AND br.wBookingStatus = 'C'
                                AND br.wStatus = 'A'
                                AND br.wStartDate = @sCheckInDate
                                AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = b.wApprovalAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                     ),
                cteSMSList
                  AS ( SELECT   lst.wAgentCodeIn ,
                                CONVERT(NVARCHAR(MAX), STUFF(( SELECT   wRoomBookingRid ,
                                                                        wStartDate AS wCheckInDate
                                                               FROM     cteTranList
                                                               WHERE    ( wAgentCodeIn = lst.wAgentCodeIn )
                                                             FOR
                                                               XML RAW('Record') ,
                                                                   ROOT('DataSet')
                                                             ), 1, 0, '')) AS wBookingRoomRidXML ,
                                MAX(( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                           WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                           WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                           WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
                                           WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                           WHEN wWrittenLang = 'TH' THEN 'th-TH'
                                           ELSE 'zh-TW'
                                      END )) AS wLangCd
                       FROM     cteTranList lst
                                LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = lst.wAgentCodeIn
                       GROUP BY lst.wAgentCodeIn
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'ROOMBOOKINGAGENCYSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSRoomBookingAgency_Reminder' AS wSpName ,
                                        ( '@pAgentCodeIn=' + CHAR(39) + wAgentCodeIn + CHAR(39) + ', ' + '@pBookingRoomRidXML=' + 'N''' + CONVERT(NVARCHAR(MAX), wBookingRoomRidXML) + '''' + ', ' + '@pGuid='''', ' + '@pLangCd=' + CHAR(39) + wLangCd + CHAR(39) ) AS wSpParam ,
                                        @vUserId AS wUpdBy
                              FROM      cteSMSList
                            FOR
                              XML RAW('Record') ,
                                  ROOT('DataSet')
                            ); 
	--select @vXML
        EXEC [spa].[SetQueProcs] '', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pErrCode <> 0
            RAISERROR (@pErrMsg, 16, 1);
    END;

GO
