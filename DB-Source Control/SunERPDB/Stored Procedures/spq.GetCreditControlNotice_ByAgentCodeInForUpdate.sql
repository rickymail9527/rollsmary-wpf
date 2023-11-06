SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNotice_ByAgentCodeInForUpdate]
(
	/*		
		版面: 聯絡紀錄 - 通報紀錄

		exec spq.GetCreditControlNotice_ByAgentCodeInForUpdate '1000010180', 1, 20

	*/
	@pAgentCodeIn			VARCHAR(14),
	@pPageNum				INT,
	@pPageSize				INT
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE
 --   @pAgentCodeIn			VARCHAR(14) = '1000010180',
	--@pPageNum				INT = 1,
	--@pPageSize				INT = 20
	
	DECLARE 	
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID					BIGINT,
		AgentCodeIn				VARCHAR(14),
		NoticeDate				DATE,	-- 日期
		NoticeTitle				VARCHAR(30), --通報類型
		Response				NVARCHAR(1000), --通報內容 	
		SupervisorSuggestion	NVARCHAR(1000), -- 部門主管建議
		PresidentSuggestion		NVARCHAR(1000), -- 總裁建議
		UpdBy					BIGINT,
		UpdByCName				nvarchar(30), -- 經手人
		CreditFollower			NVARCHAR(30), 信貸跟進人
		RecordCount				INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	;WITH cteCreditControlNotice AS (
		SELECT 
			ccn.RowID,
			ccn.AgentCodeIn,          
			ccn.NoticeDate,
			ccn.NoticeTitle,
			ccn.SupervisorSuggestion,
			ccn.PresidentSuggestion,
			ISNULL(ccn.UpdBy, 0) AS UpdBy,
			ISNULL(usr.wCName, N'') AS UpdByCName,
			ccn.CrtTimestamp,
			CAST(ccn.CrtTimestamp AS Date) AS CrtDate
		FROM dbo.CreditControlNotice ccn
		LEFT JOIN RollsMary.dbo.mUsr usr
			ON ccn.UpdBy = usr.RowID  
		LEFT JOIN RollsMary.dbo.musr usr2
			ON ccn.ApprovedBy = usr2.RowID 

		WHERE @sAgentCodeIn = ccn.AgentCodeIn
	), cteCreditFollow AS (
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			mu.wCName AS UserName
		FROM dbo.AgentFollow af	
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.AgentFollowRid = af.OrgRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN RollsMary.dbo.mUsr mu
			ON afd.UsrRid = mu.RowID	
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
			AND af.AgentCodeIn = @sAgentCodeIn
	), cteResponse AS (
		SELECT ROW_NUMBER() OVER (PARTITION BY cccn.CrtDate ORDER BY ccc.CrtTimestamp desc) AS RowNum, ccc.AgentCodeIn, ccc.Response, CAST(ccc.CrtTimestamp AS DATE) AS CrtDate FROM dbo.CreditControlContact ccc
		INNER JOIN cteCreditControlNotice cccn 
		ON CAST(ccc.CrtTimestamp AS DATE) =  cccn.CrtDate
		WHERE ccc.AgentCodeIn = @sAgentCodeIn
	), tCount AS (
		SELECT AgentCodeIn, COUNT(*) AS RecordCount FROM cteCreditControlNotice
		GROUP BY AgentCodeIn
	)
	--SELECT * FROM cteResponse
	SELECT 
			cccn.RowID,
            cccn.AgentCodeIn,
            cccn.NoticeDate,
            cccn.NoticeTitle,
			ISNULL(cr.Response, '') AS Response,
            cccn.SupervisorSuggestion,
            cccn.PresidentSuggestion,
            cccn.UpdBy,
            cccn.UpdByCName,
			ISNULL(ccf.UserName, '') AS CreditFollower,
            tc.RecordCount 
	FROM cteCreditControlNotice cccn
	LEFT JOIN cteCreditFollow ccf
	ON ccf.AgentCodeIn = cccn.AgentCodeIn
	LEFT JOIN cteResponse cr
	ON cr.AgentCodeIn = cccn.AgentCodeIn
	AND cr.CrtDate = cccn.CrtDate
	AND cr.RowNum = 1
	LEFT JOIN tCount tc 
	ON tc.AgentCodeIn = cccn.AgentCodeIn
	ORDER BY cccn.NoticeDate DESC, cccn.CrtTimestamp DESC
    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;


		   
END



GO
