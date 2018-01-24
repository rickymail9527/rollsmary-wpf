--sp_helptext 'spq.GetDownlineSettings'


CREATE PROCEDURE [spq].[GetDownlineSettings]
    (
      @pwAgentCodeIn VARCHAR(14) ,
      @pwForDownline INT ,
      @pwUplineSettingType VARCHAR(5) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-gb'
    )
AS
    BEGIN
  
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        IF @pwForDownline = 1
            BEGIN
                SELECT  * ,
                        1 AS wRecordCount
                FROM    dbo.mAccountRelationshipDownlineSetting
                WHERE   wAgentCodeIn = @pwAgentCodeIn;
            END;
        ELSE
            BEGIN
                DECLARE @vAgentLevel INT ,
                    @vUplinerAgentCodeIn VARCHAR(14);
                SELECT  @vAgentLevel = wAgentLevel
                FROM    RollsMary.dbo.mAgent
                WHERE   wAgentCodeIn = @pwAgentCodeIn;
                SELECT  @vUplinerAgentCodeIn = wLvlAgentCodeIn
                FROM    RollsMary.dbo.mAgentLevel
                WHERE   wAgentCodeIn = @pwAgentCodeIn
                        AND wAgentLevel = ( @vAgentLevel - 1 );

                IF ( @pwUplineSettingType = 'DEF' )
                BEGIN
                    SELECT ISNULL(upline.RowID,downline.RowID) AS RowID,
                           downline.wIsMeetingReminder,
                           downline.wIsEventReminder,
                           downline.wIsGiftReminder,
                           downline.wGiftRemark,
                           downline.wIsInvitationReminder,
                           downline.wIsBirthdayReminder,
                           downline.wIsProvideRepaymentStatus,
                           downline.wBirthdayMealPresentArrangement,
                           downline.wTargetAchievedGift,
                           downline.wEventInvitation,
                           downline.wWaytoRemind,
                           downline.wWaytoRemindRemarks,
                           downline.wIsResponsibleForExpenses,
                           downline.wUplineSettingsType,
                           ISNULL(upline.wAgentCodeIn,downline.wAgentCodeIn) AS wAgentCodeIn ,
                           ISNULL(upline.wDownlineAgentCodeIn,downline.wDownlineAgentCodeIn) AS wDownlineAgentCodeIn, 
                           ISNULL(upline.wCrtDt,downline.wCrtDt) AS wCrtDt,
                           ISNULL(upline.wCrtBy,downline.wCrtBy) AS wCrtBy,
                           ISNULL(upline.wUpdDt,downline.wUpdDt) AS wUpdDt,
                           ISNULL(upline.wUpdBy,downline.wUpdBy) AS wUpdBy,
                           1 AS wRecordCount
                   FROM dbo.mAccountRelationshipDownlineSetting downline
                   LEFT JOIN dbo.mAccountRelationshipDownlineSetting upline ON upline.wDownlineAgentCodeIn = downline.wAgentCodeIn AND upline.wAgentCodeIn = @vUplinerAgentCodeIn
                   WHERE downline.wAgentCodeIn = @pwAgentCodeIn AND downline.wDownlineAgentCodeIn IS NULL
                END;
                ELSE
                    BEGIN
                        DECLARE @wUplineSettingsType VARCHAR(5);
                        SET @wUplineSettingsType = ( SELECT wUplineSettingsType
                                                     FROM   dbo.mAccountRelationshipDownlineSetting
                                                     WHERE  wAgentCodeIn = @vUplinerAgentCodeIn
                                                            AND wDownlineAgentCodeIn = @pwAgentCodeIn
                                                   );
                        PRINT @wUplineSettingsType;
                        IF ( LEN(@wUplineSettingsType) > 0 AND @wUplineSettingsType = 'DEF')
                        BEGIN
                            SELECT ISNULL(upline.RowID,downline.RowID) AS RowID,--* ,
                                   downline.wIsMeetingReminder,
                                   downline.wIsEventReminder,
                                   downline.wIsGiftReminder,
                                   downline.wGiftRemark,
                                   downline.wIsInvitationReminder,
                                   downline.wIsBirthdayReminder,
                                   downline.wIsProvideRepaymentStatus,
                                   downline.wBirthdayMealPresentArrangement,
                                   downline.wTargetAchievedGift,
                                   downline.wEventInvitation,
                                   downline.wWaytoRemind,
                                   downline.wWaytoRemindRemarks,
                                   downline.wIsResponsibleForExpenses,
                                   downline.wUplineSettingsType,
                                   ISNULL(upline.wAgentCodeIn,downline.wAgentCodeIn) AS wAgentCodeIn ,
                                   ISNULL(upline.wDownlineAgentCodeIn,downline.wDownlineAgentCodeIn) AS wDownlineAgentCodeIn, 
                                   ISNULL(upline.wCrtDt,downline.wCrtDt) AS wCrtDt,
                                   ISNULL(upline.wCrtBy,downline.wCrtBy) AS wCrtBy,
                                   ISNULL(upline.wUpdDt,downline.wUpdDt) AS wUpdDt,
                                   ISNULL(upline.wUpdBy,downline.wUpdBy) AS wUpdBy,
                                   1 AS wRecordCount
                           FROM dbo.mAccountRelationshipDownlineSetting downline
                           LEFT JOIN dbo.mAccountRelationshipDownlineSetting upline ON upline.wDownlineAgentCodeIn = downline.wAgentCodeIn AND upline.wAgentCodeIn = @vUplinerAgentCodeIn
                           WHERE downline.wAgentCodeIn = @pwAgentCodeIn AND downline.wDownlineAgentCodeIn IS NULL
                        END;
                        ELSE
                            BEGIN
				
                                SELECT  * ,
                                        1 AS wRecordCount
                                FROM    dbo.mAccountRelationshipDownlineSetting
                                WHERE   wAgentCodeIn = @vUplinerAgentCodeIn
                                        AND wDownlineAgentCodeIn = @pwAgentCodeIn
                                        AND wUplineSettingsType <> 'DEF';
					
                            END;
                    END;
            END;

    END;