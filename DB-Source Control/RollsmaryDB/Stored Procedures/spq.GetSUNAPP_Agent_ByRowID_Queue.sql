SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetSUNAPP_Agent_ByRowID_Queue]
	/*
		版面：Queue裡面獲取Agent的信息來用于射data去一熊後台

		EXEC [spq].[GetSUNAPP_Agent_ByRowID_Queue] 1000049484
	*/
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	-- Agent's wBossTel get from wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER')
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
				SELECT ',' + ISNULL(wTel, '')
    			FROM dbo.mAgent WITH(NOLOCK)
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
	), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT          a.RowID, a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode, a.wCName, a.wEName, a.wSex, a.wAccountType, a.wNationality,
					a.wBirthDate, a.wIDNo, a.wIDType, a.wTel, ac.wCardNo, ct.wCapitalAmt,
					a.wAccountType,
					ISNULL(mLookUp.wTitle, N'') as wAccountTypeName,
					a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
					isnull(aBoss.wBossTel,'') as wBossTel
	FROM              dbo.mAgent AS a LEFT OUTER JOIN
								cteAllCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
								ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
								dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 30
	LEFT JOIN
		cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
	LEFT JOIN
		mLookUp on mLookUp.wCode = a.wAccountType
	WHERE   (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE' AND a.RowID = @pRowId

	COMMIT
END

GO
