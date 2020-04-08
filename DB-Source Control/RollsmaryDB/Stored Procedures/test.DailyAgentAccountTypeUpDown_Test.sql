SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[DailyAgentAccountTypeUpDown_Test]
    @pAgentCodeIn VARCHAR(14) = '',
    @pCompNo INT = 0,
    @pRtnCode INT = 0 OUTPUT,
    @pErrMessage NVARCHAR(2000) = '' OUTPUT
    WITH EXEC AS CALLER
AS
    BEGIN
        SET NOCOUNT ON;
	----------------------------------------------------------------------------------------
	-- Skip all trigger, test Use
        DECLARE @sContext_info VARBINARY(128);
        SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
        SET CONTEXT_INFO @sContext_info;
	----------------------------------------------------------------------------------------
        IF ( @pCompNo = 0 )
            BEGIN
                SET @pCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
            END; 

        DECLARE @sBillion NUMERIC(22, 4),
            @s10k INT,
            @sNow DATETIME2,
		--@sNowDate			DATE,
            @sDate DATE,
            @sShift INT,
            @sValidDate DATE,
            @sValidDateLast DATE,
            @sValidDateLast2 DATE,
            @sValidDateLast3 DATE,
            @sBatchNo BIGINT,
            @sTag NVARCHAR(200),
            @sTagNoBDOther NVARCHAR(1) = 'N',
            @sURLSMSInternal NVARCHAR(400),
            @sCurYearMth VARCHAR(6),
            @sLastYearMth VARCHAR(6),
            @sLast2YearMth VARCHAR(6),
            @sLast3YearMth VARCHAR(6),
            @sRoomId INT = 0,
            @sSMSID VARCHAR(50),
            @sSMSPWD VARCHAR(50),
            @sTopAgentCodeIn VARCHAR(18),
            @sCompanyGroup NVARCHAR(50),
            @sCompanyEmail NVARCHAR(300),
            @sCompCName NVARCHAR(100),
            @sBDStaff NVARCHAR(400),
            @sBDTel NVARCHAR(400),
            @sBDMainOfficeEmail NVARCHAR(400),
            @sURLBTM NVARCHAR(400),
            @sUpdDt DATETIME2;

        
        SELECT  @sSMSID = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'SMS_ID'
                AND wType = 'SYS';
        SELECT  @sSMSPWD = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'SMS_PW'
                AND wType = 'SYS';
        SELECT  @sURLSMSInternal = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'SUNCITY_SMS_API';
        SELECT  @sBDMainOfficeEmail = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'Email_BD_MainOffice';
        SELECT  @sURLBTM = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE';
    
        SELECT  @sRoomId = wRoomId
        FROM    mCompany
        WHERE   wCompNo = @pCompNo;
        SELECT  @sCompanyGroup = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'COMPANY_GROUP'
                AND wType = 'SYS';
        SELECT  @sCompanyEmail = ISNULL(wEmail, ''),
                @sCompCName = wCName
        FROM    mCompany
        WHERE   wCompNo = @pCompNo;

        DECLARE @sSMSURL NVARCHAR(300);

        SELECT  @sSMSURL = wValue
        FROM    mSysTable
        WHERE   wItemCode = 'SMS_PROVIDER_URL';


        SET @sBillion = 100000000;
        SET @s10k = 10000.0;
        SET @sNow = dbo.fnUTC8Now();
	--SET @sNowDate = CAST(@sNow AS Date);

        EXEC dbo.spaNextSeq @pCompNo = 0, @pTableCode = N'eAgentAccountTypeTran', @pSeqNo = @sBatchNo OUTPUT;
	--Test Use
	--SET @sBatchNo = 9999999;
    
    -- small table use variable table
        DECLARE @sAccountTypeReq TABLE
            (
              wAccountType VARCHAR(5),
              wAmount NUMERIC(22, 4),
              wIsSupremacy INT DEFAULT 0
            );
    
        INSERT  INTO @sAccountTypeReq
                ( wAccountType,
                  wAmount,
                  wIsSupremacy
                )
                SELECT  *
                FROM    dbo.fnAccountTypeReq();
	--VALUES
    --('1', 0), ('2', 1), ('3', 100000000), ('4', 500000000), ('5', 1000000000), ('6', 1500000000), ('7', 2000000000), ('8', 999999999999999999.9999)
    

        SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(@pCompNo);
        SELECT  @sDate = wDate,
                @sShift = wShift
        FROM    eCompShift
        WHERE   wCompNo = @pCompNo
                AND wComplete = 0;
        SELECT  @sValidDate = DATEADD(DAY, -1, dbo.fnAddYearMth(@sCurYearMth, 4) + '01'),
                @sValidDateLast = DATEADD(DAY, -1, dbo.fnAddYearMth(@sCurYearMth, 3) + '01'),
                @sValidDateLast2 = DATEADD(DAY, -1, dbo.fnAddYearMth(@sCurYearMth, 2) + '01'),
                @sValidDateLast3 = DATEADD(DAY, -1, dbo.fnAddYearMth(@sCurYearMth, 1) + '01');

        SET @sLastYearMth = dbo.fnAddYearMth(@sCurYearMth, -1);
        SET @sLast2YearMth = dbo.fnAddYearMth(@sLastYearMth, -1);
        SET @sLast3YearMth = dbo.fnAddYearMth(@sLast2YearMth, -1);

	
        CREATE TABLE #sFilterSubAgent
            (
              wAgentCodeIn VARCHAR(14)
            );
    
        CREATE TABLE #sFilterAgent
            (
              wAgentCodeIn VARCHAR(14)
            );
    
    -- 戶口離場, 只檢視該戶口全線的升降
        IF ISNULL(@pAgentCodeIn, '') != ''
            BEGIN
                SELECT  @sTopAgentCodeIn = wLvlAgentCodeIn
                FROM    mAgentLevel al
                WHERE   wExpireYearMth = ''
                        AND al.wAgentLevel = 1
                        AND wAgentCodeIn = @pAgentCodeIn;

                INSERT  INTO #sFilterSubAgent
                        ( wAgentCodeIn
                        )
                        SELECT  wAgentCodeIn
                        FROM    mAgentLevel al WITH ( NOLOCK )
                        WHERE   al.wExpireYearMth = ''
                                AND ( ISNULL(@sTopAgentCodeIn, '') = ''
                                      OR al.wLvlAgentCodeIn = @sTopAgentCodeIn
                                    )
                        GROUP BY al.wAgentCodeIn;
            
                INSERT  INTO #sFilterAgent
                        ( wAgentCodeIn
                        )
                        SELECT  wLvlAgentCodeIn
                        FROM    mAgentLevel al WITH ( NOLOCK )
                        WHERE   al.wExpireYearMth = ''
                                AND wAgentCodeIn = @pAgentCodeIn
                        GROUP BY al.wLvlAgentCodeIn;
            END;

	/* -- Check agent scope
	SELECT @sTopAgentCodeIn, a.wAgentCode_Display FROM
    	#sFilterAgent fil INNER JOIN mAgent a ON fil.wAgentCodeIn = a.wAgentCodeIn
	return;
    */
    
        SELECT  wLineGrp
        INTO    #sOtherLineGrp
        FROM    mCompanyLineGrp cl
        WHERE   cl.wLineGrp != ''
                AND cl.wExpireYearMth = ''
        GROUP BY cl.wLineGrp;
        WITH    cteAgentSoleRolling
                  AS ( SELECT   rtd.wAgentCodeIn,
                                wRolling = ISNULL(SUM(CASE WHEN CONCAT(wYear, wMonth) = @sCurYearMth THEN rtd.wRolling
                                                           ELSE 0
                                                      END * rtd.wFxRate), 0),
                                wLastMthRolling = ISNULL(SUM(CASE WHEN CONCAT(wYear, wMonth) = @sLastYearMth
                                                                  THEN rtd.wRolling
                                                                  ELSE 0
                                                             END * rtd.wFxRate), 0),
                                wLast2MthRolling = ISNULL(SUM(CASE WHEN CONCAT(wYear, wMonth) = @sLast2YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wFxRate), 0),
                                wLast3MthRolling = ISNULL(SUM(CASE WHEN CONCAT(wYear, wMonth) = @sLast3YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wFxRate), 0)
                       FROM     eRollTranDtl rtd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rtd.wTranNo = rt.wTranNo
                                INNER JOIN mAgent a WITH ( NOLOCK ) ON rtd.wAgentCodeIn = a.wAgentCodeIn
                                LEFT JOIN #sFilterSubAgent filAgent ON filAgent.wAgentCodeIn = rtd.wAgentCodeIn
                                LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
                       WHERE    CONCAT(wYear, wMonth) IN ( @sCurYearMth, @sLastYearMth, @sLast2YearMth, @sLast3YearMth )
                                AND ISNULL(rtd.wSettleInstantTranNo, '') = ''
                                AND rt.wStatus = 'C'
                                AND ( ISNULL(@pAgentCodeIn, '') = ''
                                      OR filAgent.wAgentCodeIn IS NOT NULL
                                    )
                                AND filLG.wLineGrp IS NULL
                       GROUP BY rtd.wAgentCodeIn
                     ),
                cteAgentOperateRolling
                  AS ( SELECT   rtd.wAgentCodeIn,
                                wRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                                           THEN rtd.wRolling
                                                           ELSE 0
                                                      END * rtd.wCustFxRate), 0),
                                wLastMthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLastYearMth
                                                                  THEN rtd.wRolling
                                                                  ELSE 0
                                                             END * rtd.wCustFxRate), 0),
                                wLast2MthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLast2YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wCustFxRate), 0),
                                wLast3MthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLast3YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wCustFxRate), 0)
                       FROM     dbo.eOperateTranDtl AS rtd WITH ( NOLOCK )
                                INNER JOIN eOperateTran rt WITH ( NOLOCK ) ON rtd.wOperateTranRID = rt.RowID
                                INNER JOIN mAgent a WITH ( NOLOCK ) ON rtd.wAgentCodeIn = a.wAgentCodeIn
                                LEFT JOIN #sFilterSubAgent filAgent ON filAgent.wAgentCodeIn = rtd.wAgentCodeIn
                                LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) IN ( @sCurYearMth, @sLastYearMth, @sLast2YearMth,
                                                                       @sLast3YearMth )
                                AND ( ISNULL(@pAgentCodeIn, '') = ''
                                      OR filAgent.wAgentCodeIn IS NOT NULL
                                    )
                                AND filLG.wLineGrp IS NULL
                       GROUP BY rtd.wAgentCodeIn
                     ),
                cteAgentForeignRolling
                  AS ( SELECT   rtd.wAgentCodeIn,
                                wRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                                           THEN rtd.wRolling
                                                           ELSE 0
                                                      END * rtd.wCustFxRate), 0),
                                wLastMthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLastYearMth
                                                                  THEN rtd.wRolling
                                                                  ELSE 0
                                                             END * rtd.wCustFxRate), 0),
                                wLast2MthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLast2YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wCustFxRate), 0),
                                wLast3MthRolling = ISNULL(SUM(CASE WHEN SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sLast3YearMth
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wCustFxRate), 0)
                       FROM     dbo.eForeignTranDtl AS rtd WITH ( NOLOCK )
                                INNER JOIN eForeignTran rt WITH ( NOLOCK ) ON rtd.wForeignTranRID = rt.RowID
                                INNER JOIN mAgent a WITH ( NOLOCK ) ON rtd.wAgentCodeIn = a.wAgentCodeIn
                                LEFT JOIN #sFilterSubAgent filAgent ON filAgent.wAgentCodeIn = rtd.wAgentCodeIn
                                LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) IN ( @sCurYearMth, @sLastYearMth, @sLast2YearMth,
                                                                       @sLast3YearMth )
                                AND ( ISNULL(@pAgentCodeIn, '') = ''
                                      OR filAgent.wAgentCodeIn IS NOT NULL
                                    )
                                AND filLG.wLineGrp IS NULL
                       GROUP BY rtd.wAgentCodeIn
                     ),
                cteAgentAllRolling
                  AS ( SELECT   *
                       FROM     cteAgentSoleRolling
                       UNION
                       SELECT   *
                       FROM     cteAgentOperateRolling
                       UNION
                       SELECT   *
                       FROM     cteAgentForeignRolling
                     ),
                cteAgentLineRolling
                  AS ( SELECT   a.wAgentCodeIn,
                                wRolling = SUM(r.wRolling) / @sBillion,
                                wLastMthRolling = SUM(r.wLastMthRolling) / @sBillion,
                                wLast2MthRolling = SUM(r.wLast2MthRolling) / @sBillion,
                                wLast3MthRolling = SUM(r.wLast3MthRolling) / @sBillion
                       FROM     mAgent a WITH ( NOLOCK )
                                INNER JOIN mAgentLevel al WITH ( NOLOCK ) ON a.wAgentCodeIn = al.wLvlAgentCodeIn
                                                                             AND al.wExpireYearMth = ''
                                                                             AND ( a.wShareLevel = al.wShareLevel
                                                                                   OR al.wGroupHasCapital = 0
                                                                                 )
                                LEFT JOIN #sOtherLineGrp fil ON a.wLineGrp = fil.wLineGrp
                                LEFT JOIN cteAgentAllRolling r ON r.wAgentCodeIn = al.wAgentCodeIn
                       WHERE    a.wAgentLevel >= 3
                                AND a.wType = 'AGENT'
                                AND fil.wLineGrp IS NULL
                                AND ( SELECT    COUNT(*)
                                      FROM      #sFilterAgent
                                    ) = 0
                                OR a.wAgentCodeIn IN ( SELECT   wAgentCodeIn
                                                       FROM     #sFilterAgent )
                       GROUP BY a.wAgentCodeIn
                     ),
                cteLastUpDn
                  AS ( SELECT   wAgentCodeIn,
                                wLastBatchNo = MAX(att.wBatchNo)
                       FROM     eAgentAccountTypeTran att
                       GROUP BY wAgentCodeIn
                     ),
                cteAgentAccountTypeTran
                  AS ( SELECT   att.*
                       FROM     eAgentAccountTypeTran att
                                INNER JOIN cteLastUpDn fil ON att.wAgentCodeIn = fil.wAgentCodeIn
                                                              AND att.wBatchNo = fil.wLastBatchNo
                     )
            -------------------------------------------------------------------------------------------------------------------------------------------
	-- Main Working data set
	-------------------------------------------------------------------------------------------------------------------------------------------
	SELECT  a.wAgentCodeIn,
            a.wAgentCode,
            a.wAgentCode_Old,
            a.wCName,
            a.wAccountType,
            r.wRolling,
            r.wLastMthRolling,
            r.wLast2MthRolling,
            r.wLast3MthRolling,
            wValidDate = ISNULL(att.wValidDate, '1900-01-01'),
            wNearlyNextAccountTypeUp = CASE WHEN a.wAccountType > '1'
                                                 AND r.wRolling >= atr.wAmount * 0.8
                                                 AND r.wRolling < atr.wAmount THEN 1
                                            ELSE 0
                                       END,
            wExpectHigestAccountType = 0,
            wExpectHighestValidDate = @sValidDate,
            wExpectAccountType = CASE WHEN mae.wIsSupremacy = N'Y' THEN 4
                                      WHEN r.wRolling >= 1 THEN 3
                                      WHEN r.wRolling > 0 AND r.wLastMthRolling > 0 AND r.wLast2MthRolling > 0 THEN 2
                                      ELSE 1
                                 END,
            wExpectAccountTypeLastMth = CASE WHEN mae.wIsSupremacy = N'Y' THEN 4
                                             WHEN r.wLastMthRolling >= 1 THEN 3
                                             WHEN r.wLastMthRolling > 0 AND r.wLast2MthRolling > 0 AND r.wLast3MthRolling > 0 THEN 2
                                             ELSE 1
                                        END,
            wExpectAccountTypeLast2Mth = CASE WHEN mae.wIsSupremacy = N'Y' THEN 4
                                              WHEN r.wLast2MthRolling >= 1 THEN 3
                                              WHEN r.wLastMthRolling > 0 AND r.wLast2MthRolling > 0 AND r.wLast3MthRolling > 0 THEN 2
                                              ELSE 1
                                         END,
            wExpectAccountTypeLast3Mth = CASE WHEN mae.wIsSupremacy = N'Y' THEN 4
                                              WHEN r.wLast3MthRolling >= 1 THEN 3
                                              WHEN r.wLastMthRolling > 0 AND r.wLast2MthRolling > 0 AND r.wLast3MthRolling > 0 THEN 2
                                              ELSE 1
                                         END
    INTO    #sWorkingSet
    FROM    cteAgentLineRolling r
            INNER JOIN mAgent a WITH ( NOLOCK ) ON r.wAgentCodeIn = a.wAgentCodeIn
            INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = a.wAgentCodeIn
            LEFT JOIN @sAccountTypeReq atr ON a.wAccountType + 1 = atr.wAccountType
            LEFT JOIN cteAgentAccountTypeTran att ON r.wAgentCodeIn = att.wAgentCodeIn
	-- For testing data sometimes set wAccountType in vip vvip normal ....
    WHERE   ISNUMERIC(a.wAccountType) = 1;
        

        UPDATE  #sWorkingSet
        SET     wExpectHigestAccountType = CASE WHEN wExpectAccountType >= wExpectAccountTypeLastMth
                                                     AND wExpectAccountType >= wExpectAccountTypeLast2Mth
                                                     AND wExpectAccountType >= wExpectAccountTypeLast3Mth
                                                THEN wExpectAccountType
                                                WHEN wExpectAccountTypeLastMth >= wExpectAccountTypeLast2Mth
                                                     AND wExpectAccountTypeLastMth >= wExpectAccountTypeLast3Mth
                                                THEN wExpectAccountTypeLastMth
                                                WHEN wExpectAccountTypeLast2Mth >= wExpectAccountTypeLast3Mth
                                                THEN wExpectAccountTypeLast2Mth
                                                ELSE wExpectAccountTypeLast3Mth
                                           END,
                wExpectHighestValidDate = CASE WHEN wExpectAccountType >= wExpectAccountTypeLastMth
                                                    AND wExpectAccountType >= wExpectAccountTypeLast2Mth
                                                    AND wExpectAccountType >= wExpectAccountTypeLast3Mth
                                               THEN @sValidDate
                                               WHEN wExpectAccountTypeLastMth >= wExpectAccountTypeLast2Mth
                                                    AND wExpectAccountTypeLastMth >= wExpectAccountTypeLast3Mth
                                               THEN @sValidDateLast
                                               WHEN wExpectAccountTypeLast2Mth >= wExpectAccountTypeLast3Mth
                                               THEN @sValidDateLast2
                                               ELSE @sValidDateLast3
                                          END;

        SELECT  @sValidDate,
                *
        FROM    #sWorkingSet
        ORDER BY wRolling DESC;

	-- Get BD Staff Name And Tel
        CREATE TABLE #sBDStaff
            (
              wAgentCodeIn VARCHAR(14),
              wBDStaff NVARCHAR(400),
              wBDTel NVARCHAR(400)
            );
    
        BEGIN TRY
            IF EXISTS ( SELECT  *
                        FROM    sys.servers
                        WHERE   name = N'CRM_LINK' )
                BEGIN
                    INSERT  INTO #sBDStaff
                            ( wAgentCodeIn,
                              wBDStaff,
                              wBDTel
                            )
                            SELECT
				DISTINCT            ws.wAgentCodeIn,
                                    FullName = dbo.[fnCRMFormatFullname](e.FirstName, e.LastName),
                                    e.MobilePhone
                            FROM    #sWorkingSet ws
                                    INNER JOIN [CRM_LINK].[CRMLive_MSCRM].[dbo].ContactExtensionBase b ON ws.wAgentCode_Old = b.sc_agentcodeold COLLATE SQL_Latin1_General_CP1_CI_AS
                                    LEFT JOIN [CRM_LINK].[CRMLive_MSCRM].[dbo].SystemUserBase e WITH ( NOLOCK ) ON b.sc_primaryresponse = e.SystemUserId;

                    SELECT  @sBDStaff = wBDStaff,
                            @sBDTel = wBDTel
                    FROM    #sBDStaff
                    WHERE   wAgentCodeIn = @pAgentCodeIn;
                END;
        END TRY
        BEGIN CATCH
        END CATCH;

        DECLARE @sAgentAcountTypeTranRID BIGINT,
            @sAgentCodeIn VARCHAR(14),
            @sAgentCode NVARCHAR(20),
            @sAccountTypeFm NVARCHAR(30),
            @sAccountTypeTo NVARCHAR(30),
            @sAccountTypeFmCName NVARCHAR(30),
            @sAccountTypeToCName NVARCHAR(30),
            @sStatus VARCHAR(5),
            @sAgentLineGrp NVARCHAR(10),
            @sRolling NUMERIC(22, 4),
            @sWrittenLang VARCHAR(5),
            @sAgentCName NVARCHAR(200),
            @sAgentTel NVARCHAR(500),
            @sSMSTemplateName VARCHAR(50),
            @sSMSTemplate NVARCHAR(4000),
            @sSmsContent NVARCHAR(MAX),
            @sNextRolling NUMERIC(22, 4),
            @sNextAccountTypeName NVARCHAR(50),
            @sSMSRID BIGINT,
            @sSMSMessageRID BIGINT,
            @sSMSDtlRID BIGINT,
            @sAgentSoleRolling NUMERIC(22, 4),
            @sAgentSoleRollingToday NUMERIC(22, 4),
            @sAgentSoleRollingYesterday NUMERIC(22, 4),
            @sAgentSoleRollingBe4Yes NUMERIC(22, 4),
            @sGiftPoints INT = 0,
            @sGiftRoom INT = 0,
            @sGiftAirTicket INT = 0,
            @sGiftMonthRoom INT = 0,
            @sAPILogRtnCode INT,
            @sAPILogErrMsg NVARCHAR(2000),
            @sPostData NVARCHAR(MAX),
            @sLoopCount INT = 2, -- Check 2days before

		-- EMAIL
            @sRecipients VARCHAR(MAX) = @sCompanyEmail,
            @sSubject NVARCHAR(100) = N'Rollex 系統訊息: 贈送禮物',
            @sMessage NVARCHAR(MAX);

        IF ISNULL(@sAccountTypeFm, '1') >= '3'
            SET @sRecipients = @sBDMainOfficeEmail;
        ELSE
            SET @sRecipients = CONCAT(@sRecipients, ';', @sBDMainOfficeEmail);

        SELECT  @sAgentCName = CONCAT(a.wCName, CASE a.wSex
                                                  WHEN 'M' THEN N'先生'
                                                  WHEN 'F' THEN N'女仕'
                                                  ELSE N''
                                                END),
                @sAgentCode = a.wAgentCode_Display,
                @sWrittenLang = wWrittenLang,
                @sAgentLineGrp = wLineGrp,
                @sAgentTel = wTelSMS,
                @sAccountTypeFm = wAccountType,
                @sSubject = CONCAT(@sSubject, ' (', a.wAgentCode_Display, ')')
        FROM    mAgent a WITH ( NOLOCK )
        WHERE   wAgentCodeIn = @pAgentCodeIn;
        BEGIN TRY
            BEGIN TRAN;
	-- Only run when Agent leave
            IF ISNULL(@pAgentCodeIn, '') != ''
                BEGIN
	-------------------------------------------------------------------------------------------------------------------------------------------
	-- LOOP for Bonus Gift, Dont need to check up level
	-- 1. Daily 50M => 1000Points
	-- 2. Daily 100M => ROOM
	-- 3. Daily 200M => AIRTICKET
	-- 4. Monthly Every 2B => MONTHROOM
	-------------------------------------------------------------------------------------------------------------------------------------------
                    PRINT '--- start Bonus Gift ------------------------------------';
                    SELECT  @sAgentSoleRollingBe4Yes = SUM(CASE WHEN rtd.wDate = DATEADD(DAY, -2, @sDate)
                                                                THEN rtd.wRolling
                                                                ELSE 0
                                                           END * rtd.wFxRate) / @s10k,
                            @sAgentSoleRollingYesterday = SUM(CASE WHEN rtd.wDate = DATEADD(DAY, -1, @sDate)
                                                                   THEN rtd.wRolling
                                                                   ELSE 0
                                                              END * rtd.wFxRate) / @s10k,
                            @sAgentSoleRollingToday = SUM(CASE WHEN rtd.wDate = @sDate THEN rtd.wRolling
                                                               ELSE 0
                                                          END * rtd.wFxRate) / @s10k,
                            @sAgentSoleRolling = SUM(rtd.wRolling * rtd.wFxRate) / @s10k
                    FROM    eRollTranDtl rtd WITH ( NOLOCK )
                            INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rtd.wTranNo = rt.wTranNo
                            INNER JOIN mCompany c ON rt.wCompNo = c.wCompNo
                            INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = rtd.wAgentCodeIn
                            LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
                    WHERE   rtd.wAgentCodeIn = @pAgentCodeIn
                            AND rt.wStatus = 'C'
                            AND CONCAT(rtd.wYear, rtd.wMonth) = @sCurYearMth
                            AND c.wLocationGrp = 'mac01'
                            AND filLG.wLineGrp IS NULL
                            AND ISNULL(rt.wShowType, '') IN ( '', 'BX' );
		--Loop for back 2 days
                    WHILE ( @sLoopCount >= 0 )
                        BEGIN

                            SELECT  @sGiftPoints = SUM(CASE WHEN wType = 'POINTS' THEN 1
                                                            ELSE 0
                                                       END),
                                    @sGiftRoom = SUM(CASE WHEN wType = 'ROOM' THEN 1
                                                          ELSE 0
                                                     END),
                                    @sGiftAirTicket = SUM(CASE WHEN wType = 'AIRTICKET' THEN 1
                                                               ELSE 0
                                                          END)
                            FROM    eBonusGift bg
                            WHERE   wAgentCodeIn = @pAgentCodeIn
                                    AND wDate = DATEADD(DAY, @sLoopCount * -1, @sDate);
        
                            IF ( CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                      WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                      ELSE @sAgentSoleRollingToday
                                 END >= 5000
                                 AND ISNULL(@sGiftPoints, 0) = 0
                               )
                                BEGIN
                                    INSERT  INTO eBonusGift
                                            ( wCompNo,
                                              wCurDateTime,
                                              wYearMth,
                                              wAgentCodeIn,
                                              wType,
                                              wChecked,
                                              wRemark,
                                              wUpdBy,
                                              wUpdDt,
                                              wDate,
                                              wRollingToday
                                            )
                                    VALUES  ( @pCompNo,
                                              @sNow,
                                              @sCurYearMth,
                                              @pAgentCodeIn,
                                              'POINTS',
                                              'N',
                                              N'',
                                              0,
                                              @sNow,
                                              DATEADD(DAY, @sLoopCount * -1, @sDate),
                                              CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                                   WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                                   ELSE @sAgentSoleRollingToday
                                              END
                                            );
                                    SET @sMessage = CONCAT(ISNULL(@sMessage + CHAR(13) + CHAR(10), ''), @sAgentCode, ' ',
                                                           @sAgentCName, N' 在 ', DATEADD(DAY, @sLoopCount * -1, @sDate),
                                                           N' 於 ', @sCompCName, N'轉碼',
                                                           CONVERT(REAL, CASE WHEN @sLoopCount = 2
                                                                              THEN @sAgentSoleRollingBe4Yes
                                                                              WHEN @sLoopCount = 1
                                                                              THEN @sAgentSoleRollingYesterday
                                                                              ELSE @sAgentSoleRollingToday
                                                                         END), N'萬, 贈送 食飛');
                                    SET @sSMSTemplateName = 'SMS_BonusGiftPoints';
                                END;
                            IF ( CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                      WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                      ELSE @sAgentSoleRollingToday
                                 END >= 10000
                                 AND ISNULL(@sGiftRoom, 0) = 0
                               )
                                BEGIN
                                    INSERT  INTO eBonusGift
                                            ( wCompNo,
                                              wCurDateTime,
                                              wYearMth,
                                              wAgentCodeIn,
                                              wType,
                                              wChecked,
                                              wRemark,
                                              wUpdBy,
                                              wUpdDt,
                                              wDate,
                                              wRollingToday
                                            )
                                    VALUES  ( @pCompNo,
                                              @sNow,
                                              @sCurYearMth,
                                              @pAgentCodeIn,
                                              'ROOM',
                                              'N',
                                              N'',
                                              0,
                                              @sNow,
                                              DATEADD(DAY, @sLoopCount * -1, @sDate),
                                              CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                                   WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                                   ELSE @sAgentSoleRollingToday
                                              END
                                            );
                                    SET @sMessage = CONCAT(ISNULL(@sMessage + CHAR(13) + CHAR(10), ''), @sAgentCode, ' ',
                                                           @sAgentCName, N' 在 ', DATEADD(DAY, @sLoopCount * -1, @sDate),
                                                           N' 於 ', @sCompCName, N'轉碼',
                                                           CONVERT(REAL, CASE WHEN @sLoopCount = 2
                                                                              THEN @sAgentSoleRollingBe4Yes
                                                                              WHEN @sLoopCount = 1
                                                                              THEN @sAgentSoleRollingYesterday
                                                                              ELSE @sAgentSoleRollingToday
                                                                         END), N'萬, 贈送 房間');
                                    SET @sSMSTemplateName = 'SMS_BonusGiftRoom';
                                    SET @sTagNoBDOther = 'Y';
                                END;
                            IF ( CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                      WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                      ELSE @sAgentSoleRollingToday
                                 END >= 20000
                                 AND ISNULL(@sGiftAirTicket, 0) = 0
                               )
                                BEGIN
                                    INSERT  INTO eBonusGift
                                            ( wCompNo,
                                              wCurDateTime,
                                              wYearMth,
                                              wAgentCodeIn,
                                              wType,
                                              wChecked,
                                              wRemark,
                                              wUpdBy,
                                              wUpdDt,
                                              wDate,
                                              wRollingToday
                                            )
                                    VALUES  ( @pCompNo,
                                              @sNow,
                                              @sCurYearMth,
                                              @pAgentCodeIn,
                                              'AIRTICKET',
                                              'N',
                                              N'',
                                              0,
                                              @sNow,
                                              DATEADD(DAY, @sLoopCount * -1, @sDate),
                                              CASE WHEN @sLoopCount = 2 THEN @sAgentSoleRollingBe4Yes
                                                   WHEN @sLoopCount = 1 THEN @sAgentSoleRollingYesterday
                                                   ELSE @sAgentSoleRollingToday
                                              END
                                            );
                                    SET @sMessage = CONCAT(ISNULL(@sMessage + CHAR(13) + CHAR(10), ''), @sAgentCode, ' ',
                                                           @sAgentCode, N' 在 ', DATEADD(DAY, @sLoopCount * -1, @sDate),
                                                           N' 於 ', @sAgentCName, '  ', @sCompCName, N'轉碼',
                                                           CONVERT(REAL, CASE WHEN @sLoopCount = 2
                                                                              THEN @sAgentSoleRollingBe4Yes
                                                                              WHEN @sLoopCount = 1
                                                                              THEN @sAgentSoleRollingYesterday
                                                                              ELSE @sAgentSoleRollingToday
                                                                         END), N'萬, 贈送 機票');
                                    SET @sSMSTemplateName = 'SMS_BonusGiftAirTicket';
                                    SET @sTagNoBDOther = 'Y';
                                END;

                            SET @sLoopCount = @sLoopCount - 1;
                        END;
		

                    SELECT  @sGiftMonthRoom = SUM(CASE WHEN wType = 'MONTHROOM' THEN 1
                                                       ELSE 0
                                                  END)
                    FROM    eBonusGift bg
                    WHERE   wAgentCodeIn = @pAgentCodeIn
                            AND wYearMth = @sCurYearMth;

        -- 長房要用甶全月全線轉碼
                    IF ( @sAgentSoleRolling >= 200000
                         AND ISNULL(@sGiftMonthRoom, 0) = 0
                       )
                        BEGIN
                            INSERT  INTO eBonusGift
                                    ( wCompNo,
                                      wCurDateTime,
                                      wYearMth,
                                      wAgentCodeIn,
                                      wType,
                                      wChecked,
                                      wRemark,
                                      wUpdBy,
                                      wUpdDt,
                                      wDate,
                                      wRollingToday
                                    )
                            VALUES  ( @pCompNo,
                                      @sNow,
                                      @sCurYearMth,
                                      @pAgentCodeIn,
                                      'MONTHROOM',
                                      'N',
                                      N'',
                                      0,
                                      @sNow,
                                      @sDate,
                                      @sAgentSoleRolling
                                    );
                            SET @sMessage = CONCAT(ISNULL(@sMessage + CHAR(13) + CHAR(10), ''), @sAgentCode, ' ',
                                                   @sAgentCName, N' 於 ', @sCompCName, N'轉碼',
                                                   CONVERT(REAL, @sAgentSoleRolling), N'萬, 贈送 長房');
                        END;

		-- SEND SMS --
                    IF ISNULL(@sSMSTemplateName, '') != ''
                        BEGIN
                            SELECT TOP 1
                                    @sSMSTemplate = wMessage
                            FROM    mSMSLanguage
                            WHERE   wItemCode = @sSMSTemplateName
                                    AND wLangCode IN ( @sWrittenLang, 'HKG' )
                            ORDER BY CASE WHEN wLangCode = 'HKG' THEN 1
                                          ELSE 0
                                     END;

                            IF ISNULL(@sSMSTemplate, '') != ''
                                BEGIN
                                    SET @sSmsContent = @sSMSTemplate;

				--SET @sSmsContent = REPLACE(@sSmsContent, '<CompanyGroup>', ISNULL(@sCompanyGroup, ''))
                                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<CompanyGroup>',
                                                                              ISNULL(@sCompanyGroup, ''));
				--SET @sSmsContent = REPLACE(@sSmsContent, '<wAgentCName>', ISNULL(@sAgentCName, ''))
                                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAgentCName>',
                                                                              ISNULL(@sAgentCName, ''));
				
				--PRINT @sSmsContent;
                                    IF ( ISNULL(@sBDStaff, '') != '' )
                                        BEGIN
                                            SELECT TOP 1
                                                    @sTag = wMessage
                                            FROM    mSMSLanguage
                                            WHERE   wItemCode = 'tagBD'
                                                    AND wLangCode IN ( @sWrittenLang, 'HKG' )
                                            ORDER BY CASE WHEN wLangCode = 'HKG' THEN 1
                                                          ELSE 0
                                                     END;
                                        END; 
                                    ELSE
                                        BEGIN 
                                            IF @sTagNoBDOther = 'Y'
                                                BEGIN
                                                    SELECT TOP 1
                                                            @sTag = wMessage
                                                    FROM    mSMSLanguage
                                                    WHERE   wItemCode = 'tagNoBDOther'
                                                            AND wLangCode IN ( @sWrittenLang, 'HKG' )
                                                    ORDER BY CASE WHEN wLangCode = 'HKG' THEN 1
                                                                  ELSE 0
                                                             END;
                                                END;
                                            ELSE
                                                BEGIN
                                                    SELECT TOP 1
                                                            @sTag = wMessage
                                                    FROM    mSMSLanguage
                                                    WHERE   wItemCode = 'tagNoBD'
                                                            AND wLangCode IN ( @sWrittenLang, 'HKG' )
                                                    ORDER BY CASE WHEN wLangCode = 'HKG' THEN 1
                                                                  ELSE 0
                                                             END;
                                                END;
                                        END; 
				--SET @sSmsContent = REPLACE(@sSmsContent, '<tagBD>', @sTag)
                                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<tagBD>', @sTag);

