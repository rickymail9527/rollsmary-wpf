SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[SearchAgentForSunApp]
	@pSearchText	NVARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;

SELECT  a.wAgentCodeIn ,
        a.wAgentCode_Display ,
        a.wAgentCode_Src ,
        a.wAgentCode_Old ,
        a.wCName ,
        a.wLang1 ,
		Spoken = lu.wTitle,
        a.wAccountType ,
        C.wTitle AS 'AccountType' ,
        '' AS 'Identity' ,
        '' AS 'RelatedAgent' ,
        CASE WHEN a.wSex = 'M' THEN N'男'
             ELSE N'女'
        END AS 'Gender'
FROM    mAgent a (NOLOCK)
        LEFT JOIN mLookUp lu (NOLOCK) ON a.wLang1 = lu.wCode
                                AND lu.wType = 'ACCT_SPOKEN'
        LEFT JOIN mLookUp C (NOLOCK) ON a.wAccountType = C.wCode
                               AND C.wType = 'AGENT_ACCT_TYPE'
WHERE   a.wType = 'AGENT'
        AND a.wStatus = 'A'
        AND ( a.wAgentCode_Old = @pSearchText
              OR a.wAgentCode = @pSearchText
              OR a.wCName = @pSearchText
              OR a.wAgentCodeIn = @pSearchText
            );

END
GO
GRANT EXECUTE ON  [cel].[SearchAgentForSunApp] TO [ITUserSU]
GO
