SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentBasicInfoByAgentCodeIn]
    (
		@pAgentCodeIn BIGINT
    )
AS 
BEGIN	  

	SELECT 
		RowID = a.RowID,
		CompNo = a.wCompNo,
		AgentCode = a.wAgentCode,
		AgentCodeIn = a.wAgentCodeIn,
		CName = ISNULL(a.wCName,''),
		Address =ISNULL(a.wAddress,''),
		AccountType = ISNULL(a.wAccountType,''),
		Status = a.wStatus,
		AgentType = ISNULL(a.wType,''),
		ShareJoinDate = a.wShareJoinDate,
		AgentCode_Old = ISNULL(a.wAgentCode_Old,''),
		Country =ISNULL( a.wCountry,'')
		, AcctTypeTitle =( SELECT wTitle FROM RollsMary.dbo.mLookUp ml WHERE ml.wType='AGENT_ACCT_TYPE'  AND ml.wCode=a.wAccountType)
		, IsManualAgentType = ae.wIsManualAgentType
		FROM RollsMary.dbo.mAgent a 
		LEFT JOIN RollsMary.dbo.mAgentExt ae ON ae.wAgentCodeIn=a.wAgentCodeIn
		WHERE a.wAgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,0)=0
	ORDER BY a.wAgentCodeIn

END;
GO