--				IF ISNULL(@sSmsContent, '') != '' AND CHARINDEX('<OptionalNormal>', @sSmsContent) > 0 BEGIN
					-- VIP VVIP and have BD
                                    IF ISNULL(@sAccountTypeFm, '1') >= '3'
                                        BEGIN
                                            IF CHARINDEX('<OptionalNormal>', @sSmsContent) > 0
                                                BEGIN
                                                    SET @sSmsContent = STUFF(@sSmsContent,
                                                                             CHARINDEX('<OptionalNormal>', @sSmsContent),
                                                                             CHARINDEX('</OptionalNormal>', @sSmsContent)
                                                                             - CHARINDEX('<OptionalNormal>',
                                                                                         @sSmsContent)
                                                                             + LEN('</OptionalNormal>'), '');
							--SET @sSmsContent = REPLACE(REPLACE(@sSmsContent, '<OptionalVIP>', ''), '</OptionalVIP>', '');
                                                    SET @sSmsContent = dbo.fnReplaceTagString(dbo.fnReplaceTagString(@sSmsContent,
                                                                                                        '<OptionalVIP>',
                                                                                                        ''),
                                                                                              '</OptionalVIP>', '');
                                                END;
					
                                        END;
                                    ELSE
                                        BEGIN
                                            IF CHARINDEX('<OptionalNormal>', @sSmsContent) > 0
                                                BEGIN
                                                    SET @sSmsContent = STUFF(@sSmsContent,
                                                                             CHARINDEX('<OptionalVIP>', @sSmsContent),
                                                                             CHARINDEX('</OptionalVIP>', @sSmsContent)
                                                                             - CHARINDEX('<OptionalVIP>', @sSmsContent)
                                                                             + LEN('</OptionalVIP>'), '');
							--SET @sSmsContent = REPLACE(REPLACE(@sSmsContent, '<OptionalNormal>', ''), '</OptionalNormal>', '');
                                                    SET @sSmsContent = dbo.fnReplaceTagString(dbo.fnReplaceTagString(@sSmsContent,
                                                                                                        '<OptionalNormal>',
                                                                                                        ''),
                                                                                              '</OptionalNormal>', '');
                                                END;
                                        END;
