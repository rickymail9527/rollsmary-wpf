SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSMSTotUnreadByTel]
(
		
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode 			VARCHAR(5),
	@pTel	  			VARCHAR(20)	
	
	/*
	   Finance App
	   10.5 Get SMS Total Unread By Tel 訊息功能-獲取未讀訊息總數

	   EXEC [apiGet].[Finance_GetSMSTotUnreadByTel]  '1000010016', '853' , '66663300'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pReturnRID BIGINT;

	SELECT ISNULL(SUM(TotUnreadCnt),0) AS wTotUnreadCnt FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.AgentCodeIn = @pAgentCodeIn AND fasmscb.DialCode = @pDialCode AND fasmscb.Tel = @pTel

END

GO
