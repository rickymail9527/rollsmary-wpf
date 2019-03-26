SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[UOAPP_vwAgent]
 
AS

WITH cteLineGrpOutside AS (
	SELECT 
    	wLineGrp
    FROM
    	mCompanyLineGrp clg
    WHERE
    	clg.wExpireYearMth = '' AND wLineGrp != ''
    GROUP BY
    	wLIneGrp
), cteBossAndOwnerTel AS (
	SELECT
    	a.wAgentCodeIn,
    	wBossTel = ISNULL((
			SELECT STUFF((
			SELECT ',' + ISNULL(mae.wBindingSunAppTel, '')
    		FROM dbo.mAgent WITH(NOLOCK)
			INNER JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = mAgent.wAgentCodeIn
        	WHERE wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER') AND wStatus='A' AND wAgentCode=a.wAgentCode
			FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
		),'')
	FROM 
		dbo.mAgent a WITH (NOLOCK)
    LEFT JOIN
    	cteLineGrpOutside lgo ON a.wLineGrp = lgo.wLineGrp
	WHERE 
		(a.wType = 'AGENT') AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp != 'Y')
    AND
    	lgo.wLineGrp IS NULL
)
    
    
SELECT          a.RowID, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wEName, a.wSex, a.wNationality, 
				a.wBirthDate, a.wIDType, a.wIDNo, a.wStatus, a.wType, a.wUpdDt, a.wTel, ac.wCardNo, ct.wCapitalAmt,
				a.wAccountType,
				ISNULL(mLookUp.wTitle, N'') AS wAccountTypeName,
                a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
                ISNULL(aBoss.wBossTel,'') AS wBossTel
FROM              dbo.mAgent AS a LEFT OUTER JOIN
                            dbo.eCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
                            ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                            dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 3
LEFT JOIN
	cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
LEFT JOIN
	mLookUp ON mLookUp.wCode = a.wAccountType
WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'


GO
