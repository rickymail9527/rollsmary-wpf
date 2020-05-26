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
	DECLARE @sAgentCodeIn VARCHAR(14)
	SELECT 
		@sAgentCodeIn = AgentCodeIn 
	FROM 
		dbo.CreditControlNoticeActionLog ccn WITH (NOLOCK)
	WHERE
		ccn.CreditControlNoticeRID = @pRowID
	AND
		ccn.UUID = @pUUID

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
			ccn.UpdDT,
			CASE WHEN a.AuthRowID IS NULL THEN a.AgentRowID ELSE a.AuthRowID END AS AuthRowID,
			CASE WHEN a.AuthRowID IS NULL THEN a.wCName ELSE a.AuthName END AS AuthName,
			CASE WHEN a.AuthRowID IS NULL THEN 'OWNER' ELSE a.AuthIdentity END AS AuthIdentity
		FROM
			dbo.CreditControlNoticeActionLog ccn WITH (NOLOCK)
		LEFT JOIN
			(SELECT
				TOP 1
					a.RowID AS AgentRowID,
					a.wAgentCodeIn,
					a.wCName,
					a.wNickName,
					a.wAgentCode_Display,
					auth.RowID AS AuthRowID,
					auth.wCName AS AuthName,
					auth.wAuthIdentity AS AuthIdentity,
					CASE auth.wAuthIdentity WHEN 'MDBOSS' THEN 2 WHEN 'BOSS' THEN 1 ELSE 0 END selectedPriority
			FROM
				RollsMary.dbo.mAgent AS a WITH (NOLOCK) 
			LEFT JOIN
				RollsMary.dbo.mAgent AS auth WITH (NOLOCK)
			ON
				auth.wUpLvlAgentCodeIn = a.wAgentCodeIn 
			AND 
				auth.wType = 'AUTH'
			AND
				auth.wStatus = 'A'
			AND
				auth.wAuthIdentity IN ('MDBOSS', 'BOSS', 'OWNER')
			WHERE 
				a.wAgentCodeIn = @sAgentCodeIn
			ORDER BY selectedPriority DESC
			) a
		ON
			ccn.AgentCodeIn = a.wAgentCodeIn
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
