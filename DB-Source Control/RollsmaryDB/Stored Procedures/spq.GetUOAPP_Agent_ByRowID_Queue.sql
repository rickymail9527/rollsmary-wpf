SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUOAPP_Agent_ByRowID_Queue] @pRowId BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    BEGIN TRANSACTION;

    -- Agent's wBossTel get from wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER')
    WITH cteLineGrpOutside
    AS (SELECT wLineGrp
        FROM mCompanyLineGrp clg
        WHERE clg.wExpireYearMth = ''
              AND wLineGrp != ''
        GROUP BY wLineGrp),
         cteBossAndOwnerTel
    AS (SELECT a.wAgentCodeIn,
               wBossTel = ISNULL(
                          (
                              SELECT STUFF(
                                              (
                                                  SELECT ',' + ISNULL(wTel, '')
                                                  FROM dbo.mAgent WITH (NOLOCK)
                                                  WHERE wType = 'AUTH'
                                                        AND wAuthIdentity IN ( 'BOSS', 'OWNER' )
                                                        AND wStatus = 'A'
                                                        AND wAgentCode = a.wAgentCode
                                                  FOR XML PATH(''), TYPE
                                              ).value('.', 'NVARCHAR(MAX)'),
                                              1,
                                              1,
                                              ''
                                          )
                          ),
                          ''
                                )
        FROM dbo.mAgent a WITH (NOLOCK)
            LEFT JOIN cteLineGrpOutside lgo
                ON a.wLineGrp = lgo.wLineGrp
        WHERE (a.wType = 'AGENT')
              AND (a.wAgentLevel >= 2)
              AND (a.wIsShareGrp != 'Y')
              AND lgo.wLineGrp IS NULL),
         cteAllCreditTran
    AS (SELECT RowID,
               wStatus,
               wCapitalAmt,
               wAgentCodeIn
        FROM dbo.eCreditTran AS ect WITH (NOLOCK)
         -- UNION ALL
         -- SELECT RowID, wStatus, wCapitalAmt, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
         )
    SELECT a.RowID,
           a.wAgentCodeIn,
           a.wAgentCode,
           a.wAgentCode_Old,
           wCName = LEFT(a.wCName,1) + REPLICATE ('?', LEN(a.wCName) - 1),
           wEName = LEFT(a.wEName,1) + REPLICATE ('?', LEN(a.wEName) - 1),
           a.wSex,
           a.wNationality,
           a.wBirthDate,
           a.wIDType,
           a.wIDNo,
           a.wStatus,
           a.wType,
           a.wAuthIdentity,
           a.wUpdDt,
           wTel = REPLICATE ('?', LEN(a.wTel)), 
           ac.wCardNo,
           ct.wCapitalAmt,
           a.wAccountType,
           ISNULL(mLookUp.wTitle, N'') AS wAccountTypeName,
           a.wLineGrp,
           wViewGrp = ISNULL(a.wViewGrp, ''),
           --ISNULL(aBoss.wBossTel, '') AS wBossTel
		   wBossTel = '?'
    FROM dbo.mAgent AS a
        LEFT OUTER JOIN cteAllCreditTran AS ct
            ON ct.wStatus = 'O'
               AND ct.wCapitalAmt > 0
               AND ct.wAgentCodeIn = a.wAgentCodeIn
        LEFT OUTER JOIN dbo.mAgentCard AS ac
            ON a.wAgentCodeIn = ac.wAgentCodeIn
               AND ac.wStatus = 'A'
               AND ac.wType = 30
        LEFT JOIN cteBossAndOwnerTel aBoss
            ON a.wAgentCodeIn = aBoss.wAgentCodeIn
        LEFT JOIN mLookUp
            ON mLookUp.wCode = a.wAccountType
    WHERE (a.wType IN ( 'AGENT', 'AUTH' ))
          AND (a.wAgentLevel >= 2)
          AND (a.wIsShareGrp <> 'Y')
          AND mLookUp.wType = 'AGENT_ACCT_TYPE'
          AND a.RowID = @pRowId;

    COMMIT;
END;
GO
