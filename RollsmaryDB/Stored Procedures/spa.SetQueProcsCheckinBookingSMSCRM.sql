SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsCheckinBookingSMSCRM]
	/*
		exec spa.SetQueProcsCheckinBookingSMSCRM '12:00', 48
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
        SET @sBackTimeInMin = CAST(LEFT(@pExecTime, 2) AS INT) * 60 + CAST(RIGHT(@pExecTime, 2) AS INT);
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';

		
        SET @sNow = SYSDATETIME();
		
	-- Test
	--SET @sNow= '2017-06-07 13:00:00' 
		
        SET @sStartDateTime = DATEADD(MINUTE, @pReminderHr * 60 - @sBackTimeInMin, @sNow);
        SET @sEndDateTime = DATEADD(HOUR, 24, @sStartDateTime);
            
        WITH    cteSMSList
                  AS ( SELECT   cis.wBookingRid ,
                                ( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                       WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                       WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                       WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
                                       WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                       WHEN wWrittenLang = 'TH' THEN 'th-TH'
                                       ELSE 'zh-TW'
                                  END ) AS wLangCd
                       FROM     CRM.dbo.eBookingCheckInService cis
                                LEFT JOIN CRM.dbo.eBooking b ON cis.wBookingRid = b.RowID
                                LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                       WHERE    cis.wBookingStatus = 'C'
                                AND @sStartDateTime <= cis.wArrivalTimeToG15nG16                                
								AND cis.wArrivalTimeToG15nG16 <= @sEndDateTime
                                AND b.wApprovalAgentCodeIn <> ''
                                AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = b.wApprovalAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_CHECKINBOOKING_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'CHECKINBOOKINGSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSCheckInBooking' AS wSpName ,
                                        ( '@pBookingRid=' + CAST(wBookingRid AS VARCHAR) + ', ' + '@pGuid='''', ' + '@pLangCd=' + CHAR(39) + wLangCd + CHAR(39) ) AS wSpParam ,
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
