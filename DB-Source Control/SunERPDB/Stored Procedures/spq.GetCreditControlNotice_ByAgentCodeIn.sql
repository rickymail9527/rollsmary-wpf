SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNotice_ByAgentCodeIn]
(
	/*		
		版面: 聯絡紀錄 - 通報紀錄

		exec spq.GetCreditControlNotice_ByAgentCodeIn '1000010180', 'CASHLOAN', 1, 999

	*/
	@pAgentCodeIn			VARCHAR(14),
	@pRecType				VARCHAR(15), --CREDITCONTROL/CASHLOAN
	@pPageNum				INT,
	@pPageSize				INT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 	
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sRecType			VARCHAR(15) = @pRecType,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID					BIGINT,
		CompNo					INT, 
		CageCodeIn				VARCHAR(14), 
		CrtTimestamp			DATETIME2(7),
    	AgentCodeIn				VARCHAR(14),
		NoticeGrp				VARCHAR(10),
        Notice					nvarchar(max), -- 通報紀錄
		NoticeDate				DATE,	-- 日期
		ApprovalRemark			NVARCHAR(1000), -- 核批備註
		ApprovalStatus			CHAR(1), -- 審批狀態
		ApprovedBy				BIGINT,
		ApproByCName			nvarchar(30), -- 審批人
		UpdBy					BIGINT,
		UpdByCName				nvarchar(30), -- 經手人
		UpdDT					DATETIME2(7),
		NoticeTitle				VARCHAR(30), -- 通報標題 
		ApproverSuggestion		NVARCHAR(1000), -- 審批者建議
		SupervisorSuggestion	NVARCHAR(1000), -- 部門主管建議
		SupervisorStatus		CHAR(1), -- 主管審批狀態
		PresidentSuggestion		NVARCHAR(1000), -- 總裁建議
		IsEdit					CHAR(1), -- 根據recType 判
		RecordCount				INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	;WITH cteCreditControlNotice AS (
		SELECT 
			ccn.RowID,
			ccn.CompNo,
			ccn.CageCodeIn,
			ccn.CrtTimestamp,
			ccn.AgentCodeIn,          
			ccn.NoticeGrp,
			ccn.Notice,
			ccn.NoticeDate,
			ccn.ApprovalRemark,
			ccn.ApprovalStatus,
			ccn.ApprovedBy,
			ISNULL(usr2.wCName, N'') AS ApproByCName,
			ISNULL(ccn.UpdBy, 0) AS UpdBy,
			ISNULL(usr.wCName, N'') AS UpdByCName,
			ccn.UpdDT,
			ccn.NoticeTitle,
			ccn.ApproverSuggestion,
			ccn.SupervisorSuggestion,
			ccn.SupervisorStatus,
			ccn.PresidentSuggestion,
			CASE WHEN ccn.RecType = @sRecType THEN 'Y' ELSE 'N' END AS IsEdit
		FROM dbo.CreditControlNotice ccn
		LEFT JOIN RollsMary.dbo.mUsr usr
			ON ccn.UpdBy = usr.RowID  
		LEFT JOIN RollsMary.dbo.musr usr2
			ON ccn.ApprovedBy = usr2.RowID 
		WHERE ccn.AgentCodeIn = @sAgentCodeIn 
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlNotice
	)
	SELECT 
			cccn.RowID,
			cccn.CompNo,
			cccn.CageCodeIn,
			cccn.CrtTimestamp,
			cccn.AgentCodeIn,
			cccn.NoticeGrp,
			cccn.Notice,
			cccn.NoticeDate,
			cccn.ApprovalRemark,
			cccn.ApprovalStatus,
			cccn.ApprovedBy,
			cccn.ApproByCName,
			cccn.UpdBy,
			cccn.UpdByCName,
			cccn.UpdDT,
			cccn.NoticeTitle,
			cccn.ApproverSuggestion,
			cccn.SupervisorSuggestion,
			cccn.SupervisorStatus,
			cccn.PresidentSuggestion,
			cccn.IsEdit,
			cnt.RecordCount
		   
	FROM cteCreditControlNotice cccn, tCount cnt
	ORDER BY cccn.IsEdit desc,cccn.NoticeDate DESC, cccn.CrtTimestamp DESC
    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;
END



GO
