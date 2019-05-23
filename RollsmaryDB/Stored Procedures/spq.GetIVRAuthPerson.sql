SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIVRAuthPerson]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        WITH    cteAllUsrSMSTel AS (
					SELECT RowID, wAgentCodeIn, wDialCode, wTel, wSeq, wSMSGrp FROM dbo.eUsrSMSTel AS eust WITH (nolock)
					-- UNION ALL
					-- SELECT RowID, wAgentCodeIn, wDialCode, wTel, wSeq, wSMSGrp FROM arch.vwUsrSMSTel AS vust WITH (nolock)
				), 
				cteUsrSMSTel
                  AS ( SELECT   DISTINCT
                                ust.wAgentCodeIn,
                                ust.wDialCode,
                                ust.wTel,
                                ust.wSeq
                       FROM     cteAllUsrSMSTel ust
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
                                ISNULL(a.wAuComm, 'N') AS wAuComm,
								a.wUpLvlAgentCodeIn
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
                    '+' + ust.wDialCode + '-' + ust.wTel AS wTel,
					a.wUpLvlAgentCodeIn
            FROM    cteAgent a
            LEFT JOIN cteUsrSMSTel ust
            ON      a.wAgentCodeIn = ust.wAgentCodeIn;
    END;


GO
