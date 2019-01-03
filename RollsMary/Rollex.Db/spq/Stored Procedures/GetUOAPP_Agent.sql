CREATE PROCEDURE [spq].[GetUOAPP_Agent]
(
	@pAgentCodeIn	varchar(14),
	@pAgentCode		NVARCHAR(20),
	@pUpdDt			datetime
)
AS
BEGIN
	SET NOCOUNT ON;


	WITH cteLineGrpOutside AS (
		SELECT 
    		wLineGrp
		FROM
    		mCompanyLineGrp clg
		WHERE
    		clg.wExpireYearMth = '' and wLineGrp != ''
		GROUP BY
    		wLIneGrp
	), cteBossAndOwnerTel AS (
		SELECT
    		a.wAgentCodeIn,
    		wBossTel = isnull((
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
	) ,cteView 
    AS(
		SELECT  a.RowID, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wEName, a.wSex, a.wNationality, 
				a.wBirthDate, a.wIDType, a.wIDNo, a.wStatus, a.wType, a.wUpdDt, a.wTel, ac.wCardNo, ct.wCapitalAmt,
				a.wAccountType,
				ISNULL(mLookUp.wTitle, N'') as wAccountTypeName,
				a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
				isnull(aBoss.wBossTel,'') as wBossTel
		FROM    dbo.mAgent AS a LEFT OUTER JOIN
				dbo.eCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
				ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 3
		LEFT JOIN
			cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
		LEFT JOIN
			mLookUp on mLookUp.wCode = a.wAccountType
		WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'
	)
   	SELECT RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType, wUpdDt, wTel, wCardNo, wCapitalAmt
		,wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel
	FROM cteView 
	WHERE ((wAgentCode = @pAgentCode AND wStatus = 'A' AND wType = 'AGENT') OR ISNULL(@pAgentCode, '') = '')
		AND (wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
		AND (wUpdDt >= @pUpdDt OR @pUpdDt IS NULL)
	ORDER BY wAgentCode;
END