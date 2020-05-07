SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCheckInRemindComp]
(
	/*
		版面：R#67491,OP#35492 [新會籍] 客人入場提示會籍部SMS

		exec [spq].[GetSMSCheckInRemindComp] 33000000010211
	*/
	@pRollTranNo VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE(
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		AccountTypeName NVARCHAR(50),
		CompNo INT NOT NULL,
		CompCName NVARCHAR(30) NOT NULL,
		InDateTime DATETIME2(7) NOT NULL
	)

	INSERT INTO @sRtn
	(
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    AgentNickName,
	    AccountTypeName,
		CompNo,
	    CompCName,
	    InDateTime
	)
	SELECT ert.wAgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   mlu.wTitle,
		   ert.wCompNo,
		   mc.wCName, 
		   ISNULL(ert.wInDateTime,dbo.fnUTC8Now())
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = ert.wCompNo
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
	WHERE ert.wTranNo = @pRollTranNo

	SELECT *
	FROM @sRtn
END

GO
