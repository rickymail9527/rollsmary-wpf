SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByTelNo]
(
    @pTel AS VARCHAR(20),
    @pDialCode AS VARCHAR(5)

--EXEC [test].[GetAgentByTelNo] '24111112','86'
--EXEC [spq].[GetAgentByTelNo] '24111112','86'

--2020-06-15 OP#38759 Rollsmary Caller Display 顯示次序&黑卡客人要用紅色標示
--2020-06-24 OP#38759 Fix 排序問題										  
)
AS
BEGIN
    SET NOCOUNT ON;
    /*		
	DECLARE @RESULT TABLE(
		wAgentCodeIn VARCHAR(14) NOT NULL, 
		wReferrerProfileRid BIGINT,
		wCName NVARCHAR(50),
		wEName NVARCHAR(40),
		wAgentCode NVARCHAR(20) NOT NULL, 
		wAgentCode_Src NVARCHAR(20), 
		wAgentCode_Old NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wUpLvlAgentCodeIn VARCHAR(14),
		wType VARCHAR(50),
		wSeq INT NOT NULL,
		wIVRPwd VARCHAR(64),
		wAuthIdentity VARCHAR(10),
		wAccountType VARCHAR(10)
	)
	Select * from @RESULT
	*/

    CREATE TABLE #SeqTableList
    (
        wAccountType VARCHAR(10),
        wSeq INT
    );

    INSERT INTO #SeqTableList
    (
        wAccountType, wSeq
    )
    VALUES
    ('S02', 0),
    ('G06', 1),
    ('A04', 2),
    ('S01', 3),
    ('G05', 4),
    ('A03', 5),
    ('G04', 6),
    ('G03', 7),
    ('G02', 8),
    ('A02', 9),
    ('G01', 10),
    ('A01', 11),
    ('N01', 12);

    DECLARE @sValue NVARCHAR(300);

    SELECT @sValue = wValue
    FROM dbo.mSysTable WITH (NOLOCK)
    WHERE wItemCode = 'IS_ENABLE_IVR_APPSIP'

    -- Find All Agent & Auth which tel no is same as parameter
    ;
    WITH cteAllUsrSMSTel
    AS (SELECT wReferrerProfileRID AS wReferrerProfileRid,
               wAgentCodeIn,
               wTel,
               wDialCode
        FROM dbo.eUsrSMSTel AS eust WITH (NOLOCK)
        WHERE eust.wTel = @pTel
              AND eust.wDialCode = @pDialCode
              AND eust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
              AND eust.wStatus <> 'T'
        UNION

        --APP的Caller in是pDialCode為空，pTel為wSIPNumber, 因為 lev 不能提供 dial_code 俾 A&J, 頭三位數字prefix 可能被裁掉, 所以加 or 891 prefix
        SELECT 0 AS wReferrerProfileRid,
               mas.wAgentCodeIn,
               mas.wTel,
               mas.wDialCode
        FROM dbo.mAppSIP mas
        WHERE (
                  mas.wSIPNumber = @pTel
                  OR mas.wSIPNumber = CONCAT(@pDialCode, @pTel)
              )
              AND @sValue = 'Y'

    --    UNION ALL

    --    SELECT RowID, wAgentCodeIn, wTel, wDialCode, wSMSGrp
    --     FROM arch.vwUsrSMSTel AS vust WITH ( NOLOCK )
    --     WHERE vust.wTel = @pTel
    --         AND vust.wDialCode = @pDialCode
    --         AND vust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
    )
    SELECT DISTINCT
           a.wAgentCodeIn,
           CAST(0 AS BIGINT) AS wReferrerProfileRid,
           a.wCName,
           a.wEName,
           a.wAgentCode,
           a.wAgentCode_Src,
           a.wAgentCode_Old,
           a.wAgentCode_Display,
           a.wUpLvlAgentCodeIn,
           a.wType,
           0 AS wSeq,
           a.wIVRPwd,
           a.wAccountType,
           ISNULL(st.wSeq, 99) AS Seq,
           --IIF(ISNULL(st.wSeq,'')='',13,st.wSeq) AS Seq,
           (CASE
                WHEN ISNULL(a.wAuthIdentity, '') = '' THEN
                    CASE
                        WHEN a.wType = 'AGENT' THEN
                            'OWNER'
                        ELSE
                            a.wType
                    END
                ELSE
                    a.wAuthIdentity
            END
           ) AS wAuthIdentity,
           a.wSort1,
           a.wSort2,
           a.wSort3,
           IDENTITY(INT, 1, 1) AS wRealSeq
    INTO #sUsrSMSTelList
    FROM cteAllUsrSMSTel ust WITH (NOLOCK)
        INNER JOIN dbo.mAgent a
            ON ust.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN #SeqTableList st
            ON st.wAccountType = a.wAccountType
    WHERE a.wStatus = 'A'
          AND
          (
              a.wType = 'AGENT'
              OR
              (
                  a.wType = 'AUTH'
                  AND a.wAuthIdentity IN ( 'BOSS', 'OWNER', 'AUTH' )
              )
          )
    ORDER BY a.wSort1,
             a.wSort2,
             a.wSort3,
             a.wType;

    -- Find Relate Agent base on Auth-wUpLvlAgentCodeIn
    INSERT INTO #sUsrSMSTelList
    SELECT DISTINCT
           a.wAgentCodeIn,
           CAST(0 AS BIGINT) AS wReferrerProfileRid,
           a.wCName,
           a.wEName,
           a.wAgentCode,
           a.wAgentCode_Src,
           a.wAgentCode_Old,
           a.wAgentCode_Display,
           a.wUpLvlAgentCodeIn,
           a.wType,
           1 AS wSeq,
           a.wIVRPwd,
           a.wAccountType,
           ISNULL(st.wSeq, 99) AS Seq,
           --IIF(ISNULL(st.wSeq,'')='',13,st.wSeq) AS Seq,
           (CASE
                WHEN ISNULL(a.wAuthIdentity, '') = '' THEN
                    CASE
                        WHEN a.wType = 'AGENT' THEN
                            'OWNER'
                        ELSE
                            a.wType
                    END
                ELSE
                    a.wAuthIdentity
            END
           ) AS wAuthIdentity,
           a.wSort1,
           a.wSort2,
           a.wSort3
    FROM #sUsrSMSTelList ust
        INNER JOIN mAgent a
            ON ust.wUpLvlAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN #SeqTableList st
            ON st.wAccountType = a.wAccountType
    WHERE ust.wType = 'AUTH'
          AND a.wStatus = 'A'
          AND a.wAgentCodeIn NOT IN
              (
                  SELECT wAgentCodeIn FROM #sUsrSMSTelList
              );

    -- Insert referrer to result temp table
    INSERT INTO #sUsrSMSTelList
    SELECT DISTINCT
           CAST('' AS VARCHAR(14)) AS wAgentCodeIn,
           rp.RowID AS wReferrerProfileRid,
           rp.ReferrerName AS wCName,
           rp.ReferrerName AS wEName,
           '' AS wAgentCode,
           '' AS wAgentCode_Src,
           '' AS wAgentCode_Old,
           '' AS wAgentCode_Display,
           '' AS wUpLvlAgentCodeIn,
           'REFERRER' AS wType,
           2 AS wSeq,
           rp.IVRPwd AS wIVRPwd,
           '' AS wAccountType,
           199 AS Seq,
           '' AS wAuthIdentity,
           '' AS wSort1,
           '' AS wSort2,
           '' AS wSort3
    FROM #sUsrSMSTelList ust
        INNER JOIN SUNERP.dbo.ReferrerProfile rp
            ON ust.wReferrerProfileRid = rp.RowID
    WHERE ust.wType = 'REFERRER'
          AND rp.RecStatus = 'A'

    -------------------------------------
    -- Return the Result
    SELECT wAgentCodeIn,
		   wReferrerProfileRid,
           wCName,
           wEName,
           wAgentCode,
           wAgentCode_Src,
           wAgentCode_Old,
           wAgentCode_Display,
           wUpLvlAgentCodeIn,
           wType,
           wSeq,
           wIVRPwd,
           wAuthIdentity,
           wAccountType
    FROM #sUsrSMSTelList
    ORDER BY Seq,
             wSeq,
             wRealSeq;

    spExit:
    IF OBJECT_ID('tempdb..#sUsrSMSTelList') IS NOT NULL
        DROP TABLE #sUsrSMSTelList;
    IF OBJECT_ID('tempdb..#SeqTableList') IS NOT NULL
        DROP TABLE #SeqTableList;

END;

GO
