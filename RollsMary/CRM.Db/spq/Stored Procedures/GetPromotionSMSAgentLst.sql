CREATE PROCEDURE [spq].[GetPromotionSMSAgentLst]
    @pManualAgentCodeIn VARCHAR(14) ,
    @pAgentCodeIn VARCHAR(14) ,
    @pRollingMthCnt INT ,
    @pRollingAmountOver NUMERIC(18, 4) = 0 , -- 連下線的轉碼
    @pAgentType VARCHAR(30) = '' , -- EMPTY/AGENT/GAMBLERS
    @pAccountType VARCHAR(5) = '' -- EMPTY/1-7
AS
    BEGIN
/* Test Call
EXEC spq.GetPromotionSMSAgentLst '1000010209', '', 0, 0, '', ''
EXEC spq.GetPromotionSMSAgentLst '', 25, 30000, '', ''
*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vYearMth VARCHAR(6);                      

        SET @pManualAgentCodeIn = ISNULL(@pManualAgentCodeIn, '');
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pRollingAmountOver = ISNULL(@pRollingAmountOver, 0);
        SET @pAccountType = ISNULL(@pAccountType, '');
        SET @vYearMth = RollsMary.dbo.fnAddYearMth(FORMAT(GETDATE(), 'yyyyMM'),
                                                   -1 * @pRollingMthCnt);

        WITH    cteRollingSum
                  AS ( SELECT   abrm.wAgentCodeIn ,
                                wRolling = CASE WHEN @pManualAgentCodeIn <> ''
                                                THEN 0
                                                ELSE SUM(abrm.wRollingHKD
                                                         + abrm.wRollingInstantSettledHKD)
                                           END
                       FROM     RollsMary.dbo.mAgentBalRollingMth abrm
                       WHERE    ( abrm.wYearMth >= @vYearMth
                                  OR abrm.wAgentCodeIn = @pManualAgentCodeIn
                                )
                                AND ( ( @pAgentCodeIn = ''
                                        AND @pManualAgentCodeIn = ''
                                      )
                                      OR abrm.wAgentCodeIn = @pAgentCodeIn
                                      OR abrm.wAgentCodeIn = @pManualAgentCodeIn
                                    )
                       GROUP BY abrm.wAgentCodeIn
                     ),
                cteGroupByUpLvl
                  AS ( SELECT   al.wLvlAgentCodeIn ,
                                wRolling = SUM(rs.wRolling)
                       FROM     cteRollingSum rs
                                INNER JOIN RollsMary.dbo.mAgentLevel al ON rs.wAgentCodeIn = al.wAgentCodeIn
                                                              AND al.wExpireYearMth = ''
                                INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = al.wLvlAgentCodeIn
                                                              AND a.wAgentLevel >= 3
                                                              AND ( al.wLvlAgentCodeIn = @pManualAgentCodeIn
                                                              OR @pManualAgentCodeIn = ''
                                                              )
                       GROUP BY al.wLvlAgentCodeIn
                       HAVING   SUM(rs.wRolling) >= @pRollingAmountOver
                     ),
                cteTelSMS
                  AS ( SELECT   s.wAgentCodeIn ,
                                wSMSTel = STUFF(( SELECT    ',' + wDialCode
                                                            + '-' + wTel + ','
                                                  FROM      [RollsMary].[dbo].[eUsrSMSTel]
                                                  WHERE     ( wAgentCodeIn = s.wAgentCodeIn )
                                                FOR
                                                  XML PATH('')
                                                ), 1, 1, '')
                       FROM     [RollsMary].[dbo].[eUsrSMSTel] s
                       WHERE    wType = 'AGENT'
                                AND wSMSGrp = 'SMS_GRP_PROMO'
                       GROUP BY wAgentCodeIn
                     )
            SELECT  a.wAgentCodeIn ,
                    a.wAgentCode_Display ,
                    a.wCName ,
                    a.wSex ,
                    a.wNickName ,
                    g.wRolling ,
                    smsTel.wSMSTel
            FROM    RollsMary.dbo.mAgent a
                    INNER JOIN cteGroupByUpLvl g ON a.wAgentCodeIn = g.wLvlAgentCodeIn
                    LEFT JOIN cteTelSMS smsTel ON a.wAgentCodeIn = smsTel.wAgentCodeIn
            WHERE   ( @pAgentType = ''
                      OR a.wAgentType = @pAgentType
                    )
                    AND ( @pAccountType = ''
                          OR a.wAccountType = @pAccountType
                        )
            ORDER BY a.wAgentCode_Display
        OPTION  ( RECOMPILE );


    END;