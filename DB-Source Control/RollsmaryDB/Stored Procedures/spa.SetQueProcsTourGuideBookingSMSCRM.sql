SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsTourGuideBookingSMSCRM]
	/*
		exec spa.SetQueProcsTourGuideBookingSMSCRM '12:00', 48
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
        SET @sBackTimeInMin = CAST(LEFT(@pExecTime, 2) AS INT) * 60
            + CAST(RIGHT(@pExecTime, 2) AS INT);
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';

		
        SET @sNow = SYSDATETIME();
		
	-- Test
	--SET @sNow= '2017-09-11 00:00:00' 
		
        SET @sStartDateTime = DATEADD(MINUTE,
                                      @pReminderHr * 60 - @sBackTimeInMin,
                                      @sNow);
        SET @sEndDateTime = DATEADD(HOUR, 24, @sStartDateTime)

	--SELECT @sStartDateTime, @sEndDateTime

	;
        WITH    cteSMSList
                  AS ( SELECT   tg.wBookingRid ,
                                ( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                       WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                       WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                       WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
                                       WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                       WHEN wWrittenLang = 'TH' THEN 'th-TH'
                                       ELSE 'zh-TW'
                                  END ) AS wLangCd
                       FROM     CRM.dbo.eBookingTourGuide tg
                                LEFT JOIN CRM.dbo.eBooking b ON tg.wBookingRid = b.RowID
                                LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                       WHERE    tg.wBookingStatus = 'C'
                                AND @sStartDateTime <= tg.wStartDt
                                AND tg.wStartDt <= @sEndDateTime
                                AND b.wApprovalAgentCodeIn <> ''
								AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = b.wApprovalAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_TOURGUIDEBOOKING_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'TOURGUIDEBOOKINGSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSTourGuideBooking' AS wSpName ,
                                        ( '@pBookingRid='
                                          + CAST(wBookingRid AS VARCHAR)
                                          + ', ' + '@pGuid='''', '
                                          + '@pLangCd=' + CHAR(39) + wLangCd
                                          + CHAR(39) ) AS wSpParam ,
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
