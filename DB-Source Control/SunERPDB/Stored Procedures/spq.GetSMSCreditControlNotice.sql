SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditControlNotice]
(
	@pRowID AS BIGINT,
	@pUUID AS VARCHAR(30)	
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 
			ccn.CreditControlNoticeRID AS RowID,
			ccn.ApprovalStatus,
			ccn.AgentCodeIn,
			a.wCName AS AgentCName,
			a.wNickName AS AgentNickName,
			a.wAgentCode_Display AS AgentCode_Display,
			ccn.NoticeGrp,
			ISNULL(lui.Title, ccn.NoticeGrp) AS NoticeGrpTitle,
			ISNULL(ntlui.Title,ccn.NoticeTitle) AS NoticeTitle,
			ccn.Notice,
			ccn.ApprovalRemark,
			ISNULL(approver.wCName, N'') AS ApproverName,
			ccn.CrtTimestamp,
			ccn.ApproverSuggestion,
			ccn.SupervisorSuggestion,
			ccn.PresidentSuggestion,
			ccn.UpdDT
		FROM
			dbo.CreditControlNoticeActionLog ccn WITH (NOLOCK)
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = ccn.AgentCodeIn
		LEFT JOIN 
			dbo.LookUpItem AS lui ON lui.RecType = 'CREDIT_NOTICE_GRP' AND lui.RecCode = ccn.NoticeGrp
		LEFT JOIN 
			RollsMary.dbo.mUsr AS approver ON approver.RowID = ccn.ApprovedBy
		LEFT JOIN
			dbo.LookUpItem AS ntlui ON ntlui.RecType = 'CREDIT_NOTICE_TITLE' AND ntlui.RecCode = ccn.NoticeTitle
		WHERE
			ccn.CreditControlNoticeRID = @pRowID
		AND
			ccn.UUID = @pUUID
END
GO
