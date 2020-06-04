SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactChart]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201506',''
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		wTtlResponse		INT,
		wTtlNoResponse	INT,
		wReceiveCall	INT,
        wOtherPplReceiveCall				INT,
		wTextReplay	INT,
		wNoReceiveCall INT,
		wCannotConnect	INT,
		wShutDown	INT,
		wEmptyNo	INT,
		wVoiceMessage	INT,
        
	);
	SELECT * FROM @sRtnLst
	*/
	--DECLARE 
	--	@wTtlResponse AS INT,
	--	@wTtlNoResponse AS INT,
	--	@wReceiveCall AS INT ,
	--	@wOtherPplReceiveCall AS INT ,
	--	@wTextReplay AS INT,
	--	@wNoReceiveCall AS INT ,
	--	@wCannotConnect AS INT,
	--	@wShutDown AS INT ,
	--	@wEmptyNo AS INT,
	--	@wVoiceMessage AS INT
	;With cteAllCreditControlContact AS (
		SELECT RowID, wResponseStatus, wAgentCodeIn FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wResponseStatus, wAgentCodeIn FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT 
		wTtlResponse =  SUM(CASE WHEN wResponseStatus = 'ReceiveCall' OR  wResponseStatus = 'OtherPplReceiveCall' OR wResponseStatus = 'TextReplay'  THEN 1 ELSE 0 END ),
		wTtlNoResponse =  SUM(CASE WHEN wResponseStatus != 'ReceiveCall' and  wResponseStatus !=  'OtherPplReceiveCall' AND  wResponseStatus != 'TextReplay'  THEN 1 ELSE 0 END ),
		wReceiveCall = SUM(CASE WHEN wResponseStatus = 'ReceiveCall'  THEN 1 ELSE 0 END ),
		wOtherPplReceiveCall = SUM(CASE WHEN wResponseStatus = 'OtherPplReceiveCall'  THEN 1 ELSE 0 END ),
		wTextReplay = SUM(CASE WHEN wResponseStatus = 'TextReplay'  THEN 1 ELSE 0 END ),
		wNoReceiveCall = SUM(CASE WHEN wResponseStatus = 'NoReceiveCall'  THEN 1 ELSE 0 END ),
		wCannotConnect = SUM(CASE WHEN wResponseStatus = 'CannotConnect'  THEN 1 ELSE 0 END ),
		wShutDown = SUM(CASE WHEN wResponseStatus = 'ShutDown'  THEN 1 ELSE 0 END ),
		wEmptyNo = SUM(CASE WHEN wResponseStatus = 'EmptyNo'  THEN 1 ELSE 0 END ),
		wVoiceMessage = SUM(CASE WHEN wResponseStatus = 'VoiceMessage'  THEN 1 ELSE 0 END )
	FROM 
		cteAllCreditControlContact
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
	AND 
		ISNULL(wResponseStatus,'') != ''
	

END




GO
