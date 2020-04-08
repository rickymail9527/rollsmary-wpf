SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDTeamAnalysis]

	--EXEC spq.GetMDTeamAnalysis '36000000010021','201704','',10000000010070
    @pUsrRid BIGINT = '' ,
    @pYearMth VARCHAR(6) = '' ,
    @pLineGrp NVARCHAR(10) = '' ,
    @pTeamRID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1)

	--代理組目標: 已回M總轉碼(億)-調整計算條件,計算已全部回數的M單(由讓M單所產生的轉碼)
	--玩家組目標: 總轉碼(億)-已回M轉碼(億)+現金轉碼(億)
	
	--wTotalRollingMarker				總轉碼
	--wTotalRollingReturnM				已回M轉碼
	--wTotalRollingOperate				營運轉碼
	--wTotalRollingCNY					人民幣轉碼
	--wTotalRollingCash					現金轉碼	
	--wTotalRollingRatio				轉碼倍數
	--wTotalOverSeaRolling				海外廳轉碼(億)
	--wTotalForeignTourCnt				海外點團次
	--wCurrentMonthNewAgentCnt			新開戶
	--wCurrentMonthNewAgentRolling		新開戶轉碼(億)
	--wCurrentMonthNewMarkerAgentCnt	新批M戶口
	--wRetentionRatio					回頭率
	--wBookingAgentRatio				預約戶比例 (開工戶口)
     --wRollingAgentCnt				     集團總轉碼戶口
     --wMarkerAgentCnt					總批M戶口
     --wOperateAgentCnt				     營運戶口
     --wCNYAgentCnt					     人民幣戶口
     --wAandBAgentCnt				     A+B數戶口
     --wTotalRollingTelAgentCnt		     電投戶口
     --wTotalTelebetAgentCnt			     好e投戶口
     --wTotalRolling				     集團總轉碼
     --wTotalRollingTel				     電投轉碼
     --wTotalRollingTelebet			     好e投轉碼
     --wAreaMacau					     澳門
     --wAreaPhilippines				     菲律賓
     --wAreaKorea					     韓國
     --wAreaVietnam					     越南
     --wAreaAustralia				     澳洲

	
        DECLARE @sRtn TABLE
            (
              wUsrRID BIGINT ,
              wUsrCName NVARCHAR(20) DEFAULT ( '' ) ,
              wDialCode VARCHAR(5) DEFAULT ( '' ) ,
              wTel VARCHAR(20) DEFAULT ( '' ) ,
              wRole VARCHAR(10) ,
              wTargetMeet VARCHAR(10) DEFAULT ( '' ) ,
              wTotalRollingMarker NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingReturnM NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingOperate NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingCNY NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingCash NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalOverSeaRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalForeignTourCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wCurrentMonthNewAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wCurrentMonthNewAgentRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wCurrentMonthNewMarkerAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wRetentionRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wBookingAgentRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wRollingAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wMarkerAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wOperateAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wCNYAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAandBAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingTelAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalTelebetAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingTel NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalRollingTelebet NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAreaMacau NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAreaPhilippines NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAreaKorea NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAreaVietnam NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wAreaAustralia NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingMarker NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingReturnM NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingOperate NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingCNY NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingCash NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalOverSeaRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalForeignTourCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetCurrentMonthNewAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetCurrentMonthNewAgentRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetCurrentMonthNewMarkerAgentCnt NUMERIC(22, 4)
                DEFAULT ( 0 ) ,
              wTargetRetentionRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetBookingAgentRatio NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetRollingAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetMarkerAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetOperateAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetCNYAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAandBAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingTelAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalTelebetAgentCnt NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRolling NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingTel NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetTotalRollingTelebet NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAreaMacau NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAreaPhilippines NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAreaKorea NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAreaVietnam NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTargetAreaAustralia NUMERIC(22, 4) DEFAULT ( 0 ) ,
              wTotalPositiveRollingMarkerCnt INT
            );

	--SELECT * FROM @sRtn sr

	--RETURN
	
        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sLastYearMth VARCHAR(6) ,
            @sLastDateTime DATETIME2(7) ,
            @sLastMonthStartDate DATE ,
            @sLastMonthEndDate DATE ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sTeamMemberCnt INT ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sCurYearMthFm DATETIME2 ,
            @sCurYearMthTo DATETIME2 ,
            @sGroupID NVARCHAR(100);


	--GetCurrent
        IF ( ISNULL(@pYearMth, '') = ''
             OR @pYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM')
           )
            BEGIN
                SET @sCurDateTime = dbo.fnUTC8Now();
                SET @sIsCurrent = 'Y';
                SET @sCurYearMth = FORMAT(dbo.fnUTC8Now(), 'yyyyMM');
		
                SELECT  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth) ,
                        @sCurMonthStartDate = sp.wStartDate ,
                        @sCurMonthEndDate = sp.wEndDate
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @sCurDateTime BETWEEN sp.wStartDateTime
                                          AND     sp.wEndDateTime;

            END;
        ELSE
            BEGIN
                SET @sIsCurrent = 'N';
                SET @sCurYearMth = @pYearMth;

                SELECT  @sCurDateTime = sp.wEndDateTime ,
                        @sCurMonthStartDate = sp.wStartDate ,
                        @sCurMonthEndDate = sp.wEndDate
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear + sp.wMonth = @sCurYearMth;
            END;
	
        SET @sCurYearMthFm = DATEFROMPARTS(LEFT(@sCurYearMth, 4),
                                           RIGHT(@sCurYearMth, 2), 1);
        SET @sCurYearMthTo = DATEADD(DAY, -1,
                                     DATEADD(MONTH, 1,
                                             DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                           RIGHT(@sCurYearMth,
                                                              2), 1)));
	

	--for test
	--SELECT 
	--@sCurYearMth			as sCurYearMth			
	--,@sCurDateTime			as sCurDateTime			
	--,@sCurMonthStartDate   	as sCurMonthStartDate   
	--,@sCurMonthEndDate     	as sCurMonthEndDate     
	--,@sLastYearMth			as sLastYearMth			
	--,@sLastDateTime			as sLastDateTime			
	--,@sLastMonthStartDate  	as sLastMonthStartDate  
	--,@sLastMonthEndDate    	as sLastMonthEndDate    

        IF ISNULL(@pTeamRID, '') = ''
            BEGIN
                SELECT  *
                FROM    @sRtn;
                RETURN;
            END;

        --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTeamTarget VARCHAR(1),
			@sUseArcheTeamMembers VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eTeamTarget';
	SET @sDateTime = CONCAT(@sCurYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTeamTarget OUTPUT;

	SET @sTable = 'eTeamMembers';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTeamMembers OUTPUT;

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@sCurYearMthFm, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;
						
	---------------------------------------------------------------------------------------------------------------------------------

	--當前港幣的匯率
        CREATE TABLE #sTmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');	

	---------------------------------------------------------------------------------------------------------------------------------
	--Get Target
	
        INSERT  INTO @sRtn
                ( wUsrRID ,
                  wUsrCName ,
                  wRole ,
                  wTotalRollingMarker ,
                  wTotalRollingReturnM ,
                  wTotalRollingOperate ,
                  wTotalRollingCNY ,
                  wTotalRollingCash ,
                  wTotalRollingRatio ,
                  wTotalOverSeaRolling ,
                  wTotalForeignTourCnt ,
                  wCurrentMonthNewAgentCnt ,
                  wCurrentMonthNewAgentRolling ,
                  wCurrentMonthNewMarkerAgentCnt ,
                  wRetentionRatio ,
                  wBookingAgentRatio ,
                  wRollingAgentCnt ,
                  wMarkerAgentCnt ,
                  wOperateAgentCnt ,
                  wCNYAgentCnt ,
                  wAandBAgentCnt ,
                  wTotalRollingTelAgentCnt ,
                  wTotalTelebetAgentCnt ,
                  wTotalRolling ,
                  wTotalRollingTel ,
                  wTotalRollingTelebet ,
                  wAreaMacau ,
                  wAreaPhilippines ,
                  wAreaKorea ,
                  wAreaVietnam ,
                  wAreaAustralia ,
                  wTargetTotalRollingMarker ,
                  wTargetTotalRollingReturnM ,
                  wTargetTotalRollingOperate ,
                  wTargetTotalRollingCNY ,
                  wTargetTotalRollingCash ,
                  wTargetTotalRollingRatio ,
                  wTargetTotalOverSeaRolling ,
                  wTargetTotalForeignTourCnt ,
                  wTargetCurrentMonthNewAgentCnt ,
                  wTargetCurrentMonthNewAgentRolling ,
                  wTargetCurrentMonthNewMarkerAgentCnt ,
                  wTargetRetentionRatio ,
                  wTargetBookingAgentRatio ,
                  wTargetRollingAgentCnt ,
                  wTargetMarkerAgentCnt ,
                  wTargetOperateAgentCnt ,
                  wTargetCNYAgentCnt ,
                  wTargetAandBAgentCnt ,
                  wTargetTotalRollingTelAgentCnt ,
                  wTargetTotalTelebetAgentCnt ,
                  wTargetTotalRolling ,
                  wTargetTotalRollingTel ,
                  wTargetTotalRollingTelebet ,
                  wTargetAreaMacau ,
                  wTargetAreaPhilippines ,
                  wTargetAreaKorea ,
                  wTargetAreaVietnam ,
                  wTargetAreaAustralia
                )
                SELECT  0 ,
                        N'各組員目標' ,
                        'HEADER' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0;

        WITH    cteAllTeamTarget
                  AS ( SELECT   wTotalRollingMarker = CASE WHEN ett.wType = 'TOTAL_ROLLING_MARKER'
                                                           THEN ett.wTarget
                                                           ELSE 0
                                                      END ,
                                wTotalRollingReturnM = CASE WHEN ett.wType = 'TOTAL_ROLLING_RETURNM'
                                                            THEN ett.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalRollingOperate = CASE WHEN ett.wType = 'OPERATE_ROLLING'
                                                            THEN ett.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalRollingCNY = CASE WHEN ett.wType = 'CNY_ROLLING'
                                                        THEN ett.wTarget
                                                        ELSE 0
                                                   END ,
                                wTotalRollingCash = CASE WHEN ett.wType = 'CASH_ROLLING'
                                                         THEN ett.wTarget
                                                         ELSE 0
                                                    END ,
                                wTotalRollingRatio = CASE WHEN ett.wType = 'ROLLING_MULTIPLE'
                                                          THEN ett.wTarget
                                                          ELSE 0
                                                     END ,
                                wTotalOverSeaRolling = CASE WHEN ett.wType = 'TOTAL_OVERSEA_ROLLING'
                                                            THEN ett.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalForeignTourCnt = CASE WHEN ett.wType = 'TOTAL_FOREIGN_TOUR_CNT'
                                                            THEN ett.wTarget
                                                            ELSE 0
                                                       END ,
                                wCurrentMonthNewAgentCnt = CASE
                                                              WHEN ett.wType = 'NEW_AGENT_CNT'
                                                              THEN ett.wTarget
                                                              ELSE 0
                                                           END ,
                                wCurrentMonthNewAgentRolling = CASE
                                                              WHEN ett.wType = 'NEW_AGENT_ROLLING'
                                                              THEN ett.wTarget
                                                              ELSE 0
                                                              END ,
                                wCurrentMonthNewMarkerAgentCnt = CASE
                                                              WHEN ett.wType = 'NEW_MARKER_AGENT_CNT'
                                                              THEN ett.wTarget
                                                              ELSE 0
                                                              END ,
                                wRetentionRatio = CASE WHEN ett.wType = 'RETENTION_RATIO'
                                                       THEN ett.wTarget
                                                       ELSE 0
                                                  END ,
                                wBookingAgentRatio = CASE WHEN ett.wType = 'BOOKING_AGENT_RATIO'
                                                          THEN ett.wTarget
                                                          ELSE 0
                                                     END ,
                                wRollingAgentCnt = CASE WHEN ett.wType = 'TOTAL_ROLLING_AGENT_CNT'
                                                        THEN ett.wTarget
                                                        ELSE 0
                                                   END ,
                                wMarkerAgentCnt = CASE WHEN ett.wType = 'TOTAL_MARKER_AGENT_CNT'
                                                       THEN ett.wTarget
                                                       ELSE 0
                                                  END ,
                                wOperateAgentCnt = CASE WHEN ett.wType = 'OPERATE_AGENT_CNT'
                                                        THEN ett.wTarget
                                                        ELSE 0
                                                   END ,
                                wCNYAgentCnt = CASE WHEN ett.wType = 'CNY_AGENT_CNT'
                                                    THEN ett.wTarget
                                                    ELSE 0
                                               END ,
                                wAandBAgentCnt = CASE WHEN ett.wType = 'AANDB_AGENT_CNT'
                                                      THEN ett.wTarget
                                                      ELSE 0
                                                 END ,
                                wTotalRollingTelAgentCnt = CASE
                                                              WHEN ett.wType = 'TOTAL_ROLLING_TEL_AGENT_CNT'
                                                              THEN ett.wTarget
                                                              ELSE 0
                                                           END ,
                                wTotalTelebetAgentCnt = CASE WHEN ett.wType = 'TOTAL_TELEBET_AGENT_CNT'
                                                             THEN ett.wTarget
                                                             ELSE 0
                                                        END ,
                                wTotalRolling = CASE WHEN ett.wType = 'TOTAL_ROLLING'
                                                     THEN ett.wTarget
                                                     ELSE 0
                                                END ,
                                wTotalRollingTel = CASE WHEN ett.wType = 'TOTAL_ROLLING_TEL'
                                                        THEN ett.wTarget
                                                        ELSE 0
                                                   END ,
                                wTotalRollingTelebet = CASE WHEN ett.wType = 'TOTAL_ROLLING_TELEBET'
                                                            THEN ett.wTarget
                                                            ELSE 0
                                                       END ,
                                wAreaMacau = CASE WHEN ett.wType = 'AREA_MACAU'
                                                  THEN ett.wTarget
                                                  ELSE 0
                                             END ,
                                wAreaPhilippines = CASE WHEN ett.wType = 'AREA_PHILIPPINES'
                                                        THEN ett.wTarget
                                                        ELSE 0
                                                   END ,
                                wAreaKorea = CASE WHEN ett.wType = 'AREA_KOREA'
                                                  THEN ett.wTarget
                                                  ELSE 0
                                             END ,
                                wAreaVietnam = CASE WHEN ett.wType = 'AREA_VIETNAM'
                                                    THEN ett.wTarget
                                                    ELSE 0
                                               END ,
                                wAreaAustralia = CASE WHEN ett.wType = 'AREA_AUSTRALIA'
                                                      THEN ett.wTarget
                                                      ELSE 0
                                                 END
                       FROM     dbo.eTeamTarget ett
                       WHERE    ett.wYearMth = @sCurYearMth
                                AND ett.wTeamRid = @pTeamRID
                       UNION ALL
                       SELECT   wTotalRollingMarker = CASE WHEN vtt.wType = 'TOTAL_ROLLING_MARKER'
                                                           THEN vtt.wTarget
                                                           ELSE 0
                                                      END ,
                                wTotalRollingReturnM = CASE WHEN vtt.wType = 'TOTAL_ROLLING_RETURNM'
                                                            THEN vtt.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalRollingOperate = CASE WHEN vtt.wType = 'OPERATE_ROLLING'
                                                            THEN vtt.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalRollingCNY = CASE WHEN vtt.wType = 'CNY_ROLLING'
                                                        THEN vtt.wTarget
                                                        ELSE 0
                                                   END ,
                                wTotalRollingCash = CASE WHEN vtt.wType = 'CASH_ROLLING'
                                                         THEN vtt.wTarget
                                                         ELSE 0
                                                    END ,
                                wTotalRollingRatio = CASE WHEN vtt.wType = 'ROLLING_MULTIPLE'
                                                          THEN vtt.wTarget
                                                          ELSE 0
                                                     END ,
                                wTotalOverSeaRolling = CASE WHEN vtt.wType = 'TOTAL_OVERSEA_ROLLING'
                                                            THEN vtt.wTarget
                                                            ELSE 0
                                                       END ,
                                wTotalForeignTourCnt = CASE WHEN vtt.wType = 'TOTAL_FOREIGN_TOUR_CNT'
                                                            THEN vtt.wTarget
                                                            ELSE 0
                                                       END ,
                                wCurrentMonthNewAgentCnt = CASE
                                                              WHEN vtt.wType = 'NEW_AGENT_CNT'
                                                              THEN vtt.wTarget
                                                              ELSE 0
                                                           END ,
                                wCurrentMonthNewAgentRolling = CASE
                                                              WHEN vtt.wType = 'NEW_AGENT_ROLLING'
                                                              THEN vtt.wTarget
                                                              ELSE 0
                                                              END ,
                                wCurrentMonthNewMarkerAgentCnt = CASE
                                                              WHEN vtt.wType = 'NEW_MARKER_AGENT_CNT'
                                                              THEN vtt.wTarget
                                                              ELSE 0
                                                              END ,
                                wRetentionRatio = CASE WHEN vtt.wType = 'RETENTION_RATIO'
                                                       THEN vtt.wTarget
                                                       ELSE 0
                                                  END ,
                                wBookingAgentRatio = CASE WHEN vtt.wType = 'BOOKING_AGENT_RATIO'
                                                          THEN vtt.wTarget
                                                          ELSE 0
                                                     END ,
                                wRollingAgentCnt = CASE WHEN vtt.wType = 'TOTAL_ROLLING_AGENT_CNT'
                                                        THEN vtt.wTarget
                                                        ELSE 0
                                                   END ,
                                wMarkerAgentCnt = CASE WHEN vtt.wType = 'TOTAL_MARKER_AGENT_CNT'
                                                       THEN vtt.wTarget
                                                       ELSE 0
                                                  END ,
                                wOperateAgentCnt = CASE WHEN vtt.wType = 'OPERATE_AGENT_CNT'
                                                        THEN vtt.wTarget
                                                        ELSE 0
                                                   END ,
                                wCNYAgentCnt = CASE WHEN vtt.wType = 'CNY_AGENT_CNT'
                                                    THEN vtt.wTarget
                                                    ELSE 0
                                               END ,
                                wAandBAgentCnt = CASE WHEN vtt.wType = 'AANDB_AGENT_CNT'
                                                      THEN vtt.wTarget
                                                      ELSE 0
                                                 END ,
                                wTotalRollingTelAgentCnt = CASE
                                                              WHEN vtt.wType = 'TOTAL_ROLLING_TEL_AGENT_CNT'
                                                              THEN vtt.wTarget
                                                              ELSE 0
                                                           END ,
                                wTotalTelebetAgentCnt = CASE WHEN vtt.wType = 'TOTAL_TELEBET_AGENT_CNT'
                                                             THEN vtt.wTarget
                                                             ELSE 0
                                                        END ,
                                wTotalRolling = CASE WHEN vtt.wType = 'TOTAL_ROLLING'
                                                     THEN vtt.wTarget
                                                     ELSE 0
                                                END ,
                                wTotalRollingTel = CASE WHEN vtt.wType = 'TOTAL_ROLLING_TEL'
                                                        THEN vtt.wTarget
                                                        ELSE 0
                                                   END ,
                                wTotalRollingTelebet = CASE WHEN vtt.wType = 'TOTAL_ROLLING_TELEBET'
                                                            THEN vtt.wTarget
                                                            ELSE 0
                                                       END ,
                                wAreaMacau = CASE WHEN vtt.wType = 'AREA_MACAU'
                                                  THEN vtt.wTarget
                                                  ELSE 0
                                             END ,
                                wAreaPhilippines = CASE WHEN vtt.wType = 'AREA_PHILIPPINES'
                                                        THEN vtt.wTarget
                                                        ELSE 0
                                                   END ,
                                wAreaKorea = CASE WHEN vtt.wType = 'AREA_KOREA'
                                                  THEN vtt.wTarget
                                                  ELSE 0
                                             END ,
                                wAreaVietnam = CASE WHEN vtt.wType = 'AREA_VIETNAM'
                                                    THEN vtt.wTarget
                                                    ELSE 0
                                               END ,
                                wAreaAustralia = CASE WHEN vtt.wType = 'AREA_AUSTRALIA'
                                                      THEN vtt.wTarget
                                                      ELSE 0
                                                 END
                       FROM     arch.vwTeamTarget vtt
                       WHERE    @sUseArcheTeamTarget = 'Y'
                                AND @sIsCurrent = 'N'
                                AND vtt.wYearMth = @sCurYearMth
                                AND vtt.wTeamRid = @pTeamRID
                     ),
                cteAllTeamGroup
                  AS ( SELECT   SUM(wTotalRollingMarker) AS wTotalRollingMarker ,
                                SUM(wTotalRollingReturnM) AS wTotalRollingReturnM ,
                                SUM(wTotalRollingOperate) AS wTotalRollingOperate ,
                                SUM(wTotalRollingCNY) AS wTotalRollingCNY ,
                                SUM(wTotalRollingCash) AS wTotalRollingCash ,
                                SUM(wTotalRollingRatio) AS wTotalRollingRatio ,
                                SUM(wTotalOverSeaRolling) AS wTotalOverSeaRolling ,
                                SUM(wTotalForeignTourCnt) AS wTotalForeignTourCnt ,
                                SUM(wCurrentMonthNewAgentCnt) AS wCurrentMonthNewAgentCnt ,
                                SUM(wCurrentMonthNewAgentRolling) AS wCurrentMonthNewAgentRolling ,
                                SUM(wCurrentMonthNewMarkerAgentCnt) AS wCurrentMonthNewMarkerAgentCnt ,
                                SUM(wRetentionRatio) AS wRetentionRatio ,
                                SUM(wBookingAgentRatio) AS wBookingAgentRatio ,
                                SUM(wRollingAgentCnt) AS wRollingAgentCnt ,
                                SUM(wMarkerAgentCnt) AS wMarkerAgentCnt ,
                                SUM(wOperateAgentCnt) AS wOperateAgentCnt ,
                                SUM(wCNYAgentCnt) AS wCNYAgentCnt ,
                                SUM(wAandBAgentCnt) AS wAandBAgentCnt ,
                                SUM(wTotalRollingTelAgentCnt) AS wTotalRollingTelAgentCnt ,
                                SUM(wTotalTelebetAgentCnt) AS wTotalTelebetAgentCnt ,
                                SUM(wTotalRolling) AS wTotalRolling ,
                                SUM(wTotalRollingTel) AS wTotalRollingTel ,
                                SUM(wTotalRollingTelebet) AS wTotalRollingTelebet ,
                                SUM(wAreaMacau) AS wAreaMacau ,
                                SUM(wAreaPhilippines) AS wAreaPhilippines ,
                                SUM(wAreaKorea) AS wAreaKorea ,
                                SUM(wAreaVietnam) wAreaVietnam ,
                                SUM(wAreaAustralia) AS wAreaAustralia
                       FROM     cteAllTeamTarget
                     )
            UPDATE  rt
            SET     rt.wTotalRollingMarker = att.wTotalRollingMarker ,
                    rt.wTotalRollingReturnM = att.wTotalRollingReturnM ,
                    rt.wTotalRollingOperate = att.wTotalRollingOperate ,
                    rt.wTotalRollingCNY = att.wTotalRollingCNY ,
                    rt.wTotalRollingCash = att.wTotalRollingCash ,
                    rt.wTotalRollingRatio = att.wTotalRollingRatio ,
                    rt.wTotalOverSeaRolling = att.wTotalOverSeaRolling ,
                    rt.wTotalForeignTourCnt = att.wTotalForeignTourCnt ,
                    rt.wCurrentMonthNewAgentCnt = att.wCurrentMonthNewAgentCnt ,
                    rt.wCurrentMonthNewAgentRolling = att.wCurrentMonthNewAgentRolling ,
                    rt.wCurrentMonthNewMarkerAgentCnt = att.wCurrentMonthNewMarkerAgentCnt ,
                    rt.wRetentionRatio = att.wRetentionRatio ,
                    rt.wBookingAgentRatio = att.wBookingAgentRatio ,
                    rt.wRollingAgentCnt = att.wRollingAgentCnt ,
                    rt.wMarkerAgentCnt = att.wMarkerAgentCnt ,
                    rt.wOperateAgentCnt = att.wOperateAgentCnt ,
                    rt.wCNYAgentCnt = att.wCNYAgentCnt ,
                    rt.wAandBAgentCnt = att.wAandBAgentCnt ,
                    rt.wTotalRollingTelAgentCnt = att.wTotalRollingTelAgentCnt ,
                    rt.wTotalTelebetAgentCnt = att.wTotalTelebetAgentCnt ,
                    rt.wTotalRolling = att.wTotalRolling ,
                    rt.wTotalRollingTel = att.wTotalRollingTel ,
                    rt.wTotalRollingTelebet = att.wTotalRollingTelebet ,
                    rt.wAreaMacau = att.wAreaMacau ,
                    rt.wAreaPhilippines = att.wAreaPhilippines ,
                    rt.wAreaKorea = att.wAreaKorea ,
                    rt.wAreaVietnam = att.wAreaVietnam ,
                    rt.wAreaAustralia = rt.wAreaAustralia
            FROM    @sRtn rt
                    INNER JOIN cteAllTeamGroup att ON rt.wUsrRID = 0

	---------------------------------------------------------------------------------------------------------------------------------
	
        ;WITH    cteAllTeamMembers
                  AS ( SELECT   etm.wTeamRID ,
                                etm.wUsrRID ,
                                etm.wRole ,
                                etm.wStatus ,
                                etm.wOrgRID
                       FROM     dbo.eTeamMembers etm
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND etm.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND etm.wYearMth = @sCurYearMth
                                     )
                                )
                                AND etm.wStatus = 'A'
                       UNION ALL
                       SELECT   vtm.wTeamRID ,
                                vtm.wUsrRID ,
                                vtm.wRole ,
                                vtm.wStatus ,
                                vtm.wOrgRID
                       FROM     arch.vwTeamMembers vtm
                       WHERE    @sUseArcheTeamMembers = 'Y'
                                AND ( @sIsCurrent = 'N'
                                  AND vtm.wYearMth = @sCurYearMth
                                )
                                AND vtm.wStatus = 'A'
                     )
            INSERT  INTO @sRtn
                    ( wUsrRID ,
                      wUsrCName ,
                      wRole ,
                      wDialCode ,
                      wTel
                    )
                    SELECT  etm.wUsrRID ,
                            ISNULL(mu.wCName, '') ,
                            etm.wRole ,
                            ISNULL(mu.wPrivateTelCountryCode, '') ,
                            ISNULL(mu.wPrivateTel, '')
                    FROM    cteAllTeamMembers etm
                            LEFT JOIN dbo.mUsr mu ON etm.wUsrRID = mu.RowID
                    WHERE   etm.wTeamRID = @pTeamRID
                            AND etm.wRole = 'MEMBER'
                            AND mu.wStatus = 'ACTIVE';
	
        SELECT  @sGroupID = wGroupID
        FROM    dbo.mTeam mt
        WHERE   mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN ''
                                   ELSE @pYearMth
                              END
                AND mt.wOrgRID = @pTeamRID;

	---------------------------------------------------------------------------------------------------------------------------------

        SELECT  @sTeamMemberCnt = COUNT(*)
        FROM    @sRtn
        WHERE   wUsrRID != 0;
        WITH    cteTarget
                  AS ( SELECT   wTotalRollingMarker ,
                                wTotalRollingReturnM ,
                                wTotalRollingOperate ,
                                wTotalRollingCNY ,
                                wTotalRollingCash ,
                                wTotalRollingRatio ,
                                wTotalOverSeaRolling ,
                                wTotalForeignTourCnt ,
                                wCurrentMonthNewAgentCnt ,
                                wCurrentMonthNewAgentRolling ,
                                wCurrentMonthNewMarkerAgentCnt ,
                                wRetentionRatio ,
                                wBookingAgentRatio ,
                                wRollingAgentCnt ,
                                wMarkerAgentCnt ,
                                wOperateAgentCnt ,
                                wCNYAgentCnt ,
                                wAandBAgentCnt ,
                                wTotalRollingTelAgentCnt ,
                                wTotalTelebetAgentCnt ,
                                wTotalRolling ,
                                wTotalRollingTel ,
                                wTotalRollingTelebet ,
                                wAreaMacau ,
                                wAreaPhilippines ,
                                wAreaKorea ,
                                wAreaVietnam ,
                                wAreaAustralia
                       FROM     @sRtn sr
                       WHERE    sr.wUsrRID = 0
                     )
            UPDATE  rt
            SET     rt.wTargetTotalRollingMarker = ROUND(ct.wTotalRollingMarker
                                                         / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                           END, 1) ,
                    rt.wTargetTotalRollingReturnM = ROUND(ct.wTotalRollingReturnM
                                                          / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                            END, 1) ,
                    rt.wTargetTotalRollingOperate = ROUND(ct.wTotalRollingOperate
                                                          / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                            END, 1) ,
                    rt.wTargetTotalRollingCNY = ROUND(ct.wTotalRollingCNY
                                                      / CASE WHEN wUsrRID != 0
                                                             THEN @sTeamMemberCnt
                                                             ELSE 1
                                                        END, 1) ,
                    rt.wTargetTotalRollingCash = ROUND(ct.wTotalRollingCash
                                                       / CASE WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                         END, 1) ,
                    --rt.wTargetTotalRollingRatio = ROUND(ct.wTotalRollingRatio
                    --                                    / CASE
                    --                                          WHEN wUsrRID != 0
                    --                                          THEN @sTeamMemberCnt
                    --                                          ELSE 1
                    --                                      END, 1) ,
                    rt.wTargetTotalRollingRatio = ct.wTotalRollingRatio ,
                    rt.wTargetTotalOverSeaRolling = ROUND(ct.wTotalOverSeaRolling
                                                          / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                            END, 1) ,
                    rt.wTargetTotalForeignTourCnt = ROUND(ct.wTotalForeignTourCnt
                                                          / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                            END, 1) ,
                    rt.wTargetCurrentMonthNewAgentCnt = ROUND(ct.wCurrentMonthNewAgentCnt
                                                              / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                              END, 1) ,
                    rt.wTargetCurrentMonthNewAgentRolling = ROUND(ct.wCurrentMonthNewAgentRolling
                                                              / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                              END, 1) ,
                    rt.wTargetCurrentMonthNewMarkerAgentCnt = ROUND(ct.wCurrentMonthNewMarkerAgentCnt
                                                              / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                              END, 1) ,

                    --rt.wTargetRetentionRatio = ROUND(ct.wRetentionRatio
                    --                                 / CASE WHEN wUsrRID != 0
                    --                                        THEN @sTeamMemberCnt
                    --                                        ELSE 1
                    --                                   END, 1) ,
					rt.wTargetRetentionRatio = ROUND(ct.wRetentionRatio, 1),

                    --rt.wTargetBookingAgentRatio = ROUND(ct.wBookingAgentRatio
                    --                                    / CASE
                    --                                          WHEN wUsrRID != 0
                    --                                          THEN @sTeamMemberCnt
                    --                                          ELSE 1
                    --                                      END, 1) ,
                    rt.wTargetBookingAgentRatio = ROUND(ct.wBookingAgentRatio, 1) ,

                    wTargetRollingAgentCnt = ROUND(ct.wRollingAgentCnt
                                                   / CASE WHEN wUsrRID != 0
                                                          THEN @sTeamMemberCnt
                                                          ELSE 1
                                                     END, 1) ,
                    wTargetMarkerAgentCnt = ROUND(ct.wMarkerAgentCnt
                                                  / CASE WHEN wUsrRID != 0
                                                         THEN @sTeamMemberCnt
                                                         ELSE 1
                                                    END, 1) ,
                    wTargetOperateAgentCnt = ROUND(ct.wOperateAgentCnt
                                                   / CASE WHEN wUsrRID != 0
                                                          THEN @sTeamMemberCnt
                                                          ELSE 1
                                                     END, 1) ,
                    wTargetCNYAgentCnt = ROUND(ct.wCNYAgentCnt
                                               / CASE WHEN wUsrRID != 0
                                                      THEN @sTeamMemberCnt
                                                      ELSE 1
                                                 END, 1) ,
                    wTargetAandBAgentCnt = ROUND(ct.wAandBAgentCnt
                                                 / CASE WHEN wUsrRID != 0
                                                        THEN @sTeamMemberCnt
                                                        ELSE 1
                                                   END, 1) ,
                    wTargetTotalRollingTelAgentCnt = ROUND(ct.wTotalRollingTelAgentCnt
                                                           / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                             END, 1) ,
                    wTargetTotalTelebetAgentCnt = ROUND(ct.wTotalTelebetAgentCnt
                                                        / CASE
                                                              WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                          END, 1) ,
                    wTargetTotalRolling = ROUND(ct.wTotalRolling
                                                / CASE WHEN wUsrRID != 0
                                                       THEN @sTeamMemberCnt
                                                       ELSE 1
                                                  END, 1) ,
                    wTargetTotalRollingTel = ROUND(ct.wTotalRollingTel
                                                   / CASE WHEN wUsrRID != 0
                                                          THEN @sTeamMemberCnt
                                                          ELSE 1
                                                     END, 1) ,
                    wTargetTotalRollingTelebet = ROUND(ct.wTotalRollingTelebet
                                                       / CASE WHEN wUsrRID != 0
                                                              THEN @sTeamMemberCnt
                                                              ELSE 1
                                                         END, 1) ,
                    wTargetAreaMacau = ROUND(ct.wAreaMacau
                                             / CASE WHEN wUsrRID != 0
                                                    THEN @sTeamMemberCnt
                                                    ELSE 1
                                               END, 1) ,
                    wTargetAreaPhilippines = ROUND(ct.wAreaPhilippines
                                                   / CASE WHEN wUsrRID != 0
                                                          THEN @sTeamMemberCnt
                                                          ELSE 1
                                                     END, 1) ,
                    wTargetAreaKorea = ROUND(ct.wAreaKorea
                                             / CASE WHEN wUsrRID != 0
                                                    THEN @sTeamMemberCnt
                                                    ELSE 1
                                               END, 1) ,
                    wTargetAreaVietnam = ROUND(ct.wAreaVietnam
                                               / CASE WHEN wUsrRID != 0
                                                      THEN @sTeamMemberCnt
                                                      ELSE 1
                                                 END, 1) ,
                    wTargetAreaAustralia = ROUND(ct.wAreaAustralia
                                                 / CASE WHEN wUsrRID != 0
                                                        THEN @sTeamMemberCnt
                                                        ELSE 1
                                                   END, 1)
            FROM    @sRtn rt
                    INNER JOIN cteTarget ct ON 1 = 1;

        CREATE TABLE #sTmpAgentList
            (
              wUsrRID BIGINT ,
              wRole VARCHAR(10) ,
              wAgentCodeIn VARCHAR(14)
            )


	--獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
	;
        WITH    cteAllAgentFollow
                  AS ( SELECT   maf.wAgentCodeIn ,
                                maf.wStatus ,
                                maf.wOrgRID
                       FROM     mAgentFollow AS maf WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND maf.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND maf.wYearMth = @sCurYearMth
                                     )
                                )
                                AND maf.wStatus = 'A'
                     ),
                cteAllAgentFollowDtl
                  AS ( SELECT   mafd.wAgentFollowRid ,
                                mafd.wUsrRid
                       FROM     mAgentFollowDtl AS mafd WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND mafd.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND mafd.wYearMth = @sCurYearMth
                                     )
                                )
                                AND mafd.wStatus = 'A'
                     )
            INSERT  INTO #sTmpAgentList
                    ( wUsrRID ,
                      wRole ,
                      wAgentCodeIn
                    )
                    SELECT  etm.wUsrRID ,
                            etm.wRole ,
                            maf.wAgentCodeIn
                    FROM    @sRtn etm
                            INNER JOIN cteAllAgentFollowDtl mafd WITH ( NOLOCK ) ON mafd.wUsrRid = etm.wUsrRID
                            INNER JOIN cteAllAgentFollow maf WITH ( NOLOCK ) ON maf.wOrgRID = mafd.wAgentFollowRid
                            INNER JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = maf.wAgentCodeIn
                    WHERE   ( @pLineGrp = ''
                              OR ma.wLineGrp = @pLineGrp
                              OR ma.wViewGrp = @pLineGrp
                            )
                    GROUP BY etm.wUsrRID ,
                            etm.wRole ,
                            maf.wAgentCodeIn;
	
	--跟進戶口的下線
        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRID BIGINT ,
              wRole VARCHAR(10) ,
              wIsActive NUMERIC(12, 6) ,
              wNotActive NUMERIC(12, 6)
            );

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn ,
                  wUsrRID ,
                  wRole ,
                  wIsActive ,
                  wNotActive
                )
                SELECT  mal.wAgentCodeIn ,
                        mal.wLvlAgentCodeIn ,
                        tal.wUsrRID ,
                        tal.wRole ,
                        CASE WHEN ma.wStatus = 'A' THEN 1
                             ELSE 0
                        END ,
                        CASE WHEN ma.wStatus != 'A' THEN 1
                             ELSE 0
                        END
                FROM    dbo.mAgentLevel mal WITH ( NOLOCK )
                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
                        INNER JOIN mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
                WHERE   mal.wEffectYearMth <= @sCurYearMth
                        AND ( ISNULL(mal.wExpireYearMth, '') >= @sCurYearMth
                              OR ISNULL(mal.wExpireYearMth, '') = ''
                            );


	------------------------------------------------------------------------------------------------------------------------
	--wTotalRollingReturnM
        DECLARE @sCurYear AS VARCHAR(4) ,
            @sCurMonth AS VARCHAR(2);

        SET @sCurYear = LEFT(@sCurYearMth, 4);
        SET @sCurMonth = RIGHT(@sCurYearMth, 2);

	;
        WITH    cteAllIOUTran
                  AS ( SELECT   wRefNo
                       FROM     arch.vwIOUTran
                       WHERE    @sUseArcheIOUTran = 'Y'
								AND wTranType IN ( 'CIO', 'IO', 'SIO', 'SO','PO' )
                                AND wStatus = 'C'
                                AND wLastSettleDate >= @sCurYearMthFm
                                AND wLastSettleDate <= @sCurYearMthTo
                       UNION ALL
                       SELECT   wRefNo
                       FROM     dbo.eIOUTran
                       WHERE    wTranType IN ( 'CIO', 'IO', 'SIO', 'SO','PO')
                                AND wStatus = 'C'
                                AND wLastSettleDate >= @sCurYearMthFm
                                AND wLastSettleDate <= @sCurYearMthTo
                     ),
                cteAllRollTranDtl
                  AS ( SELECT  ertd.RowID ,
                               ertd.wTranNo ,
                               ertdi.wIOURefNo ,
                                wAgentCodeIn ,
                                wRollingHKD
                       FROM     arch.vwRollTranDtl ertd
					   LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
                       WHERE    wYear = @sCurYear
                                AND wMonth = @sCurMonth
                                AND ertdi.wIOURefNo IS NOT NULL
                                AND ertdi.wIOURefNo <> ''
                       UNION ALL
                       SELECT   ertd.RowID ,
                                ertd.wTranNo ,
                                ertdi.wIOURefNo ,
                                wAgentCodeIn ,
                                wRollingHKD
                       FROM     dbo.eRollTranDtl ertd
					   LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
                       WHERE    wYear = @sCurYear
                                AND wMonth = @sCurMonth
                                AND ertdi.wIOURefNo IS NOT NULL
                                AND ertdi.wIOURefNo <> ''
                     ),
                cteCurrentRollTranDtl
                  AS ( SELECT DISTINCT
                                wTranNo
                       FROM     cteAllRollTranDtl crtd
                                INNER JOIN cteAllIOUTran cait ON ( cait.wRefNo = crtd.wIOURefNo )
                     ),
                cteUsrRollingReturn
                  AS ( SELECT   tl.wUsrRID ,
                                ISNULL(SUM(crtd.wRollingHKD), 0) AS wRollingReturnM
                       FROM     cteAllRollTranDtl crtd
                                INNER JOIN cteCurrentRollTranDtl ccrtd ON ( ccrtd.wTranNo = crtd.wTranNo )
                                INNER JOIN #sTmpGrpLevelList tl ON ( tl.wAgentCodeIn = crtd.wAgentCodeIn )
                       GROUP BY tl.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wTotalRollingReturnM = cr.wRollingReturnM
            FROM    @sRtn rt
                    INNER JOIN cteUsrRollingReturn cr ON rt.wUsrRID = cr.wUsrRID

	--wTargetTotalRollingMarker
	--wTotalRollingOperate		
	--wTotalRollingCNY			
	--wTotalRollingCash
	--wRollingAgentCnt
	--wOperateAgentCnt                  
	--wCNYAgentCnt
	--wAandBAgentCnt
	--wTotalRollingTelAgentCnt
	--wTotalRollingTel
	--wTotalTelebetAgentCnt
	--wTotalRollingTelebet

	--業績
	;
        WITH    cteRolling
                  AS ( SELECT   tl.wUsrRID ,
                                tl.wAgentCodeIn ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD
                                           + mabrd.wRollingBPlayTypeCHKD), 0) AS wRollingCash ,
                                ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY'
                                                THEN mabrd.wRollingAPlayHKD
                                                     + mabrd.wRollingBPlayHKD
                                                     + mabrd.wForeignTranHKD
                                                ELSE 0
                                           END), 0) AS wRollingCNY ,
                                0 AS wRollingOperate ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wRollingHKD ,
                                ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN 1 ELSE 0 END), 0) AS wCNYAgentCnt ,
                                0 AS wOperateAgentCnt ,
                                ISNULL(SUM(CASE WHEN mabrd.wRollingAPlayHKD > 0
                                                              OR mabrd.wRollingAPlayHKD > 0
                                                           THEN 1
                                                           ELSE 0
                                                      END), 0) AS wAandBAgentCnt ,
                                ISNULL(SUM(CASE WHEN mabrd.wTelAPlayHKD > 0
                                                              OR mabrd.wTelBPlayHKD > 0
                                                           THEN 1
                                                           ELSE 0
                                                      END), 0) AS wTotalRollingTelAgentCnt ,
                                ISNULL(SUM(CASE WHEN mabrd.wTelAPlayHKD > 0
                                                     OR mabrd.wTelBPlayHKD > 0
                                                THEN mabrd.wTelAPlayHKD
                                                     + mabrd.wTelBPlayHKD
                                                ELSE 0
                                           END), 0) AS wTotalRollingTel
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY tl.wUsrRID ,
                                tl.wAgentCodeIn
                       UNION ALL
                       SELECT   tl.wUsrRID ,
                                tl.wAgentCodeIn ,
                                0 AS wRollingCash ,
                                ISNULL(SUM(CASE WHEN otds.wSettleCurrCode = 'CNY'
                                                THEN otds.wMutiplyPercentage
                                                     / 100 * otds.wRolling
                                                     * tcr.wFxRate
                                                ELSE 0
                                           END), 0) AS wRollingCNY ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingOperate ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD ,
                                0 AS wCNYAgentCnt ,
                                ISNULL(SUM(CASE WHEN otds.wSettleCurrCode = 'CNY' THEN 1 ELSE 0 END), 0) AS wOperateAgentCnt ,
                                0 AS wAandBAgentCnt ,
                                0 AS wTotalRollingTelAgentCnt ,
                                0 AS wTotalRollingTel
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tl.wUsrRID ,
                                tl.wAgentCodeIn
                     ),
                cteRollingSum
                  AS ( SELECT   cr.wUsrRID ,
                                SUM(cr.wRollingCash) AS wRollingCash ,
                                SUM(cr.wRollingCNY) AS wRollingCNY ,
                                SUM(cr.wRollingOperate) AS wRollingOperate ,
                                SUM(CASE WHEN cr.wCNYAgentCnt > 0 THEN 1 ELSE 0 END) AS wCNYAgentCnt ,
                                SUM(CASE WHEN cr.wOperateAgentCnt > 0 THEN 1 ELSE 0 END) AS wOperateAgentCnt ,                                
                                SUM(CASE WHEN cr.wAandBAgentCnt > 0 THEN 1 ELSE 0 END) AS wAandBAgentCnt ,
                                SUM(CASE WHEN cr.wTotalRollingTelAgentCnt > 0 THEN 1 ELSE 0 END) AS wTotalRollingTelAgentCnt ,
                                SUM(cr.wTotalRollingTel) AS wTotalRollingTel
                       FROM     cteRolling cr
                       GROUP BY cr.wUsrRID
                     ),
                ctePositiveRollingCnt
                  AS ( SELECT   cr.wUsrRID ,
                                ISNULL(COUNT(1), 0) AS wPositiveRollingCnt ,
                                SUM(cr.wRollingHKD) AS wTotalRolling
                       FROM     cteRolling cr
                       GROUP BY cr.wUsrRID
                       HAVING   ISNULL(SUM(cr.wRollingHKD), 0) > 0
                     ),
                cteEData
                  AS ( SELECT   tl.wLvlAgentCodeIn
                       FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                AND rt.wShowType = 'E'
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn
                       FROM     arch.vwRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                AND rt.wShowType = 'E'
                     ),
                cteRollingTelebet
                  AS ( SELECT   cr.wUsrRID ,
                                ISNULL(COUNT(DISTINCT cr.wAgentCodeIn), 0) AS wTotalTelebetAgentCnt ,
                                SUM(cr.wRollingHKD) AS wTotalRollingTelebet
                       FROM     cteRolling cr
                                INNER JOIN cteEData cd ON ( cd.wLvlAgentCodeIn = cr.wAgentCodeIn )
                       GROUP BY cr.wUsrRID
                       HAVING   ISNULL(SUM(cr.wRollingHKD), 0) > 0
                     )
            UPDATE  rt
            SET     rt.wTotalRollingMarker = rt.wTotalRollingReturnM
                    + cr.wRollingCash ,
                    rt.wTotalRollingCNY = cr.wRollingCNY ,
                    rt.wTotalRollingCash = cr.wRollingCash ,
                    rt.wTotalRollingOperate = cr.wRollingOperate ,
                    rt.wTotalPositiveRollingMarkerCnt = cprc.wPositiveRollingCnt ,
                    rt.wRollingAgentCnt = cprc.wPositiveRollingCnt ,
                    rt.wCNYAgentCnt = cr.wCNYAgentCnt ,
                    rt.wOperateAgentCnt = cr.wOperateAgentCnt ,
                    rt.wAandBAgentCnt = cr.wAandBAgentCnt ,
                    rt.wTotalRollingTelAgentCnt = cr.wTotalRollingTelAgentCnt ,
                    rt.wTotalRolling = cprc.wTotalRolling ,
                    rt.wTotalRollingTel = cr.wTotalRollingTel ,
                    rt.wTotalTelebetAgentCnt = crt.wTotalTelebetAgentCnt ,
                    rt.wTotalRollingTelebet = crt.wTotalRollingTelebet
            FROM    @sRtn rt
                    INNER JOIN cteRollingSum cr ON rt.wUsrRID = cr.wUsrRID
                    INNER JOIN ctePositiveRollingCnt cprc ON rt.wUsrRID = cprc.wUsrRID
                    INNER JOIN cteRollingTelebet crt ON rt.wUsrRID = crt.wUsrRID

	---------------------------------------------------------------------------------------------------------------------------------------------
	--wTotalRollingRatio
	--批額
	;
        WITH    cteAllCreditTranSource
                  AS ( SELECT   ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wCreateDate
                       FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
                       WHERE    ect.wCreateDate < @sCurMonthEndDate
                       UNION ALL
                       SELECT   vct.RowID ,
                                vct.wAgentCodeIn ,
                                vct.wCreditAmt ,
                                vct.wCreditCapitalAmt ,
                                vct.wCreditAmtYellow ,
                                vct.wCreditAmtForeign ,
                                vct.wStatus ,
                                vct.wCurrCode ,
                                vct.wCreateDate
                       FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                       WHERE    vct.wCreateDate < @sCurMonthEndDate
                     ),
                cteAllCreditTran
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn,
                                                    wCurrCode ORDER BY ect.wCreateDate DESC ) RN ,
                                ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
                                ect.wStatus ,
                                ect.wCurrCode
                       FROM     cteAllCreditTranSource ect
                     ),
                cteAgentCredit
                  AS ( SELECT   a.wUsrRID ,
                                wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0)
                                                 * ISNULL(mcp.wFxRate, 1))
                                + SUM(ISNULL(ct.wCreditCapitalAmt, 0)
                                      * ISNULL(mcp.wFxRate, 1))
                                + SUM(ISNULL(ct.wCreditAmtYellow, 0)
                                      * ISNULL(mcp.wFxRate, 1))
                                + SUM(ISNULL(ct.wCreditAmtForeign, 0)
                                      * ISNULL(mcp.wFxRate, 1))
                       FROM     #sTmpGrpLevelList a
                                LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
                       GROUP BY a.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wTotalRollingRatio = ( ( rt.wTotalRollingMarker )
                                              / cr.wCreditAmt ) * 100
            FROM    @sRtn rt
                    INNER JOIN cteAgentCredit cr ON rt.wUsrRID = cr.wUsrRID
                                                    AND cr.wCreditAmt > 0
	
	---------------------------------------------------------------------------------------------------------------------------------
	--wTotalOverSeaRolling
	--海外廳轉碼     (所有跟進戶口海外廳轉碼(HKD), 韓國,澳洲,越南加總3個海外廳總轉碼(不包括菲律賓及馬尼拉))
	;
        WITH    cteData
                  AS ( SELECT   tal.wUsrRID ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tal ON tal.wAgentCodeIn = otds.wAgentCodeIn
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND c.wLocationGrp NOT IN ( 'mac01',
                                                            'philip01',
                                                            'philip02' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tal.wUsrRID
                       UNION ALL
                       SELECT   tal.wUsrRID ,
                                SUM(mabrd.wForeignTranHKD) AS wRollingHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tal ON tal.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                       WHERE    c.wLocationGrp NOT IN ( 'mac01', 'philip01',
                                                        'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth
                                AND ( mabrd.wRollingAPlay > 0
                                      OR mabrd.wRollingBPlay > 0
                                      OR mabrd.wForeignTran > 0
                                    )
                       GROUP BY tal.wUsrRID
                     ),
                cteDataSum
                  AS ( SELECT   wUsrRID ,
                                SUM(wRollingHKD) AS wRollingHKD
                       FROM     cteData
                       GROUP BY wUsrRID
                     )
            UPDATE  rt
            SET     rt.wTotalOverSeaRolling = wRollingHKD
            FROM    @sRtn rt
                    INNER JOIN cteDataSum cr ON rt.wUsrRID = cr.wUsrRID
                                                AND cr.wRollingHKD > 0

	---------------------------------------------------------------------------------------------------------------------------------
	--wTotalOverSeaRolling
	--海外點團次   (所有跟進戶口出海外團出團次數, 戶口在海外點開工團次(相同週期),(相同地點)(只計一團次))
	;
        WITH    cteTour
                  AS ( SELECT   tl.wUsrRID ,
                                ft.wAgentCodeIn ,
                                ft.wGameSite
                       FROM     mForeignTour ft WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
                       WHERE    ft.wStartDate BETWEEN @sCurMonthStartDate
                                              AND     @sCurMonthEndDate
                       GROUP BY tl.wUsrRID ,
                                ft.wAgentCodeIn ,
                                ft.wGameSite
                     ),
                cteTourCount
                  AS ( SELECT   wUsrRID ,
                                COUNT(*) wTourCnt
                       FROM     cteTour
                       GROUP BY wUsrRID
                     )
            UPDATE  rt
            SET     rt.wTotalForeignTourCnt = wTourCnt
            FROM    @sRtn rt
                    INNER JOIN cteTourCount cr ON rt.wUsrRID = cr.wUsrRID
                                                  AND cr.wTourCnt > 0

	---------------------------------------------------------------------------------------------------------------------------------
	--wCurrentMonthNewAgentCnt
	--wCurrentMonthNewAgentRolling
	--新開戶
	--新開戶轉碼(億)

	;
        WITH    cteNewAgent
                  AS ( SELECT   tal.wUsrRID ,
                                tal.wAgentCodeIn
                       FROM     #sTmpGrpLevelList tal
                                INNER JOIN dbo.mAgent ma ON tal.wAgentCodeIn = ma.wAgentCodeIn
                       WHERE    ma.wCreateDate BETWEEN @sCurMonthStartDate
                                               AND     @sCurMonthEndDate
                     ),
                cteNewAgentRolling
                  AS ( SELECT   na.wUsrRID ,
                                ISNULL(SUM(rm.wRollingAPlayTypeSHKD
                                           + rm.wRollingAPlayTypeIHKD
                                           + rm.wRollingAPlayTypeCIHKD
                                           + rm.wRollingBPlayTypeSHKD
                                           + rm.wRollingBPlayTypeIHKD
                                           + rm.wRollingBPlayTypeCIHKD), 0) AS wRolling
                       FROM     cteNewAgent na
                                LEFT JOIN mAgentBalRollingMonth rm ( NOLOCK ) ON na.wAgentCodeIn = rm.wAgentCodeIn
                                                              AND rm.wYearMth = @sCurYearMth
                       GROUP BY na.wUsrRID
                     ),
                cteNewCount
                  AS ( SELECT   tal.wUsrRID ,
                                COUNT(*) AS wNewAgentCount
                       FROM     cteNewAgent tal
                       GROUP BY tal.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wCurrentMonthNewAgentCnt = ISNULL(nc.wNewAgentCount, 0) ,
                    rt.wCurrentMonthNewAgentRolling = ISNULL(cr.wRolling, 0)
            FROM    @sRtn rt
                    LEFT JOIN cteNewAgentRolling cr ON rt.wUsrRID = cr.wUsrRID
                    LEFT JOIN cteNewCount nc ON rt.wUsrRID = nc.wUsrRID

	---------------------------------------------------------------------------------------------------------------------------------
	--wCurrentMonthNewMarkerAgentCnt
	--wMarkerAgentCnt
	--新批M戶口
	--總批M戶口
	;
        WITH    cteCreditTran
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCreateDate ) AS RN ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmtDiff
                       FROM     dbo.eCreditTran ect
                       WHERE    ect.wStatus = 'A'
                     ),
                cteData
                  AS ( SELECT   tal.wUsrRID ,
                                SUM(CASE WHEN cct.RN = 1 THEN 1
                                         ELSE 0
                                    END) AS wCurrentMonthNewMarkerAgentCnt ,
                                COUNT(1) AS wMarkerAgentCnt
                       FROM     #sTmpGrpLevelList tal
                                INNER JOIN cteCreditTran cct ON ( cct.wAgentCodeIn = tal.wAgentCodeIn
                                                              AND cct.wCreditAmtDiff > 0
                                                              )
                       GROUP BY tal.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wCurrentMonthNewMarkerAgentCnt = cr.wCurrentMonthNewMarkerAgentCnt ,
                    rt.wMarkerAgentCnt = cr.wMarkerAgentCnt
            FROM    @sRtn rt
                    INNER JOIN cteData cr ON rt.wUsrRID = cr.wUsrRID
            WHERE   cr.wCurrentMonthNewMarkerAgentCnt > 0

	---------------------------------------------------------------------------------------------------------------------------------
	--wRetentionRatio					
	--回頭率
	   
        ;
        WITH    cteTotalAgentCnt
                  AS ( SELECT   tal.wUsrRID ,
                                ISNULL(COUNT(tal.wAgentCodeIn), 0) AS wCnt
                       FROM     #sTmpGrpLevelList tal
                       GROUP BY tal.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wRetentionRatio = IIF(ctac.wCnt = 0, 0, ISNULL(rt.wTotalPositiveRollingMarkerCnt,
                                                              0) / ctac.wCnt)
                    * 100
            FROM    @sRtn rt
                    INNER JOIN cteTotalAgentCnt ctac ON ctac.wUsrRID = rt.wUsrRID

	---------------------------------------------------------------------------------------------------------------------------------
	--wBookingAgentRatio				
	--預約戶比例 (開工戶口)
	;
        WITH    cteBookingDetail
                  AS ( SELECT   ae.wBookingRefRid AS wBookingRid
                       FROM     CRM.dbo.eAdditionalExpense ae
                       WHERE    ae.wBookingStatus = 'C'
                       UNION
                       SELECT   ebr.wBookingRid
                       FROM     CRM.dbo.eBookingRoom ebr
                       WHERE    ebr.wBookingStatus = 'C'
                       UNION
                       SELECT   ebf.wBookingRid
                       FROM     CRM.dbo.eBookingFerry ebf
                       WHERE    ebf.wBookingStatus = 'C'
                       UNION
                       SELECT   ebat.wBookingRid
                       FROM     CRM.dbo.eBookingAirTicket ebat
                       WHERE    ebat.wBookingStatus = 'C'
                       UNION
                       SELECT   ebh.wBookingRid
                       FROM     CRM.dbo.eBookingHeli ebh
                       WHERE    ebh.wBookingStatus = 'C'
                       UNION
                       SELECT   ebs.wBookingRid
                       FROM     CRM.dbo.eBookingShow ebs
                       WHERE    ebs.wBookingStatus = 'C'
                       UNION
                       SELECT   ebr.wBookingRid
                       FROM     CRM.dbo.eBookingRestaurant ebr
                       WHERE    ebr.wBookingStatus = 'C'
                       UNION
                       SELECT   ebpp.wBookingRid
                       FROM     CRM.dbo.eBookingPrivatePlane ebpp
                       WHERE    ebpp.wBookingStatus = 'C'
                       UNION
                       SELECT   ebcis.wBookingRid
                       FROM     CRM.dbo.eBookingCheckInService ebcis
                       WHERE    ebcis.wBookingStatus = 'C'
                       UNION
                       SELECT   ebv.wBookingRid
                       FROM     CRM.dbo.eBookingVisa ebv
                       WHERE    ebv.wBookingStatus = 'C'
                       UNION
                       SELECT   ebpus.wBookingRid
                       FROM     CRM.dbo.eBookingPickUpService ebpus
                       WHERE    ebpus.wBookingStatus = 'C'
                       UNION
                       SELECT   ebl.wBookingRid
                       FROM     CRM.dbo.eBookingLeading ebl
                       WHERE    ebl.wBookingStatus = 'C'
                       UNION
                       SELECT   ebtg.wBookingRid
                       FROM     CRM.dbo.eBookingTourGuide ebtg
                       WHERE    ebtg.wBookingStatus = 'C'
                       UNION
                       SELECT   ebtp.wBookingRid
                       FROM     CRM.dbo.eBookingTravelPackage ebtp
                       WHERE    ebtp.wBookingStatus = 'C'
                     ),
                cteBookingData
                  AS ( SELECT DISTINCT
                                wReqAgentCodeIn
                       FROM     CRM.dbo.eBooking eb
                                INNER JOIN cteBookingDetail cbd ON ( eb.RowID = cbd.wBookingRid )
                       WHERE    wCrtDt >= @sCurYearMthFm
                                AND wCrtDt <= @sCurYearMthTo
                     ),
                cteTotalAgentCnt
                  AS ( SELECT   tal.wUsrRID ,
                                COUNT(tal.wAgentCodeIn) AS wCnt
                       FROM     #sTmpGrpLevelList tal
                       GROUP BY tal.wUsrRID
                     ),
                cteBookingDataCnt
                  AS ( SELECT   tal.wUsrRID ,
                                ISNULL(COUNT(cbd.wReqAgentCodeIn), 0) AS wCnt
                       FROM     #sTmpGrpLevelList tal
                                INNER JOIN cteBookingData cbd ON ( tal.wAgentCodeIn = cbd.wReqAgentCodeIn )
                       GROUP BY tal.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wBookingAgentRatio = IIF(ctac.wCnt = 0, 0, cbdc.wCnt
                    / ctac.wCnt) * 100
            FROM    @sRtn rt
                    INNER JOIN cteTotalAgentCnt ctac ON ctac.wUsrRID = rt.wUsrRID
                    INNER JOIN cteBookingDataCnt cbdc ON cbdc.wUsrRID = rt.wUsrRID;
	---------------------------------------------------------------------------------------------------------------------------------
	--wAreaMacau
	--wAreaPhilippines
	--wAreaKorea
	--wAreaVietnam
	--wAreaAustralia
	--澳門/菲律賓/韓國/越南/澳洲
	;
        WITH    cteLocation
                  AS ( SELECT   DISTINCT
                                tl.wUsrRID ,
                                tl.wLvlAgentCodeIn ,
                                c.wLocationGrp
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       UNION ALL
                       SELECT   DISTINCT
                                tl.wUsrRID ,
                                tl.wLvlAgentCodeIn ,
                                c.wLocationGrp
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                     ),
                cteData
                  AS ( SELECT   cl.wUsrRID ,
                                ISNULL(SUM(IIF(cl.wLocationGrp = 'mac01', 1, 0)),
                                       0) AS wAreaMacau ,
                                ISNULL(SUM(IIF(cl.wLocationGrp = 'philip01'
                                           OR cl.wLocationGrp = 'philip02', 1, 0)),
                                       0) AS wAreaPhilippines ,
                                ISNULL(SUM(IIF(cl.wLocationGrp = 'kor01', 1, 0)),
                                       0) AS wAreaKorea ,
                                ISNULL(SUM(IIF(cl.wLocationGrp = 'viet01', 1, 0)),
                                       0) AS wAreaVietnam ,
                                ISNULL(SUM(IIF(cl.wLocationGrp = 'aust01'
                                           OR cl.wLocationGrp = 'aust02', 1, 0)),
                                       0) AS wAreaAustralia
                       FROM     cteLocation cl
				   GROUP BY cl.wUsrRID
                     )
            UPDATE  rt
            SET     rt.wAreaMacau = cd.wAreaMacau ,
                    rt.wAreaPhilippines = cd.wAreaPhilippines ,
                    rt.wAreaKorea = cd.wAreaKorea ,
                    rt.wAreaVietnam = cd.wAreaVietnam ,
                    rt.wAreaAustralia = cd.wAreaAustralia
            FROM    @sRtn rt
                    INNER JOIN cteData cd ON cd.wUsrRID = rt.wUsrRID;
	---------------------------------------------------------------------------------------------------------------------------------


        UPDATE  rt
        SET     rt.wTargetMeet = CONVERT(VARCHAR(2), ( CASE WHEN wTotalRollingMarker > wTargetTotalRollingMarker
                                                              AND @sGroupID = 'PLAYER'
                                                            THEN 1
                                                            ELSE 0
                                                       END
                                                       + CASE WHEN wTotalRollingReturnM > wTargetTotalRollingReturnM
                                                              AND @sGroupID = 'AGENT'
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingOperate > wTargetTotalRollingOperate
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingCNY > wTargetTotalRollingCNY
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingCash > wTargetTotalRollingCash
                                                              AND @sGroupID = 'AGENT'
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingRatio > wTargetTotalRollingRatio
                                                              AND @sGroupID = 'AGENT'
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalOverSeaRolling > wTargetTotalOverSeaRolling
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalForeignTourCnt > wTargetTotalForeignTourCnt
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wCurrentMonthNewAgentCnt > wTargetCurrentMonthNewAgentCnt
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wCurrentMonthNewAgentRolling > wTargetCurrentMonthNewAgentRolling
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wCurrentMonthNewMarkerAgentCnt > wTargetCurrentMonthNewMarkerAgentCnt
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wRetentionRatio > wTargetRetentionRatio
                                                              AND @sGroupID = 'PLAYER'
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wBookingAgentRatio > wTargetBookingAgentRatio
                                                              AND @sGroupID = 'PLAYER'
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wRollingAgentCnt > wTargetRollingAgentCnt AND wTargetRollingAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wMarkerAgentCnt > wTargetMarkerAgentCnt AND wTargetMarkerAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wOperateAgentCnt > wTargetOperateAgentCnt AND wTargetOperateAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wCNYAgentCnt > wTargetCNYAgentCnt AND wTargetCNYAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAandBAgentCnt > wTargetAandBAgentCnt AND wTargetAandBAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingTelAgentCnt > wTargetTotalRollingTelAgentCnt AND wTargetTotalRollingTelAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalTelebetAgentCnt > wTargetTotalTelebetAgentCnt AND wTargetTotalTelebetAgentCnt > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRolling > wTargetTotalRolling AND wTargetTotalRolling > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingTel > wTargetTotalRollingTel AND wTargetTotalRollingTel > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wTotalRollingTelebet > wTargetTotalRollingTelebet AND wTargetTotalRollingTelebet > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAreaMacau > wTargetAreaMacau AND wTargetAreaMacau > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAreaPhilippines > wTargetAreaPhilippines AND wTargetAreaMacau > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAreaKorea > wTargetAreaKorea AND wTargetAreaPhilippines > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAreaVietnam > wTargetAreaVietnam AND wTargetAreaKorea > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END
                                                       + CASE WHEN wAreaAustralia > wTargetAreaAustralia AND wTargetAreaAustralia > 0
                                                              THEN 1
                                                              ELSE 0
                                                         END )) + '/'
                + CAST((CASE WHEN @sGroupID = 'AGENT' THEN 10
                       ELSE 9
                  END)
			 + (CASE WHEN wTargetRollingAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetMarkerAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetOperateAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetCNYAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAandBAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetTotalRollingTelAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetTotalTelebetAgentCnt > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetTotalRolling > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetTotalRollingTel > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetTotalRollingTelebet > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaMacau > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaMacau > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaPhilippines > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaKorea > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaVietnam > 0
				    THEN 1
				    ELSE 0
			    END
			    + CASE WHEN wTargetAreaAustralia > 0
				    THEN 1
				    ELSE 0
			    END
			   ) AS VARCHAR(3))
        FROM    @sRtn rt
        WHERE   wUsrRID != 0;

        UPDATE  rt
        SET     wTotalRollingMarker = wTargetTotalRollingMarker
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingReturnM = wTargetTotalRollingReturnM
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingOperate = wTargetTotalRollingOperate
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingCNY = wTargetTotalRollingCNY / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingCash = wTargetTotalRollingCash / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingRatio = wTargetTotalRollingRatio
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalOverSeaRolling = wTargetTotalOverSeaRolling
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalForeignTourCnt = wTargetTotalForeignTourCnt
                / NULLIF(@sTeamMemberCnt,0) ,
                wCurrentMonthNewAgentCnt = wTargetCurrentMonthNewAgentCnt
                / NULLIF(@sTeamMemberCnt,0) ,
                wCurrentMonthNewAgentRolling = wTargetCurrentMonthNewAgentRolling
                / NULLIF(@sTeamMemberCnt,0) ,
                wCurrentMonthNewMarkerAgentCnt = wTargetCurrentMonthNewMarkerAgentCnt
                / NULLIF(@sTeamMemberCnt,0) ,
                wRetentionRatio = wTargetRetentionRatio, -- / NULLIF(@sTeamMemberCnt,0) ,
                wBookingAgentRatio = wTargetBookingAgentRatio, -- / NULLIF(@sTeamMemberCnt,0) ,
                wRollingAgentCnt = wTargetRollingAgentCnt / NULLIF(@sTeamMemberCnt,0) ,
                wMarkerAgentCnt = wTargetMarkerAgentCnt / NULLIF(@sTeamMemberCnt,0) ,
                wOperateAgentCnt = wTargetOperateAgentCnt / NULLIF(@sTeamMemberCnt,0) ,
                wCNYAgentCnt = wTargetCNYAgentCnt / NULLIF(@sTeamMemberCnt,0) ,
                wAandBAgentCnt = wTargetAandBAgentCnt / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingTelAgentCnt = wTargetTotalRollingTelAgentCnt
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalTelebetAgentCnt = wTargetTotalTelebetAgentCnt
                / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRolling = wTargetTotalRolling / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingTel = wTargetTotalRollingTel / NULLIF(@sTeamMemberCnt,0) ,
                wTotalRollingTelebet = wTargetTotalRollingTelebet
                / NULLIF(@sTeamMemberCnt,0) ,
                wAreaMacau = wTargetAreaMacau / NULLIF(@sTeamMemberCnt,0) ,
                wAreaPhilippines = wTargetAreaPhilippines / NULLIF(@sTeamMemberCnt,0) ,
                wAreaKorea = wTargetAreaKorea / NULLIF(@sTeamMemberCnt,0) ,
                wAreaVietnam = wTargetAreaVietnam / NULLIF(@sTeamMemberCnt,0) ,
                wAreaAustralia = wTargetAreaAustralia / NULLIF(@sTeamMemberCnt,0)
        FROM    @sRtn rt
        WHERE   wUsrRID = 0;

	---------------------------------------------------------------------------------------------------------------------------------

	--SELECT * FROM #sTmpGrpLevelList
	--SELECT * FROM @sLastMth sr
        SELECT  *
        FROM    @sRtn sr;

        IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
            DROP TABLE #sTmpCurrRate;
        IF OBJECT_ID('tempdb..#sTmpLastCurrRate') IS NOT NULL
            DROP TABLE #sTmpLastCurrRate;
        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList;
        IF OBJECT_ID('tempdb..#sTmpAgentListLastMth') IS NOT NULL
            DROP TABLE #sTmpAgentListLastMth;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelListLastMth') IS NOT NULL
            DROP TABLE #sTmpGrpLevelListLastMth;


    END;




GO