--				END
				--SET @sSmsContent = REPLACE(@sSmsContent, '<wBDStaffName>', ISNULL(@sBDStaff, ''))
				--SET @sSmsContent = REPLACE(@sSmsContent, '<wBDStaffTel>', ISNULL(@sBDTel, ''))
                                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wBDStaffName>',
                                                                              ISNULL(@sBDStaff, ''));
                                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wBDStaffTel>',
                                                                              ISNULL(@sBDTel, ''));
				
                /* Stop at 2015-02-13, requested by Luis
				-- INSERT eSMS
				EXEC dbo.spaGetRowID @pCompNo, 'eSMS', 0, @sSMSRID OUTPUT
				INSERT INTO
					eSMS(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt)
				VALUES
					(@sSMSRID, @pCompNo, CONCAT(@pCompNo, '00000001'), @sDate, @sNow, @sShift, @pAgentCodeIn, @sSmsContent, @sNow, 'SMS_BONUSGIFT', @sAgentLineGrp, 'Q', 0, @sNow, @sAgentCodeIn, 1, 'N', @sBatchNo, 0, NULL, @sNow)
			  
				-- INSERT eSMSMessage
				EXEC dbo.spaGetRowID @pCompNo, 'eSMSMessage', 0, @sSMSMessageRID OUTPUT
				INSERT INTO 
					eSMSMessage(RowID, wRefRowID, wLang, wMessage)
				VALUES
				   (@sSMSMessageRID, @sSMSRID, @sWrittenLang, @sSmsContent)
				  
				-- INSERT eSMSDtl
				EXEC dbo.spaGetRowID @pCompNo, 'eSMSDtl', 0, @sSMSDtlRID OUTPUT
				INSERT INTO
					eSMSDtl(RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang, wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS)
				VALUES
					(@sSMSDtlRID, @sSMSRID, @sAgentCodeIn, @sAgentTel, @sNow, 'O', NULL, NULL, NULL, @sWrittenLang, NULL, NULL, NULL, NULL, 'Y')

				--SMS
				SET @sPostData = CONCAT('type=1&returnMode=1&username=', @sSMSID, '&password=', @sSMSPWD, '&FromSQL=1&company=3&number=', dbo.fnFormatTelSMS(@sAgentTel), '&content=', @sSmsContent ,'&roomId=',@sRoomID);
				EXEC [spa].[WriteApiLog]
					@pCompNo = @pCompNo,
					@pApiName = 'sms',
					@pQueryStr = 'http://202.175.81.208:28083/ssms/send',
					@pPostData = @sPostData,
					@pTranType = 'O',
					@pSrc = 'Rollex',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @sSMSDtlRID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = '',
					@pRtnCode = @sAPILogRtnCode OUTPUT,
					@pErrMsg = @sAPILogErrMsg OUTPUT
				*/
				-- SMS to BD, no tel, assume this is stopped 
                /*
				IF ISNULL(@sBDStaff, '') != '' BEGIN
					SET @sPostData = CONCAT('FromSQL=1&messageType=BonusGift&&senderName=System&system=Rollex&message=', @sSmsContent);
					EXEC [spa].[WriteApiLog]
						@pCompNo = @pCompNo,
						@pApiName = N'sms_internal',
						@pQueryStr = @sURLSMSInternal,
						@pPostData = @sPostData,
						@pTranType = 'O',
						@pSrc = 'Rollex',
						@pResponse = N'',
						@pFailCnt = 0,
						@pReferRID = NULL,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @sAPILogRtnCode OUTPUT,
						@pErrMsg = @sAPILogErrMsg OUTPUT
				END
                */
                                END;
                        END;

		-- Email BD --
                    IF ISNULL(@sMessage, '') != ''
                        BEGIN
                            BEGIN TRY
                                IF @sRecipients != ''
                                    BEGIN
                                        EXEC [spa].[WriteErrorLog] @pMainCompNo = @pCompNo, @pCompNo = @pCompNo,
                                            @pLogCode = N'MAIL', @pLogInfo = @sSmsContent;
					--Request By  Macro To Remove @sMessage 
					--DECLARE @Tmpbody NVARCHAR(4000) = @sSmsContent + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + @sMessage;
                                        DECLARE @Tmpbody NVARCHAR(4000) = @sSmsContent;
                                        --EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
                                        --    @subject = @sSubject, @body = @Tmpbody, @body_format = 'TEXT';
                                    END;
                            END TRY
                            BEGIN CATCH
                            END CATCH;
                        END;
	/* V4 Skip this part
	-------------------------------------------------------------------------------------------------------------------------------------------
	-- LOOP for 80% rolling to next level agent
	-------------------------------------------------------------------------------------------------------------------------------------------
		PRINT '--- start curNearlyUp ------------------------------------';
		DECLARE curNearlyUp CURSOR FORWARD_ONLY FOR		
			SELECT
				ws.wAgentCodeIn, ws.wAgentCode, a.wCName + CASE a.wSex WHEN 'M' THEN '先生' WHEN 'F' THEN '女仕' ELSE '' END,
				ws.wAccountType, wAccountTypeFmCName = luFm.wTitle, wAccountTypeToCName = luTo.wTitle, ws.wRolling, a.wTelSMS
			FROM
        		#sWorkingSet ws
			INNER JOIN
				mAgent a ON ws.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
        		mLookup luFm ON ws.wAccountType = luFm.wCode AND luFm.wType = 'AGENT_ACCT_TYPE'
			LEFT JOIN
        		mLookup luTo ON CAST((ws.wAccountType + 1) AS VARCHAR(10)) = luTo.wCode AND luTo.wType = 'AGENT_ACCT_TYPE'
			WHERE
        		ws.wNearlyNextAccountTypeUp > 0
			ORDER BY 
        		ws.wAgentCode

		OPEN curNearlyUp
		FETCH NEXT FROM curNearlyUp INTO @sAgentCodeIn, @sAgentCode, @sAgentCName, @sAccountTypeFm, @sAccountTypeFmCName, @sNextAccountTypeName, @sRolling, @sAgentTel
		WHILE (@@FETCH_STATUS = 0) BEGIN
			-- 升下一級所需Rolling & 下一級的名稱
			SELECT @sNextRolling = wAmount FROM @sAccountTypeReq WHERE wAccountType = CAST(CAST(@sAccountTypeFm AS INT) + 1 AS VARCHAR(50))
			SELECT @sNextAccountTypeName = wTitle FROM mLookup WHERE wCode = CAST(CAST(@sAccountTypeTo AS INT) + 1 AS VARCHAR(50)) AND wType = 'AGENT_ACCT_TYPE'

    		-- 個ORDER BY 係用來當無個戶口既language 設定時, 用default, 即 HKG
    		SELECT 
        		@sSMSTemplate = wMessage FROM mSMSLanguage l
			WHERE
        		wItemCode = CONCAT('SMS_AccountTypeNearlyUp', CASE WHEN @sAccountTypeTo <= 2 THEN 'GOLDEN' ELSE '' END)
			AND
        		l.wLangCode IN (@sWrittenLang,'HKG')
			ORDER BY
        		CASE WHEN @sWrittenLang = 'HKG' THEN 0 ELSE 1 END

			SET @sSmsContent = @sSMSTemplate;
			SET @sSmsContent = REPLACE(@sSmsContent, '<CompanyGroup>', ISNULL(@sCompanyGroup, 'NULL'))
    		SET @sSmsContent = REPLACE(@sSmsContent, '<wAgentCName>', ISNULL(@sAgentCName, 'NULL'))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wAgentCode>', ISNULL(@sAgentCode, 'NULL'))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wNextRolling>', dbo.FormatNumber(@sNextRolling / @s10k, DEFAULT, 0))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wRolling>', dbo.FormatNumber(@sRolling / @s10k, DEFAULT, 0))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wRollingLeft>', dbo.FormatNumber((@sNextRolling - @sRolling) / @s10k, DEFAULT, 0))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeName>', ISNULL(@sAccountTypeToCName, 'NULL'))       
			SET @sSmsContent = REPLACE(@sSmsContent, '<wNextAccountTypeName>', ISNULL(@sNextAccountTypeName, 'NULL'))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeFm>', ISNULL(@sAccountTypeFmCName, 'NULL'))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeTo>', ISNULL(@sAccountTypeToCName, 'NULL'))
			SET @sSmsContent = REPLACE(@sSmsContent, '<wToday>', LEFT(CONVERT(VARCHAR, @sNow, 120), 10))

			PRINT CONCAT('SMS_AccountTypeNearlyUp: ', @sSMSContent);

			FETCH NEXT FROM curNearlyUp INTO @sAgentCodeIn, @sAgentCode, @sAgentCName, @sAccountTypeFm, @sAccountTypeFmCName, @sNextAccountTypeName, @sRolling, @sAgentTel
		END
    
		CLOSE curNearlyUp
		DEALLOCATE curNearlyUp
			*/
                END;


	-------------------------------------------------------------------------------------------------------------------------------------------
	-- INSERT eAgentAccountTypeTran
	-------------------------------------------------------------------------------------------------------------------------------------------
	-- UPGRADE
            INSERT  INTO eAgentAccountTypeTran
                    ( wBatchNo,
                      wDate,
                      wAgentCodeIn,
                      wAccountTypeFm,
                      wAccountTypeTo,
                      wStatus,
                      wUpdBy,
                      wUpdDt,
                      wValidDate,
                      wRolling,
                      wCompNo
                    )
                    SELECT  @sBatchNo,
                            CONVERT(DATE, @sNow),
                            ws.wAgentCodeIn,
                            ws.wAccountType,
                            ws.wExpectHigestAccountType,
                            N'U',
                            0,
                            @sNow,
                            ws.wExpectHighestValidDate,
                            ws.wRolling,
                            @pCompNo
                    FROM    #sWorkingSet ws
                    WHERE   ws.wExpectHigestAccountType > wAccountType;
        
	-- LEVEL AND EXTENT, 基本不用Extent
            INSERT  INTO eAgentAccountTypeTran
                    ( wBatchNo,
                      wDate,
                      wAgentCodeIn,
                      wAccountTypeFm,
                      wAccountTypeTo,
                      wStatus,
                      wUpdBy,
                      wUpdDt,
                      wValidDate,
                      wRolling,
                      wCompNo
                    )
                    SELECT  @sBatchNo,
                            CONVERT(DATE, @sNow),
                            ws.wAgentCodeIn,
                            ws.wAccountType,
                            ws.wExpectHigestAccountType,
                            N'E',
                            0,
                            @sNow,
                            ws.wExpectHighestValidDate,
                            ws.wRolling,
                            @pCompNo
                    FROM    #sWorkingSet ws
                    WHERE   ws.wExpectAccountType = wAccountType
                            AND wValidDate < @sValidDate
                            AND ( ws.wExpectHigestAccountType != 1
                                  AND wAccountType != 1
                                );

	-- DOWNGRADE
            INSERT  INTO eAgentAccountTypeTran
                    ( wBatchNo,
                      wDate,
                      wAgentCodeIn,
                      wAccountTypeFm,
                      wAccountTypeTo,
                      wStatus,
                      wUpdBy,
                      wUpdDt,
                      wValidDate,
                      wRolling,
                      wCompNo
                    )
                    SELECT  @sBatchNo,
                            CONVERT(DATE, @sNow),
                            ws.wAgentCodeIn,
                            ws.wAccountType,
                            wAccountTypeTo = wExpectHigestAccountType,
                            N'D',
                            0,
                            @sNow,
                            wValidDate = ws.wExpectHighestValidDate,
                            ws.wRolling,
                            @pCompNo
                    FROM    #sWorkingSet ws
                    WHERE   ws.wExpectHigestAccountType < wAccountType
                            AND wValidDate <= @sNow;

	-- SELECT * FROM eAgentAccountTypeTran WHERE wBatchNo = @sBatchNo
	
    -- UPDATE mAgent
            UPDATE  a
            SET     wAccountType = att.wAccountTypeTo
            FROM    mAgent a
                    INNER JOIN eAgentAccountTypeTran att ON a.wAgentCodeIn = att.wAgentCodeIn
            WHERE   att.wBatchNo = @sBatchNo
                    AND a.wAccountType != att.wAccountTypeTo;
    

		---Sync data to CRM API----------------------------------------------------------------------------------
	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/				
            DECLARE @dSyncCRMUrl NVARCHAR(3000);
            DECLARE @dSync_Url NVARCHAR(3000);		
            DECLARE @dSyncRefRowID BIGINT;
            DECLARE @dErrCode INT;
            DECLARE @dErrMsg NVARCHAR(200);
            DECLARE @dCRMLicKey AS VARCHAR(40) = '',
                @dApiName AS VARCHAR(50) = '',
                @dDataXml AS XML,
                @dDataStr AS NVARCHAR(MAX) = '',
                @dSyncAgentCodeIn AS VARCHAR(14),
                @dOldStatus AS CHAR(1),
                @dNewStatus AS CHAR(1),
                @dShareHolderId AS VARCHAR(14);
					
            SET @dSyncCRMUrl = NULL;
            SET @dErrCode = 0;
            SET @dErrMsg = '';				
            SET @dCRMLicKey = NULL;
            SELECT TOP 1
                    @dSyncCRMUrl = wValue
            FROM    dbo.mSysTable
            WHERE   wItemCode = 'SYNC_CRM_URL';
            SELECT TOP 1
                    @dCRMLicKey = wValue
            FROM    dbo.mSysTable
            WHERE   wItemCode = 'SYNC_CRM_KEY';
	-------------------------------------------------------------------------------------------------------------------------------------------
	-- Looping Confirmed Up / Down Account Type Agents
	-- For Log & SMS
	-------------------------------------------------------------------------------------------------------------------------------------------
	
            DECLARE curAgentAccountTypeTran CURSOR LOCAL FORWARD_ONLY
            FOR
                SELECT  att.RowID,
                        att.wAgentCodeIn,
                        a.wAgentCode,
                        att.wAccountTypeFm,
                        att.wAccountTypeTo,
                        wAccountTypeFmCName = luFm.wTitle,
                        wAccountTypeToCName = luTo.wTitle,
                        att.wStatus,
                        att.wRolling,
                        a.wWrittenLang,
                        wAgentCName = CONCAT(a.wCName, CASE a.wSex
                                                         WHEN 'M' THEN N'先生'
                                                         WHEN 'F' THEN N'女仕'
                                                         ELSE N''
                                                       END),
                        a.wLineGrp,
                        a.wTelSMS,
                        bd.wBDStaff,
                        bd.wBDTel,
                        att.wUpdDt
                FROM    eAgentAccountTypeTran att
                        INNER JOIN mAgent a ON att.wAgentCodeIn = a.wAgentCodeIn
                        LEFT JOIN mLookUp luFm ON att.wAccountTypeFm = luFm.wCode
                                                  AND luFm.wType = 'AGENT_ACCT_TYPE'
                        LEFT JOIN mLookUp luTo ON att.wAccountTypeTo = luTo.wCode
                                                  AND luTo.wType = 'AGENT_ACCT_TYPE'
                        LEFT JOIN #sBDStaff bd ON att.wAgentCodeIn = bd.wAgentCodeIn
                WHERE   att.wStatus IN ( 'U', 'D' )
                        AND att.wBatchNo = @sBatchNo
                        AND a.wAgentLevel >= 3
                        AND a.wIsShareGrp != 'Y'
                ORDER BY att.wStatus,
                        att.wAgentCodeIn,
                        att.wAccountTypeTo;

            OPEN curAgentAccountTypeTran;
            FETCH NEXT FROM curAgentAccountTypeTran INTO @sAgentAcountTypeTranRID, @sAgentCodeIn, @sAgentCode,
                @sAccountTypeFm, @sAccountTypeTo, @sAccountTypeFmCName, @sAccountTypeToCName, @sStatus, @sRolling,
                @sWrittenLang, @sAgentCName, @sAgentLineGrp, @sAgentTel, @sBDStaff, @sBDTel, @sUpdDt;
            WHILE ( @@FETCH_STATUS = 0 )
                BEGIN
                    IF CHARINDEX(@sWrittenLang, ',') > 0
                        BEGIN
                            SELECT TOP 1
                                    @sWrittenLang = item
                            FROM    dbo.fnSplit(@sWrittenLang, 1);
                        END;
                    SET @sWrittenLang = ISNULL(@sWrittenLang, 'HKG');

		-- TEMP USE HKG all the time
                    SET @sWrittenLang = 'HKG';
        
    	--PRINT CONCAT(@sAgentCode, ', ', @sAccountTypeFm, ', ', @sAccountTypeTo, ',', @sWrittenLang)
    	-- 個ORDER BY 係用來當無個戶口既language 設定時, 用default, 即 HKG
                    SELECT  @sSMSTemplate = wMessage
                    FROM    mSMSLanguage l
                    WHERE   wItemCode = CASE WHEN @sStatus = 'U'
                                             THEN 'SMS_AccountTypeUp' + CASE WHEN @sAccountTypeTo <= 2 THEN 'GOLDEN'
                                                                             ELSE ''
                                                                        END
                                             ELSE 'SMS_AccountTypeDown'
                                        END
                            AND l.wLangCode IN ( @sWrittenLang, 'HKG' )
                    ORDER BY CASE WHEN @sWrittenLang = 'HKG' THEN 0
                                  ELSE 1
                             END;
            
        -- 升下一級所需Rolling & 下一級的名稱
                    SELECT  @sNextRolling = wAmount
                    FROM    @sAccountTypeReq
                    WHERE   wAccountType = CAST(CAST(@sAccountTypeTo AS INT) + 1 AS VARCHAR(50));
                    SELECT  @sNextAccountTypeName = wTitle
                    FROM    mLookUp
                    WHERE   wCode = CAST(CAST(@sAccountTypeTo AS INT) + 1 AS VARCHAR(50))
                            AND wType = 'AGENT_ACCT_TYPE';

		--PRINT CONCAT('wCName: ', @sAgentCName);
                    DECLARE @sSMSTrace AS NVARCHAR(MAX);

                    SET @sSmsContent = @sSMSTemplate;
		--SET @sSmsContent = REPLACE(@sSmsContent, '<CompanyGroup>', ISNULL(@sCompanyGroup, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wAgentCName>', ISNULL(@sAgentCName, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wAgentCode>', ISNULL(@sAgentCode, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wNextRolling>', dbo.fnFormatNumberToWording(@sNextRolling, @sWrittenLang))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wRolling>', dbo.fnFormatNumberToWording(@sRolling, @sWrittenLang))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wRollingLeft>', dbo.fnFormatNumberToWording((@sNextRolling - @sRolling), @sWrittenLang))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeName>', ISNULL(@sAccountTypeToCName, 'NULL'))       
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wNextAccountTypeName>', ISNULL(@sNextAccountTypeName, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeFm>', ISNULL(@sAccountTypeFmCName, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wAccountTypeTo>', ISNULL(@sAccountTypeToCName, 'NULL'))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wToday>', LEFT(CONVERT(VARCHAR, @sNow, 120), 10))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wBDStaffName>', ISNULL(@sBDStaff, ''))
		--SET @sSmsContent = REPLACE(@sSmsContent, '<wBDStaffTel>', ISNULL(@sBDTel, ''))

                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<CompanyGroup>',
                                                              ISNULL(@sCompanyGroup, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAgentCName>',
                                                              ISNULL(@sAgentCName, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAgentCode>', ISNULL(@sAgentCode, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wNextRolling>',
                                                              dbo.fnFormatNumberToWording(@sNextRolling, @sWrittenLang));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wRolling>',
                                                              dbo.fnFormatNumberToWording(@sRolling, @sWrittenLang));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wRollingLeft>',
                                                              dbo.fnFormatNumberToWording(( @sNextRolling - @sRolling ),
                                                                                          @sWrittenLang));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAccountTypeName>',
                                                              ISNULL(@sAccountTypeToCName, 'NULL'));       
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wNextAccountTypeName>',
                                                              ISNULL(@sNextAccountTypeName, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAccountTypeFm>',
                                                              ISNULL(@sAccountTypeFmCName, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wAccountTypeTo>',
                                                              ISNULL(@sAccountTypeToCName, 'NULL'));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wToday>',
                                                              LEFT(CONVERT(VARCHAR, @sNow, 120), 10));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wBDStaffName>', ISNULL(@sBDStaff, ''));
                    SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, '<wBDStaffTel>', ISNULL(@sBDTel, ''));

                    SET @sSMSTrace = @sSmsContent;

		--PRINT @sSmsContent;
                    IF @sAccountTypeTo >= 3
                        BEGIN
                            IF ISNULL(@sBDStaff, '') = ''
                                BEGIN
                                    IF CHARINDEX('<OptionalHasBD>', @sSmsContent) > 0
                                        SET @sSmsContent = STUFF(@sSmsContent,
                                                                 CHARINDEX('<OptionalHasBD>', @sSmsContent),
                                                                 CHARINDEX('</OptionalHasBD>', @sSmsContent)
                                                                 - CHARINDEX('<OptionalHasBD>', @sSmsContent)
                                                                 + LEN('</OptionalHasBD>'), '');
                                    IF CHARINDEX('<OptionalNoBD>', @sSmsContent) > 0				
					--SET @sSmsContent = REPLACE(REPLACE(@sSmsContent, '<OptionalNoBD>', ''), '</OptionalNoBD>', '');
                                        SET @sSmsContent = dbo.fnReplaceTagString(dbo.fnReplaceTagString(@sSmsContent,
                                                                                                        '<OptionalNoBD>',
                                                                                                        ''),
                                                                                  '</OptionalNoBD>', '');
                                END;
                            ELSE
                                BEGIN
                                    IF CHARINDEX('<OptionalNoBD>', @sSmsContent) > 0
                                        SET @sSmsContent = STUFF(@sSmsContent, CHARINDEX('<OptionalNoBD>', @sSmsContent),
                                                                 CHARINDEX('</OptionalNoBD>', @sSmsContent)
                                                                 - CHARINDEX('<OptionalNoBD>', @sSmsContent)
                                                                 + LEN('</OptioalNoBD>'), '');
                                    IF CHARINDEX('<OptionalHasBD>', @sSmsContent) > 0
					--SET @sSmsContent = REPLACE(REPLACE(@sSmsContent, '<OptionalHasBD>', ''), '</OptionalHasBD>', '');
                                        SET @sSmsContent = dbo.fnReplaceTagString(dbo.fnReplaceTagString(@sSmsContent,
                                                                                                        '<OptionalHasBD>',
                                                                                                        ''),
                                                                                  '</OptionalHasBD>', '');
                                END;
                        END;
		
                    IF CHARINDEX('<OptionalNextRolling>', @sSmsContent) > 0
                        BEGIN
                            IF @sAccountTypeTo = 7
                                BEGIN
                                    SET @sSmsContent = STUFF(@sSmsContent,
                                                             CHARINDEX('<OptionalNextRolling>', @sSmsContent),
                                                             CHARINDEX('</OptionalNextRolling>', @sSmsContent)
                                                             - CHARINDEX('<OptionalNextRolling>', @sSmsContent)
                                                             + LEN('</OptionalNextRolling>'), '');
                                END;
                            ELSE
                                BEGIN
				--SET @sSmsContent = REPLACE(REPLACE(@sSmsContent, '<OptionalNextRolling>', ''), '</OptionalNextRolling>', '');
                                    SET @sSmsContent = dbo.fnReplaceTagString(dbo.fnReplaceTagString(@sSmsContent,
                                                                                                     '<OptionalNextRolling>',
                                                                                                     ''),
                                                                              '</OptionalNextRolling>', '');
                                END;
                        END;
		
        -- 至尊, 沒有上一級
                    IF @sNextAccountTypeName IS NULL
                        AND LEN(@sSmsContent) > 0
                        BEGIN
                            SET @sSmsContent = LEFT(@sSmsContent,
                                                    LEN(@sSmsContent) - CHARINDEX(CHAR(10) + CHAR(13),
                                                                                  REVERSE(@sSmsContent)));
                            PRINT '@sNextAccountTypeName IS NULL';
                        END;

		-- Dun know why, need to trace here ------------------------------------
		/*
		IF CHARINDEX(N'>很榮幸', @sSmsContent) > 0 BEGIN
			--SET @sSmsContent = REPLACE(@sSmsContent, N'>很榮幸', N'很榮幸');
			SET @sSmsContent = dbo.fnReplaceTagString(@sSmsContent, N'>很榮幸', N'很榮幸');

			-- EMAIL myself
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients='jay@alliance.hk',
				@subject = N'Rollex 系統訊息: 會員升降級 trace',
				@body = @sSMSTrace,
				@body_format = 'TEXT';
		END
		*/
		------------------------------------------------------------------------
        
                    IF @sStatus = 'U'
                        BEGIN -- Asking from Luis, skip Downgrade SMS
			-- INSERT eSMS
                            EXEC dbo.spaGetRowID @pCompNo, 'eSMS', 0, @sSMSRID OUTPUT;
                            INSERT  INTO eSMS
                                    ( RowID,
                                      wCompNo,
                                      wCageCodeIn,
                                      wDate,
                                      wCurDateTime,
                                      wShift,
                                      wSendGrp,
                                      wMessage,
                                      wSendDateTime,
                                      wType,
                                      wLineGrp,
                                      wStatus,
                                      wUpdBy,
                                      wUpdDt,
                                      wRelatedAgentCodeIn,
                                      wRoomId,
                                      wIsSentUpLvl,
                                      wBatchNo,
                                      wAgentLevel,
                                      wReferRid,
                                      wActionDt
                                    )
                            VALUES  ( @sSMSRID,
                                      @pCompNo,
                                      CONCAT(@pCompNo, '00000001'),
                                      @sDate,
                                      @sNow,
                                      @sShift,
                                      @sAgentCodeIn,
                                      @sSmsContent,
                                      @sNow,
                                      N'SMS_ACCOUNTTYPE',
                                      @sAgentLineGrp,
                                      'Q',
                                      0,
                                      @sNow,
                                      @sAgentCodeIn,
                                      1,
                                      'N',
                                      @sBatchNo,
                                      0,
                                      NULL,
                                      @sNow
                                    );
		  
			-- INSERT eSMSMessage
                            EXEC dbo.spaGetRowID @pCompNo, 'eSMSMessage', 0, @sSMSMessageRID OUTPUT;
                            INSERT  INTO eSMSMessage
                                    ( RowID,
                                      wRefRowID,
                                      wLang,
                                      wMessage
                                    )
                            VALUES  ( @sSMSMessageRID,
                                      @sSMSRID,
                                      @sWrittenLang,
                                      @sSmsContent
                                    );
			  
			-- INSERT eSMSDtl
                            EXEC dbo.spaGetRowID @pCompNo, 'eSMSDtl', 0, @sSMSDtlRID OUTPUT;
                            INSERT  INTO eSMSDtl
                                    ( RowID,
                                      wRefRowID,
                                      wAgentCodeIn,
                                      wTel,
                                      wSendDateTime,
                                      wStatus,
                                      wTranID,
                                      wReportDateTime,
                                      wDoneDateTime,
                                      wLang,
                                      wSeqNo,
                                      wAppsID,
                                      wAppsStatus,
                                      wAppReadStatus,
                                      wSendSMS
                                    )
                            VALUES  ( @sSMSDtlRID,
                                      @sSMSRID,
                                      @sAgentCodeIn,
                                      dbo.fnFormatTelSMS(@sAgentTel),
                                      @sNow,
                                      N'O',
                                      NULL,
                                      NULL,
                                      NULL,
                                      @sWrittenLang,
                                      NULL,
                                      NULL,
                                      NULL,
                                      NULL,
                                      'Y'
                                    );
			  
			--SMS
                            SET @sPostData = CONCAT('type=1&returnMode=1&username=', @sSMSID, '&password=', @sSMSPWD,
                                                    '&FromSQL=1&company=3&number=', dbo.fnFormatTelSMS(@sAgentTel),
                                                    '&content=', @sSmsContent, '&roomId=', @sRoomId);
                            EXEC [spa].[WriteApiLog] @pCompNo = @pCompNo, @pApiName = N'sms', @pQueryStr = @sSMSURL,
                                @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'Rollex', @pResponse = N'',
                                @pFailCnt = 0, @pReferRID = @sSMSDtlRID, @pStatus = 'O', @pActionDt = NULL, @pType = '',
                                @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                        END;
        
        -- Email BD --
                    EXEC [spa].[WriteErrorLog] @pMainCompNo = @pCompNo, @pCompNo = @pCompNo, @pLogCode = N'MAIL',
                        @pLogInfo = @sSmsContent;
                    SET @sSubject = CONCAT(N'Rollex 系統訊息: 會員升降級 (', @sAgentCode, N' 由 ', @sAccountTypeFmCName, N' 變為 ',
                                           @sAccountTypeToCName, ')');
                    --EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients, @subject = @sSubject,
                    --    @body = @sSmsContent, @body_format = 'TEXT';
              
		-- BTM Card
                    SET @sPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&agent_code_id=',
                                            @sAgentCodeIn, '&agent_code=', @sAgentCode, '&new_level=', @sAccountTypeTo,
                                            '&old_level=', @sAccountTypeFm);
		-- UAT &license_key=testing123456
		-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
                    EXEC [spa].[WriteApiLog] @pCompNo = @pCompNo, @pApiName = N'BTMAgentAccType',
			--UAT
			--@pQueryStr = 'http://202.175.173.218:12288/rest/agent_level_change.php',
			--LIVE
                        @pQueryStr = @sURLBTM, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'Rollex',
                        @pResponse = N'', @pFailCnt = 0, @pReferRID = @sAgentAcountTypeTranRID, @pStatus = 'O',
                        @pActionDt = NULL, @pType = '', @pRtnCode = @sAPILogRtnCode OUTPUT,
                        @pErrMsg = @sAPILogErrMsg OUTPUT;
            
		/* Cancel CRM2011 Old API 20160323
		-- CRM
        SET @sPostData = '';
        EXEC [spa].[WriteApiLog]
			@pCompNo = @pCompNo,
			@pApiName = N'updateAccountType',
			@pQueryStr = N'',
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'Rollex',
			@pResponse = N'',
			@pFailCnt = 0,
			@pReferRID = @sAgentAcountTypeTranRID,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = '',
			@pRtnCode = @sAPILogRtnCode OUTPUT,
			@pErrMsg = @sAPILogErrMsg OUTPUT
        */

		------------------------------------------------------------------------------------------------------------------------------------
		-- CRM 2015 AgentIDChange
                    IF @dSyncCRMUrl IS NOT NULL
                        AND @dCRMLicKey IS NOT NULL
                        BEGIN					
                            SET @dSync_Url = @dSyncCRMUrl + '/api/AgentIDChange' + '?key=' + @dCRMLicKey;	
                            SET @dApiName = 'CRM_API_' + 'AgentIDChange';
                            SET @dDataXml = ( SELECT    @sAgentCodeIn AS RollexId,
                                                        @sAccountTypeFm AS oldIdentity,
                                                        '0' AS oldIsShareHolder,
                                                        @sAccountTypeTo AS newIdentity,
                                                        '0' AS newIsShareHolder,
                                                        CONVERT(VARCHAR(19), @sUpdDt, 120) AS changeDate
                                            FOR
                                              XML PATH('magentacctupdown')
                                            );
                            IF ( @dDataXml IS NOT NULL )
                                BEGIN
                                    SET @dDataStr = dbo.fn_XmlToJson(@dDataXml);						
                                    EXEC [spa].[WriteApiLog] @pCompNo = @pCompNo, @pApiName = @dApiName,
                                        @pQueryStr = @dSync_Url, @pPostData = @dDataStr, @pTranType = 'O',
                                        @pSrc = 'MARY', @pResponse = '', @pFailCnt = 0,
                                        @pReferRID = @sAgentAcountTypeTranRID, @pStatus = 'O', @pActionDt = NULL,
                                        @pType = 'SYNC', @pRtnCode = @dErrCode OUTPUT, @pErrMsg = @dErrMsg OUTPUT;					
                                END;
                        END;
		-----------------------------------------------------------------------------------------------------------------------------
		/* Test sms message by email
		EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients='jay@alliance.hk',
			@subject = 'AccountTypeUpDown',
			@body = @sSmsContent,
			@body_format = 'TEXT';
        */

                    FETCH NEXT FROM curAgentAccountTypeTran INTO @sAgentAcountTypeTranRID, @sAgentCodeIn, @sAgentCode,
                        @sAccountTypeFm, @sAccountTypeTo, @sAccountTypeFmCName, @sAccountTypeToCName, @sStatus,
                        @sRolling, @sWrittenLang, @sAgentCName, @sAgentLineGrp, @sAgentTel, @sBDStaff, @sBDTel, @sUpdDt;
                END;
    
            CLOSE curAgentAccountTypeTran;
            DEALLOCATE curAgentAccountTypeTran;

            SET @pRtnCode = 0;
            SET @pErrMessage = '';
            COMMIT;
        END TRY
        BEGIN CATCH
            DECLARE @error INT,
                @message NVARCHAR(4000),
                @xstate INT;
            SELECT  @error = ERROR_NUMBER(),
                    @message = ERROR_MESSAGE(),
                    @xstate = XACT_STATE();
            SELECT  error = @error,
                    message = @message,
                    xState = @xstate,
                    errorLine = ERROR_LINE(),
                    agentTel = @sAgentTel;
    
            SET @pRtnCode = 1001;
            SET @pErrMessage = CONCAT(@error, @message, @sAgentTel);
            ROLLBACK;
 /*       
		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
        		ROLLBACK TRANSACTION chipMovement;
            END
           	RAISERROR (@message, 11, 1);
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc VARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @pRtnCode = -1
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
*/
        END CATCH;
	-- Remove Job
        DECLARE @sJobName AS NVARCHAR(4000) = '';
        DECLARE curJobName CURSOR FORWARD_ONLY
        FOR
            SELECT  name
            FROM    msdb.dbo.sysjobs
            WHERE   name LIKE 'DailyAgentAccountTypeUpDown%'
                    AND DATEADD(HOUR, 3, date_created) < GETDATE();
        OPEN curJobName;
        FETCH NEXT FROM curJobName INTO @sJobName;
        WHILE ( @@FETCH_STATUS = 0 )
            BEGIN
                EXEC msdb.dbo.sp_delete_job @job_name = @sJobName;
                FETCH NEXT FROM curJobName INTO @sJobName;
            END;
    
        CLOSE curJobName;
        DEALLOCATE curJobName;

	-- Remove Temp Table
        IF OBJECT_ID('tempdb..#sWorkingSet') IS NOT NULL
            DROP TABLE #sWorkingSet;
        IF OBJECT_ID('tempdb..#sFilterSubAgent') IS NOT NULL
            DROP TABLE #sFilterSubAgent;
        IF OBJECT_ID('tempdb..#sFilterAgent') IS NOT NULL
            DROP TABLE #sFilterAgent;
        IF OBJECT_ID('tempdb..#sOtherLineGrp') IS NOT NULL
            DROP TABLE #sOtherLineGrp;  
    
    END;

GO
