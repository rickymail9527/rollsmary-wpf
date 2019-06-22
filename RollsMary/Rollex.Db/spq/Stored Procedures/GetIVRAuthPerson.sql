
CREATE PROCEDURE [spq].[GetIVRAuthPerson]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        WITH    cteUsrSMSTel
                  AS ( SELECT   DISTINCT
                                ust.wAgentCodeIn,
                                ust.wDialCode,
                                ust.wTel,
                                ust.wSeq
                       FROM     dbo.eUsrSMSTel ust
                       WHERE    ust.wSMSGrp IN ( 'TEL_GRP_OTHERS', 'TEL_GRP_TEL' )),
                cteAgent
                  AS ( SELECT   a.wAgentCodeIn,
                                a.wAgentCode,
                                a.wAgentCode_Display,
                                a.wCName,
                                a.wType,
                                a.wTel,
                                a.wIVRPwd,
                                a.wLang1,
                                CASE WHEN ISNULL(a.wIVRPwd, '') = '' THEN 'N'
                                     ELSE 'Y'
                                END AS wHasIVRPwd,
                                ISNULL(a.wAuStore, 'N') AS wAuStore,
                                ISNULL(a.wAuIOU, 'N') AS wAuIOU,
                                ISNULL(a.wAuComm, 'N') AS wAuComm
                       FROM     mAgent a
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
                                OR ( a.wUpLvlAgentCodeIn = @pAgentCodeIn
                                     AND a.wStatus = 'A'
                                     AND a.wType = 'AUTH'
                                     AND a.wAuthIdentity IN ( 'BOSS', 'OWNER', 'AUTH' ) ))
            SELECT  ROW_NUMBER() OVER ( PARTITION BY a.wAgentCodeIn ORDER BY ust.wSeq ) AS wGrpSeq,
                    a.wAgentCodeIn ,
                    a.wAgentCode ,
                    a.wAgentCode_Display ,
                    a.wCName ,
                    a.wType ,
                    a.wIVRPwd ,
                    a.wLang1 ,
                    a.wHasIVRPwd ,
                    a.wAuStore ,
                    a.wAuIOU ,
                    a.wAuComm ,
                    ust.wDialCode ,
                    ust.wSeq,
                    '+' + ust.wDialCode + '-' + ust.wTel AS wTel
            FROM    cteAgent a
            LEFT JOIN cteUsrSMSTel ust
            ON      a.wAgentCodeIn = ust.wAgentCodeIn;
    END;