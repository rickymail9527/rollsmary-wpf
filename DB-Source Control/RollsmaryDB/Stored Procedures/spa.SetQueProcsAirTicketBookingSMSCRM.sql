SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsAirTicketBookingSMSCRM]
	/*	
		EXEC spa.SetQueProcsAirTicketBookingSMSCRM '12:00', 48
	*/
    @pExecTime VARCHAR(5) ,		-- Everyday execute Jobs Time: 12:00 noon	
    @pReminderHr INT ,			-- Before 2 Days to remind	 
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
            @sNow DATETIME2(7) ,
            @sStartDateTime DATETIME2(7) ,
            @sEndDateTime DATETIME2(7) ,
            @sBackTimeInMin INT;

        SET @sBackTimeInMin = CAST(LEFT(@pExecTime, 2) AS INT) * 60 + CAST(RIGHT(@pExecTime, 2) AS INT);
		
        SET @sNow = SYSDATETIME();
		
		
	-- Test
        --SET @sNow = '2017-11-28 12:0:01'; 
		--SET @sNow = '2017-11-15 12:0:01'; 
		
        SET @sStartDateTime = DATEADD(MINUTE, @pReminderHr * 60 - @sBackTimeInMin, @sNow);
        SET @sEndDateTime = DATEADD(HOUR, 24, @sStartDateTime);

        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');

        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';				
	
        --SELECT  @sStartDateTime ,
        --        @sEndDateTime;

        WITH    cteFirstTrip
                  AS ( SELECT   pax.RowID ,
                                b.wApprovalAgentCodeIn AS wAgentCodeIn
                       FROM     CRM.dbo.ePassengerDetails pax
                                INNER JOIN CRM.dbo.eBooking b ON b.RowID = pax.wBookingRid
                                INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON pax.RowID = atrd.wTypeRid
                                                                              AND atrd.wType = 'PASSENGER'
                                                                              AND atrd.wLine = 1
                                                                              AND atrd.wIsWaiting = 'N'
                       WHERE    pax.wPassengerBookingStatus = 'C'
                                AND pax.wStatus = 'A'
                                AND @sStartDateTime <= atrd.wTakeOffDt
                                AND atrd.wTakeOffDt <= @sEndDateTime
                                AND b.wApprovalAgentCodeIn <> ''
                                AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = b.wApprovalAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_AIRTICKETBOOKING_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                       GROUP BY pax.RowID ,
                                b.wApprovalAgentCodeIn
                     ),
                cteDtl
                  AS ( SELECT   pax.RowID AS wPassengerRid ,
                                ( CASE WHEN sc.wCode IN ( 'CR', 'FY-MFM' ) THEN 'SUNTRAVEL'
                                       ELSE 'SUNTGROUP'
                                  END ) AS wDebitGrp ,
                                airt.wFlightType ,
                                trip.wAgentCodeIn ,
                                atrd.wLine ,
                                atrd.wDepartureAirportRid ,
                                atrd.wArrivalAirportRid ,
                                atrd.wTakeOffDt ,
                                atrd.wIsReturn ,
                                airt.wExpiryDt AS wAirTicketExpiryDt ,
                                atrd.wExpiryDt AS wPassgentExpiryDt ,
                                ( CASE WHEN atrd.wLine = 1 THEN p.wCName
                                       ELSE ''
                                  END ) AS wPassengerName ,
                                atrd.wIsWaiting
                       FROM     CRM.dbo.ePassengerDetails pax
                                INNER JOIN cteFirstTrip trip ON trip.RowID = pax.RowID
                                INNER JOIN CRM.dbo.eBookingAirTicket airt ON airt.wBookingRid = pax.wBookingRid
                                INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON pax.RowID = atrd.wTypeRid
                                                                              AND atrd.wType = 'PASSENGER'
                                                                              AND atrd.wStatus = 'A'
                                INNER JOIN CRM.dbo.eBooking b ON b.RowID = pax.wBookingRid
                                LEFT JOIN CRM.dbo.mPerson p ON p.RowID = pax.wPersonRid
                                LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                     ),
                cteGrpList
                  AS ( SELECT   d.wPassengerRid ,
                                d.wAgentCodeIn ,
                                d.wDebitGrp ,
                                MAX(d.wFlightType) AS wFlightType ,
                                CONVERT(VARCHAR(8), MAX(d.wAirTicketExpiryDt), 112) AS wAirTicketExpiryDtStr ,
                                STUFF(( SELECT  ',' + CAST(ctePD.wLine AS VARCHAR(5)) + '_' + CAST(ctePD.wDepartureAirportRid AS VARCHAR(20)) + '_' + CONVERT(VARCHAR(30), ctePD.wTakeOffDt, 120) + '_' + CAST(ctePD.wIsReturn AS VARCHAR(1)) + '_' + CAST(ctePD.wIsWaiting AS VARCHAR(1))
                                        FROM    cteDtl ctePD
                                        WHERE   ctePD.wPassengerRid = d.wPassengerRid
                                                AND ctePD.wAgentCodeIn = d.wAgentCodeIn
                                        ORDER BY ctePD.wLine
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGrpKey ,
                                STUFF(( SELECT  N'、' + ctePD.wPassengerName
                                        FROM    cteDtl ctePD
                                        WHERE   ctePD.wPassengerRid = d.wPassengerRid
                                                AND ctePD.wAgentCodeIn = d.wAgentCodeIn
                                                AND ctePD.wPassengerName != ''
                                        ORDER BY ctePD.wLine
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wPassengerName ,
                                STUFF(( SELECT  '|' + ( CASE WHEN ctePD.wIsWaiting = 'Y' THEN CAST(ctePD.wLine AS VARCHAR(5)) + '_' + CAST(ctePD.wIsWaiting AS VARCHAR(1))
                                                             ELSE ''
                                                        END )
                                        FROM    cteDtl ctePD
                                        WHERE   ctePD.wPassengerRid = d.wPassengerRid
                                                AND ctePD.wAgentCodeIn = d.wAgentCodeIn
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIsWait
                       FROM     cteDtl d
                       GROUP BY d.wPassengerRid ,
                                d.wAgentCodeIn ,
                                d.wDebitGrp
                     ),
                cteFinalGrpLst
                  AS ( SELECT   grp.wAgentCodeIn ,
                                grp.wDebitGrp ,
                                grp.wFlightType ,
                                grp.wAirTicketExpiryDtStr ,
                                grp.wGrpKey ,
                                MAX(grp.wPassengerRid) AS wPassengerRid ,
                                STUFF(( SELECT  N'、' + l.wPassengerName
                                        FROM    cteGrpList l
                                        WHERE   l.wAgentCodeIn = grp.wAgentCodeIn
                                                AND l.wFlightType = grp.wFlightType
                                                AND l.wAirTicketExpiryDtStr = grp.wAirTicketExpiryDtStr
                                                AND l.wGrpKey = grp.wGrpKey
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wPassengerName ,
                                STUFF(( SELECT  N'|' + l.wIsWait
                                        FROM    cteGrpList l
                                        WHERE   l.wAgentCodeIn = grp.wAgentCodeIn
                                                AND l.wFlightType = grp.wFlightType
                                                AND l.wAirTicketExpiryDtStr = grp.wAirTicketExpiryDtStr
                                                AND l.wGrpKey = grp.wGrpKey
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIsWait
                       FROM     cteGrpList grp
                       GROUP BY grp.wAgentCodeIn ,
                                grp.wDebitGrp ,
                                grp.wFlightType ,
                                grp.wAirTicketExpiryDtStr ,
                                grp.wGrpKey
                     ),
                cteSMSList
                  AS ( SELECT   bat.wAgentCodeIn ,
                                bat.wPassengerRid ,
                                CONVERT(NVARCHAR(MAX), STUFF(( SELECT   wPassengerRid ,
                                                                        wPassengerName ,
                                                                        wIsWait
                                                               FROM     cteFinalGrpLst
                                                               WHERE    ( wAgentCodeIn = bat.wAgentCodeIn
                                                                          AND wPassengerRid = bat.wPassengerRid
                                                                        )
                                                             FOR
                                                               XML RAW('Record') ,
                                                                   ROOT('DataSet')
                                                             ), 1, 0, '')) AS wPassengerRidXML ,
                                MAX(( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                           WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                           WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                           WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
                                           WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                           WHEN wWrittenLang = 'TH' THEN 'th-TH'
                                           ELSE 'zh-TW'
                                      END )) AS wLangCd
                       FROM     cteFinalGrpLst bat
                                LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = bat.wAgentCodeIn
                       GROUP BY bat.wAgentCodeIn ,
                                bat.wPassengerRid
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'AIRTICKETBOOKINGSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSAirTicketBooking_Reminder' AS wSpName ,
                                        ( '@pAgentCodeIn=' + CHAR(39) + wAgentCodeIn + CHAR(39) + ', ' + '@pPassengerRidXML=' + 'N''' + CONVERT(NVARCHAR(MAX), wPassengerRidXML) + '''' + ', ' + '@pGuid='''', ' + '@pLangCd=' + CHAR(39) + wLangCd + CHAR(39) ) AS wSpParam ,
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
