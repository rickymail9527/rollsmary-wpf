SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSNonStandardLossNoticeSubmission]
(
	@pRowID AS				BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 
			c.wCName AS CompCName,
			nsln.AgentCodeIn,
			a.wCName AS AgentCName,
			a.wAgentCode_Display AS AgentCode_Display,
			nsln.RefNo,
			nsln.Title,
			nsln.Reason,
			lui.Title AS RecTypeTitle,
			nsln.RecDate,
			nsln.CrtTimestamp,
			crt.wCName AS CrtByCName,
			crt.wUsrId AS CrtByUsrID
		FROM
			dbo.NonStandardLossNotice nsln WITH (NOLOCK)
		LEFT JOIN
			RollsMary.dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = nsln.CompNo
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = nsln.AgentCodeIn
		LEFT JOIN 
			dbo.LookUpItem AS lui ON lui.RecType = 'NSLN_REC_TYPE' AND lui.RecCode = nsln.RecType
		LEFT JOIN 
			RollsMary.dbo.mUsr AS crt ON crt.RowID = nsln.CrtBy
		WHERE
			nsln.RowID = @pRowID	
END
GO
