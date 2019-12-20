CREATE PROCEDURE [spq].[GetAgentByTelNo] ( @pTel AS VARCHAR(20),
                                          @pDialCode AS VARCHAR(5) )
AS
    BEGIN
        SET NOCOUNT ON;		
        WITH    cteUsrSMSTel
                  AS ( SELECT DISTINCT
                                ust.wAgentCodeIn,
                                a.wUpLvlAgentCodeIn,
                                a.wAuthIdentity,
                                a.wType
                       FROM     dbo.eUsrSMSTel ust WITH ( NOLOCK )
                       INNER JOIN dbo.mAgent a
                       ON       ust.wAgentCodeIn = a.wAgentCodeIn
                                AND a.wStatus = 'A'
                                AND ust.wTel = @pTel
                                AND ust.wDialCode = @pDialCode
                                AND ust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
                                AND ( a.wAuthIdentity IN ( 'BOSS', 'OWNER', 'AUTH' )
                                      OR a.wType = 'AGENT' ))
            SELECT  a.wAgentCodeIn,
                    a.wCName,
                    a.wAgentCode,
                    a.wAgentCode_Src,
                    a.wAgentCode_Old,
                    a.wAgentCode_Display,
					a.wUpLvlAgentCodeIn,
					a.wType,
                    CASE WHEN a.wAgentCodeIn = ust.wAgentCodeIn THEN 0
                         ELSE 1
                    END AS wSeq,
					a.wIVRPwd,
					CASE WHEN ISNULL(a.wAuthIdentity, '') = '' THEN CASE WHEN a.wType = 'AGENT' THEN 'OWNER' ELSE a.wType END ELSE a.wAuthIdentity END AS wAuthIdentity
            FROM    cteUsrSMSTel ust WITH ( NOLOCK )
            INNER JOIN mAgent a WITH ( NOLOCK )
            ON      ( a.wAgentCodeIn = ust.wAgentCodeIn
                      OR ( a.wAgentCodeIn = ust.wUpLvlAgentCodeIn
                           AND ust.wType = 'AUTH' ) )
                    AND a.wStatus = 'A'
            ORDER BY wSeq;
    END;