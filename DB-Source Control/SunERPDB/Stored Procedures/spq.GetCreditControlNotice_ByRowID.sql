SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNotice_ByRowID]
(
	/*		
		版面: 聯絡紀錄 - 通報紀錄 POPUP

		exec spq.GetCreditControlNotice_ByRowID 10000000010034

	*/
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 	
	@sRowID	    BIGINT = @pRowID
	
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
		RecType					VARCHAR(15)
        
	);
	SELECT * FROM @sRtnLst return
	--*/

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
			ccn.RecType
		FROM dbo.CreditControlNotice ccn
		LEFT JOIN RollsMary.dbo.mUsr usr
			ON ccn.UpdBy = usr.RowID  
		LEFT JOIN RollsMary.dbo.musr usr2
			ON ccn.ApprovedBy = usr2.RowID 
		WHERE ccn.RowID = @sRowID
	
END



GO
