SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsPrivatePlaneBookingSMSCRM]
	/*	
		EXEC spa.SetQueProcsPrivatePlaneBookingSMSCRM '12:00', 48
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

    
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';	
			
        SET @sBackTimeInMin = CAST(LEFT(@pExecTime, 2) AS INT) * 60 + CAST(RIGHT(@pExecTime, 2) AS INT);
		
        SET @sNow = SYSDATETIME();
		
	-- Test
	--SET @sNow = '2017-11-21 13:00:00' 
		
        SET @sStartDateTime = DATEADD(MINUTE, @pReminderHr * 60 - @sBackTimeInMin, @sNow);
        SET @sEndDateTime = DATEADD(HOUR, 24, @sStartDateTime);


        WITH    cteFirstTrip
                  AS ( SELECT   bpp.wBookingRid ,
                                bk.wApprovalAgentCodeIn AS wAgentCodeIn ,
                                ( CASE WHEN sc.wCode IN ( 'CR', 'FY-MFM' ) THEN 'SUNTRAVEL'
                                       ELSE 'SUNGROUP'
                                  END ) AS wHeaderType
                       FROM     CRM.dbo.eBookingPrivatePlane bpp
                                INNER JOIN CRM.dbo.eBooking bk ON bk.RowID = bpp.wBookingRid
                                INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl pprd ON pprd.wBookingPrivatePlaneRid = bpp.RowID
                                LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = bk.wDebitCounterRid
                                                                        AND sc.wStatus = 'A'
                       WHERE    bpp.wBookingStatus = 'C'
                                AND bpp.wStatus = 'A'
                                AND pprd.wLine = 1
                                AND @sStartDateTime <= pprd.wTakeOffDt
                                AND pprd.wTakeOffDt <= @sEndDateTime
                                AND bk.wApprovalAgentCodeIn <> ''
                                AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = bk.wApprovalAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                       GROUP BY bpp.wBookingRid ,
                                bk.wApprovalAgentCodeIn ,
                                ( CASE WHEN sc.wCode IN ( 'CR', 'FY-MFM' ) THEN 'SUNTRAVEL'
                                       ELSE 'SUNGROUP'
                                  END )
                     ),
                cteSMSList
                  AS ( SELECT   bpp.wAgentCodeIn ,
                                CONVERT(NVARCHAR(MAX), STUFF(( SELECT   wBookingRid
                                                               FROM     cteFirstTrip
                                                               WHERE    ( wAgentCodeIn = bpp.wAgentCodeIn )
                                                             FOR
                                                               XML RAW('Record') ,
                                                                   ROOT('DataSet')
                                                             ), 1, 0, '')) AS wBookingRidXML ,
                                MAX(( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                           WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                           WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                           WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
                                           WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                           WHEN wWrittenLang = 'TH' THEN 'th-TH'
                                           ELSE 'zh-TW'
                                      END )) AS wLangCd
                       FROM     cteFirstTrip bpp
                                LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = bpp.wAgentCodeIn
                       GROUP BY bpp.wAgentCodeIn
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'PRIVATEPLANEBOOKINGSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSPrivatePlaneBooking_Reminder' AS wSpName ,
                                        ( '@pAgentCodeIn=' + CHAR(39) + wAgentCodeIn + CHAR(39) + ', ' + '@pBookingRidXML=' + 'N''' + CONVERT(NVARCHAR(MAX), wBookingRidXML) + '''' + ', ' + '@pGuid='''', ' + '@pLangCd=' + CHAR(39) + wLangCd + CHAR(39) ) AS wSpParam ,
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
