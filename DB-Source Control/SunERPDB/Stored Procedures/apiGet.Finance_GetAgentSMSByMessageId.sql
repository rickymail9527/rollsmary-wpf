SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentSMSByMessageId]
(
	/*
	   Finance App
	   10.6 Get Agent SMS By MessageId  訊息功能-訊息內容

		EXEC [apiGet].[Finance_GetAgentSMSByMessageId]  '10000000019199', '+853-63007733', 'SMS_CREDIT_PRESET'
	
	*/

	@pMessageId			VARCHAR(14),
	@pTel	  			VARCHAR(20),
	@pSMSType	  		NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sTable = 'eSMS';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)


	;With cteAllSMS AS
	(
		Select RowID, wType, wCompNo, wSendType, 'ROLLSMARY' AS wDB 
		FROM RollsMary.dbo.eSMS WITH (nolock)
		WHERE --wLineGrp = '' AND 
			wType <> 'SMS_ONETIME_PW'
		UNION ALL
		Select RowID, wType, wCompNo, wSendType, 'ROLLSMARY' AS wDB 
		FROM  RollsMary.arch.vwSMS WITH (nolock)
		WHERE @sUseArchSMS = 'Y' --AND wLineGrp = ''
			AND wType <> 'SMS_ONETIME_PW'
		UNION ALL
		SELECT RowID, s.[Type] AS wType, s.CompNo AS wCompNo, s.SendType AS wSendType, 'SUNERP' AS wDB 
		FROM SUNERP.dbo.SMS AS s WITH (nolock)
		WHERE --s.LineGrp = '' AND 
			s.[Type] <> 'SMS_ONETIME_PW'
	),
	cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wLang, wSendDateTime, wAgentCodeIn, wTel, wSMSProvider, wSendSMS, 'ROLLSMARY' AS wDB 
		FROM RollsMary.dbo.eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wLang, wSendDateTime, wAgentCodeIn, wTel, wSMSProvider, wSendSMS, 'ROLLSMARY' AS wDB 
		FROM  RollsMary.arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
		UNION ALL
        Select RowID, RefRowID AS wRefRowID, Lang AS wLang, SendDateTime AS wSendDateTime, 
			AgentCodeIn AS wAgentCodeIn, Tel AS wTel, SMSProvider AS wSMSProvider, SendSMS AS wSendSMS, 'SUNERP' AS wDB 
		FROM SUNERP.dbo.SMSDtl WITH (nolock)
	),
	cteSMSMessage AS 
	(
		SELECT esm.RowID,esm.wRefRowID,esm.wLang,esm.wMessage, 'ROLLSMARY' AS wDB FROM  RollsMary.dbo.eSMSMessage esm
		UNION ALL
		SELECT sm.RowID,sm.RefRowID AS wRefRowID,sm.Lang AS wLang,sm.[Message] AS wMessage, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm
	), cteTopByGrpSMS AS
	(
		SELECT 
			sd.wAgentCodeIn,
			sd.wSendDateTime AS wSendDateTime,
			sd.wTel,
			sh.wType AS wSMSType,
			'' AS wSMSTypeName,       -- where can find the sms type Chinese name?
			us.wSMSGrp AS wSMSGrp,
			(CASE WHEN sh.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN 9990 ELSE (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) END) AS wCompNo,
			sh.RowID AS wMessageId,
			(CASE WHEN sh.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN N'戶口理財' ELSE c.wCName END) AS wCompCName,
			esm.wMessage AS wMessage		
		FROM 
			cteAllSMS sh WITH (NOLOCK)
			INNER JOIN cteAllSMSDtl sd WITH (NOLOCK) ON sh.RowID =sd.wRefRowID AND sd.wDB = sh.wDB
			INNER JOIN cteSMSMessage esm ON sh.RowID = esm.wRefRowID AND sd.wLang = esm.wLang AND esm.wDB = sd.wDB
			INNER JOIN RollsMary.dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END)		
			LEFT JOIN RollsMary.dbo.mUsrSMSGroup us WITH (NOLOCK) ON us.wSMSType = sh.wType AND us.wType = 'AGENT'
		WHERE 
			--(sd.wTel like '%'+@sSMSTel +'%')
			sd.wTel = @pTel	-- 2016/11/23 marco, too slow when use like , 宜家Rollsmary應該一次一個Tel, 但Rollex send sms 就有可能一串
			AND (isnull(sd.wSMSProvider,'') !='INT')
			AND (sd.wSendSMS='Y')
			AND (isnull(sh.wSendType,'') !='MANAGE')
			AND sh.RowID = @pMessageId
			AND sh.wType = @pSMSType
		GROUP BY sd.wAgentCodeIn, sd.wSendDateTime, sh.wType, us.wSMSGrp, sh.wCompNo, sh.RowID, c.wCName, esm.wLang, esm.wMessage, sd.wTel
		--ORDER BY sd.wSendDateTime DESC
	)
	SELECT * FROM cteTopByGrpSMS
	
END


GO
