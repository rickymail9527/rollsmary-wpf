SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerLoginAccountLst]
    (
		@pTel      NVARCHAR(200),
		@pPassword VARCHAR(50)
    )
AS 
    BEGIN

	    SELECT pa.RowID,
		       pa.IsActivatePoker,
			   0 AS MemberID,
			   ISNULL(ma.wType,'') AS AgentType,
			   ISNULL(ma.wAgentCode,'') AS AgentCode,
			   ISNULL(ma.wAgentCodeIn,'') AS AgentCodeIn,
			   CASE WHEN ISNULL(ma.wSex,'M')='M' THEN 0 ELSE 1 END AS Sex,
			   ISNULL(ma.wCName,pa.PokerNickName) AS AgentCName,
			   ISNULL(ma.wEName,'') AS AgentEName,
			   ISNULL(mlu.wTitle,'') AS AccountTypeName,
			   pa.IsActivateAgent AS Active,
			   CASE WHEN pa.IsActivateAgent='Y' THEN 'A' ELSE 'I' END AS ActiveStatus

		FROM dbo.PokerAgent pa
		LEFT JOIN RollsMary.dbo.mAgent ma ON pa.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wCode = ma.wAccountType AND mlu.wType = 'AGENT_ACCT_TYPE' 
		WHERE  pa.Tel = @pTel AND (@pPassword = '' OR pa.Password = @pPassword)
					 
    END;



	

GO
