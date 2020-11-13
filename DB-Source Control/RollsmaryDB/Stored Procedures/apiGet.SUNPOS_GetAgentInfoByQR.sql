SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [apiGet].[SUNPOS_GetAgentInfoByQR]
(
    -- exec [apiGet].[BTM_GetAgentInfoByQR] '10000000010187'
	--2020-08-07 Agent的wAuSunTrip,wAuShopping,wAuRest 要為true
    @pAgentCodeIn BIGINT -- (必填)
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

	DECLARE @sFailLockTime INT
	DECLARE @sAuSuntrip BIT = 0
	DECLARE @sAuShopping BIT = 0
	DECLARE @sAuRest BIT = 0
	DECLARE @sIVRLocked BIT = 0

	SELECT  @sFailLockTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_LOCK_TIME'	--超過指定時間 y 分鐘 
	DECLARE @sGetCurDateTime DATETIME2(7)= dbo.fnUTC8Now()
	
	IF (SELECT COUNT(1) 
		FROM dbo.eApiAuthTranDtl eaatd WITH(NOLOCK)
		INNER JOIN dbo.eApiAuthTran eaat
			ON eaatd.wRefRowID = eaat.RowID
		AND eaat.wStatus != 'C'
		WHERE 
			eaatd.wStartDateTime >= DATEADD(MINUTE,@sFailLockTime * -1,@sGetCurDateTime)
			AND eaatd.wProcessID = 'ACCOUNT_LOCK'
			AND (eaat.wAgentCodeIn = @sAgentCodeIn OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn)
			AND eaat.wType != 'IPAD3BO'
		) > 0
	BEGIN				
		SET @sIVRLocked = 1
	END	
	
	SELECT 
		@sAuSuntrip = SUM(IIF(maaa.wAuTypeCode = 'AU_SUN_TRIP' AND maaa.wValue = 'Y', 1, 0)),  
		@sAuShopping = SUM(IIF(maaa.wAuTypeCode = 'AU_SHOPPING' AND maaa.wValue = 'Y', 1, 0)),  
		@sAuRest = SUM(IIF(maaa.wAuTypeCode = 'AU_SIGNTHE_BILL' AND maaa.wValue = 'Y', 1, 0))
	FROM dbo.mAgentAuthAccess maaa
	WHERE maaa.wAgentCodeIn = @sAgentCodeIn
	GROUP BY maaa.wAgentCodeIn

    SELECT wAgentCodeIn = CASE WHEN wType = 'AGENT' THEN wAgentCodeIn ELSE wUpLvlAgentCodeIn END ,
		   wAgentCodeIn_Auth = CASE WHEN wType = 'AGENT' THEN '' ELSE wAgentCodeIn END ,
           wAgentCode,
           wType,
           wCName,
		   wAuSunTrip = CAST(IIF(wType = 'AGENT',1,@sAuSuntrip) AS BIT),
		   wAuShopping = CAST(IIF(wType = 'AGENT',1,@sAuShopping) AS BIT),
		   wAuRest = CAST(IIF(wType = 'AGENT',1,@sAuRest) AS BIT),
		   wOutLine = CAST(IIF(wLineGrp IN ('O', 'Q','U', 'V', 'JZU', N'舊01N', N'舊R', N'舊S1708') OR wShareGrp IN ('O', 'Q','U', 'V', 'JZU', N'舊01N', N'舊R', N'舊S1708'), 1, 0) AS BIT),
		   wIVRLocked = @sIVRLocked
    FROM dbo.mAgent
    WHERE wAgentCodeIn = @sAgentCodeIn;

END;
GO
