SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactChart]
(
	/*	
	版面: 信貸 - 數據分析 - 聯絡分析 
		exec spq.GetCreditControlContactChart '10000010000'
	*/

	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		TtlResponse		INT,
		TtlNoResponse	INT,
		ReceiveCall	INT,
        OtherPplReceiveCall	INT,
		TextReplay	INT,
		NoReceiveCall INT,
		CannotConnect	INT,
		TurnOff	INT,
		EmptyNo	INT,
		VoiceMessage	INT,
        
	);
	SELECT * FROM @sRtnLst
	*/
	DECLARE @sAgentCodeIn	    varchar(14) = @pAgentCodeIn

	SELECT 
		TtlResponse =  ISNULL(SUM(CASE WHEN ResponseStatus = 'ReceiveCall' OR  ResponseStatus = 'OtherPplReceiveCall' OR ResponseStatus = 'TextReplay'  THEN 1 ELSE 0 END ), 0 ),
		TtlNoResponse = ISNULL( SUM(CASE WHEN ResponseStatus != 'ReceiveCall' and  ResponseStatus !=  'OtherPplReceiveCall' AND  ResponseStatus != 'TextReplay'  THEN 1 ELSE 0 END ), 0),
		ReceiveCall = ISNULL( SUM(CASE WHEN ResponseStatus = 'ReceiveCall'  THEN 1 ELSE 0 END ), 0),
		OtherPplReceiveCall = ISNULL(SUM(CASE WHEN ResponseStatus = 'OtherPplReceiveCall'  THEN 1 ELSE 0 END ),0 ),
		TextReplay = ISNULL(SUM(CASE WHEN ResponseStatus = 'TextReplay'  THEN 1 ELSE 0 END ), 0 ),
		NoReceiveCall = ISNULL(SUM(CASE WHEN ResponseStatus = 'NoReceiveCall'  THEN 1 ELSE 0 END ), 0),
		CannotConnect = ISNULL(SUM(CASE WHEN ResponseStatus = 'CannotConnect'  THEN 1 ELSE 0 END ), 0),
		TurnOff = ISNULL(SUM(CASE WHEN ResponseStatus = 'ShutDown'  THEN 1 ELSE 0 END ), 0),
		EmptyNo = ISNULL(SUM(CASE WHEN ResponseStatus = 'EmptyNo'  THEN 1 ELSE 0 END ), 0),
		VoiceMessage = ISNULL(SUM(CASE WHEN ResponseStatus = 'VoiceMessage'  THEN 1 ELSE 0 END ),0)
	FROM 
		dbo.CreditControlContact
	WHERE 
		AgentCodeIn = @sAgentCodeIn
	AND 
		ISNULL(ResponseStatus,'') != ''
	

END





GO
