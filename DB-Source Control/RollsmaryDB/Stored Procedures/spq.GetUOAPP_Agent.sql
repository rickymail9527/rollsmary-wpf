SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUOAPP_Agent]
(
    @pAgentCodeIn VARCHAR(14),
    @pAgentCode NVARCHAR(20), -- if AgentCode != '', check type='agent' only
    @pUpdDt DATETIME
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT a.wAgentCodeIn,
           ISNULL(p.wTitle, N'') AS wAccountTypeName
    INTO #sAgentList
    FROM dbo.mAgent a
        LEFT JOIN mLookUp p
            ON p.wCode = a.wAccountType
    WHERE (
              (
                  a.wAgentCode = @pAgentCode
                  AND a.wStatus = 'A'
                  AND a.wType = 'AGENT'
              )
              OR ISNULL(@pAgentCode, '') = ''
          )
          AND
          (
              a.wAgentCodeIn = @pAgentCodeIn
              OR ISNULL(@pAgentCodeIn, '') = ''
          )
          AND
          (
              a.wUpdDt >= @pUpdDt
              OR @pUpdDt IS NULL
          )
          AND (a.wAgentLevel >= 2)
          AND (a.wIsShareGrp <> 'Y')
          AND p.wType = 'AGENT_ACCT_TYPE'

    -------------------------------------------------------------------
    ;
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
                                                  SELECT ',' + ISNULL(mae.wBindingSunAppTel, '')
                                                  FROM dbo.mAgent WITH (NOLOCK)
                                                      INNER JOIN dbo.mAgentExt mae
                                                          ON mae.wAgentCodeIn = mAgent.wAgentCodeIn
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
        FROM #sAgentList ta
            INNER JOIN dbo.mAgent a WITH (NOLOCK)
                ON ta.wAgentCodeIn = a.wAgentCodeIn
            LEFT JOIN cteLineGrpOutside lgo
                ON a.wLineGrp = lgo.wLineGrp
        WHERE (a.wType = 'AGENT')
              AND (a.wAgentLevel >= 2)
              AND (a.wIsShareGrp != 'Y')
              AND lgo.wLineGrp IS NULL),
         cteAllCreditTran
    AS (SELECT ect.RowID,
               ect.wStatus,
               ect.wCapitalAmt,
               ect.wAgentCodeIn
        FROM #sAgentList ta
            INNER JOIN dbo.eCreditTran AS ect WITH (NOLOCK)
                ON ta.wAgentCodeIn = ect.wAgentCodeIn
        WHERE ect.wStatus = 'O'
              AND
              (
                  ect.wCapitalAmt > 0
                  OR ect.wForeignCapitalAmt > 0
              )

         -- UNION ALL

         -- SELECT vct.RowID, vct.wStatus, vct.wCapitalAmt, vct.wAgentCodeIn 
         -- FROM #sAgentList ta
         -- INNER JOIN arch.vwCreditTran AS vct WITH (nolock) ON ta.wAgentCodeIn = vct.wAgentCodeIn
         -- WHERE vct.wStatus ='O' AND vct.wCapitalAmt > 0
         ),
         cteView
    AS (SELECT a.RowID,
               a.wAgentCodeIn,
               a.wAgentCode,
               a.wAgentCode_Old,
               a.wCName,
               a.wEName,
               a.wSex,
               a.wNationality,
               a.wBirthDate,
               a.wIDType,
               a.wIDNo,
               a.wStatus,
               a.wType,
               a.wUpdDt,
               a.wTel,
               ac.wCardNo,
               ct.wCapitalAmt,
               a.wAccountType,
               ta.wAccountTypeName AS wAccountTypeName,
               a.wLineGrp,
               wViewGrp = ISNULL(a.wViewGrp, ''),
               ISNULL(aBoss.wBossTel, '') AS wBossTel
        FROM #sAgentList ta
            INNER JOIN dbo.mAgent AS a
                ON ta.wAgentCodeIn = a.wAgentCodeIn
            LEFT OUTER JOIN cteAllCreditTran AS ct
                ON ta.wAgentCodeIn = ct.wAgentCodeIn
            LEFT OUTER JOIN dbo.mAgentCard AS ac
                ON a.wAgentCodeIn = ac.wAgentCodeIn
                   AND ac.wStatus = 'A'
                   AND ac.wType = 3
            LEFT JOIN cteBossAndOwnerTel aBoss
                ON a.wAgentCodeIn = aBoss.wAgentCodeIn
         --LEFT JOIN
         --	mLookUp on mLookUp.wCode = a.wAccountType
         --WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'
         )
    SELECT RowID,
           wAgentCodeIn,
           wAgentCode,
           wAgentCode_Old,
           wCName = LEFT(wCName,1) + REPLICATE ('?', LEN(wCName) - 1),
           wEName = LEFT(wEName,1) + REPLICATE ('?', LEN(wEName) - 1),
           wSex,
           wNationality,
           wBirthDate,
           wIDType,
           wIDNo = '?',
           wStatus,
           wType,
           wUpdDt,
           wTel = REPLICATE ('?', LEN(wTel)),
           wCardNo,
           wCapitalAmt,
           wAccountType,
           wAccountTypeName,
           wLineGrp,
           wViewGrp,
           wBossTel = REPLICATE ('?', LEN(wBossTel))
    FROM cteView
    --WHERE ((wAgentCode = @pAgentCode AND wStatus = 'A' AND wType = 'AGENT') OR ISNULL(@pAgentCode, '') = '')
    --	AND (wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
    --	AND (wUpdDt >= @pUpdDt OR @pUpdDt IS NULL)		
    ORDER BY wAgentCode;

    spExit:
    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;
END;
GO
