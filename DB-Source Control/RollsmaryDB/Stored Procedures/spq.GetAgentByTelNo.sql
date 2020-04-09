SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByTelNo] ( @pTel AS VARCHAR(20),
                                          @pDialCode AS VARCHAR(5) )
AS
BEGIN
    SET NOCOUNT ON;		

	DECLARE @sValue NVARCHAR(300)

	SELECT @sValue = wValue
	FROM dbo.mSysTable WITH(NOLOCK)
	WHERE wItemCode = 'IS_ENABLE_IVR_APPSIP'

	-- Find All Agent & Auth which tel no is same as parameter
    ;WITH    cteAllUsrSMSTel
              AS ( SELECT wAgentCodeIn, wTel, wDialCode
                    FROM dbo.eUsrSMSTel AS eust WITH ( NOLOCK )
                    WHERE eust.wTel = @pTel
                        AND eust.wDialCode = @pDialCode
                        AND eust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
						AND eust.wStatus <>'T'

					UNION

					--APP的Caller in是pDialCode為空，pTel為wSIPNumber, 因為 lev 不能提供 dial_code 俾 A&J, 頭三位數字prefix 可能被裁掉, 所以加 or 891 prefix
					SELECT mas.wAgentCodeIn, mas.wTel, mas.wDialCode
					FROM dbo.mAppSIP mas
					WHERE (mas.wSIPNumber = @pTel OR mas.wSIPNumber = CONCAT(@pDialCode, @pTel)) AND @sValue = 'Y'

                --    UNION ALL

                --    SELECT RowID, wAgentCodeIn, wTel, wDialCode, wSMSGrp
                --     FROM arch.vwUsrSMSTel AS vust WITH ( NOLOCK )
                --     WHERE vust.wTel = @pTel
                --         AND vust.wDialCode = @pDialCode
                --         AND vust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
                 )
        SELECT DISTINCT a.wAgentCodeIn, 
						a.wCName, 
						a.wAgentCode, 
						a.wAgentCode_Src, 
						a.wAgentCode_Old, 
						a.wAgentCode_Display, 
						a.wUpLvlAgentCodeIn, 
						a.wType,
						0 AS wSeq, 
						a.wIVRPwd, 
						(CASE WHEN ISNULL(a.wAuthIdentity, '') = '' THEN 
								CASE WHEN a.wType = 'AGENT' THEN 'OWNER' ELSE a.wType END
                            ELSE a.wAuthIdentity
							END) AS wAuthIdentity,
						a.wSort1, 
						a.wSort2, 
						a.wSort3,
						IDENTITY(int, 1,1) as wRealSeq
            INTO #sUsrSMSTelList
            FROM cteAllUsrSMSTel ust WITH ( NOLOCK )
                INNER JOIN dbo.mAgent a ON ust.wAgentCodeIn = a.wAgentCodeIn
            WHERE a.wStatus = 'A'
                AND ( a.wType = 'AGENT'
                      OR ( a.wType = 'AUTH'
                           AND a.wAuthIdentity IN ( 'BOSS', 'OWNER', 'AUTH' )
                         )
                    )
			Order by a.wSort1, a.wSort2, a.wSort3, a.wType

	-- Find Relate Agent base on Auth-wUpLvlAgentCodeIn
    INSERT INTO #sUsrSMSTelList
			SELECT DISTINCT a.wAgentCodeIn, 
							a.wCName, 
							a.wAgentCode, 
							a.wAgentCode_Src, 
							a.wAgentCode_Old, 
							a.wAgentCode_Display, 
							a.wUpLvlAgentCodeIn, 
							a.wType,
							1 AS wSeq, 
							a.wIVRPwd, 
							(CASE WHEN ISNULL(a.wAuthIdentity, '') = '' THEN 
									CASE WHEN a.wType = 'AGENT' THEN 'OWNER' ELSE a.wType END
								ELSE a.wAuthIdentity
								END) AS wAuthIdentity,
							a.wSort1, 
							a.wSort2, 
							a.wSort3
                FROM #sUsrSMSTelList ust
                    INNER JOIN mAgent a ON ust.wUpLvlAgentCodeIn = a.wAgentCodeIn
                WHERE ust.wType = 'AUTH'
                    AND a.wStatus = 'A'
                    AND a.wAgentCodeIn NOT IN ( SELECT wAgentCodeIn
                                                    FROM #sUsrSMSTelList );

	-------------------------------------
	-- Return the Result
    SELECT wAgentCodeIn, 
			wCName, 
			wAgentCode, 
			wAgentCode_Src, 
			wAgentCode_Old,
			wAgentCode_Display,
			wUpLvlAgentCodeIn,
			wType,
			wSeq,
			wIVRPwd,
			wAuthIdentity
        FROM #sUsrSMSTelList
        ORDER BY wSeq, wRealSeq;

spExit:
	IF OBJECT_ID('tempdb..#sUsrSMSTelList') IS NOT NULL
		DROP TABLE #sUsrSMSTelList
END
 
GO
