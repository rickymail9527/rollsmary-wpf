SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentSMSByMessageId]
(
	/*
	   Finance App
	   10.6 Get Agent SMS By MessageId  訊息功能-訊息內容

		EXEC [apiGet].[Finance_GetAgentSMSByMessageId]  '10000000047107', '1000010016', '+853-63007733'
	*/

	@pMessageId			VARCHAR(14),
	@pAgentCodeIn		VARCHAR(14),
	@pTel	  			VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--/* Checking Parm */
	--IF (SELECT COUNT(esd.RowID) FROM RollsMary.dbo.eSMSDtl esd WHERE esd.wTel = @pTel) < 1
	--BEGIN
	--	SET @pErrCode = 8004;
	--	SET @pErrMsg = 'ERR_TEL_NOT_EXISTS';
	--	RAISERROR(@pErrMsg,16,1);
	--END	

	SELECT TOP 1 esms.RowID AS MessageID,
		esms.wMessage,
		esms.wSendDateTime,
		esd.wAgentCodeIn,
		mUSG.wDesc,
		esd.wTel
	FROM RollsMary.dbo.eSMS esms 
	LEFT JOIN RollsMary.dbo.eSMSDtl esd ON esd.wRefRowID = esms.RowID 
	LEFT JOIN dbo.FinanceAppsSMS fas ON esms.RowID = fas.MessageId
	LEFT JOIN RollsMary.dbo.mUsrSMSGroup mUSG ON esms.wType = mUSG.wSMSType
	WHERE esms.RowID = @pMessageId AND esd.wTel = @pTel AND esd.wAgentCodeIn = @pAgentCodeIn
	
END


GO
