SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentSMSByPhoneNoBySequence]
(	
	/*
	Uo Apps 2015, 
	7.5   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
	*/
	--  exec apiGet.UO_GetAgentSMSByPhoneNoBySequence '853', '66663300', NULL, NULL, 100, '', '', 0 , ''

	@pDialCode 		VARCHAR(5),				-- Dial Code
	@pTel	  		VARCHAR(20),			-- Telephone No.
	@pFromDate		DATETIME2(7),			-- 發送時間 由
	@pToDate		DATETIME2(7),			-- 發送時間 至
	@pTop			INT = 50,					-- 從發送時間起get最新x條
	@pSmsType		VARCHAR(50),			-- SMS類型
	@pSMSGrp		VARCHAR(50),
	@pCompNo		INT,					-- 公司編號
	@pMessage		NVARCHAR(200)			-- Message Contains xxxx
)
AS
BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
  
	DECLARE @sCount INT 
	DECLARE @sSMSTel VARCHAR(30) 
	SET @sSMSTel ='+' + @pDialCode +'-'+ @pTel
	--------------------------------------------------------------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sTable = 'eSMS';
	SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)

	;With cteAllSMS AS
	(
		Select RowID, wType, wCompNo, wSendType, wMessage from eSMS WITH (nolock)
		UNION ALL
		Select RowID, wType, wCompNo, wSendType, wMessage from arch.vwSMS WITH (nolock) WHERE @sUseArchSMS = 'Y'
	),
	cteAllSMSDtl AS
	(
		Select wAgentCodeIn, wSendDateTime, wRefRowID, wLang, wSendSMS, wTel, wSMSProvider from eSMSDtl WITH (nolock)
		UNION ALL
		Select wAgentCodeIn, wSendDateTime, wRefRowID, wLang, wSendSMS, wTel, wSMSProvider from arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
	),
	cteSunBindingAgentTel AS 
	(
		SELECT DISTINCT 
				wAgentCodeIn,
				('+' + eust.wDialCode +'-'+ eust.wTel) AS wTel
		FROM  RollsMary.dbo.eUsrSMSTel eust 
		WHERE  eust.wSunBinding='Y' AND eust.wSMSGrp='TEL_GRP_TEL' 	
	)
	SELECT  TOP (@pTop)
		sd.wAgentCodeIn,
		sd.wSendDateTime AS wSendDateTime,
		'TT_SMS_TYPE' AS wSMSType_TT,
		sh.wType AS wSMSType,
		'' AS wSMSTypeName,       -- where can find the sms type Chinese name?
		'TT_SMS_GRP' AS wSMSGrp_TT,
		us.wSMSGrp AS wSMSGrp,
		'TT_COMPANY' AS wCompNo_TT,
		sh.wCompNo AS wCompNo,
		sh.RowID AS wMessageId,
		c.wCName AS wCompCName,
		sh.wMessage AS wMessage		
	FROM 
		cteAllSMS sh WITH (NOLOCK)
		INNER JOIN cteAllSMSDtl sd WITH (NOLOCK) ON sh.RowID =sd.wRefRowID
		INNER JOIN mCompany c WITH (NOLOCK) ON c.wCompNo = (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END)	
		INNER JOIN cteSunBindingAgentTel  ctesbat ON ctesbat.wAgentCodeIn=sd.wAgentCodeIn  AND sd.wTel=ctesbat.wTel
		LEFT JOIN dbo.mUsrSMSGroup us WITH (NOLOCK) ON us.wSMSType = sh.wType AND us.wType = 'AGENT'
	WHERE 
		--(sd.wTel like '%'+@sSMSTel +'%')
		sd.wTel = @sSMSTel	-- 2016/11/23 marco, too slow when use like , 宜家Rollsmary應該一次一個Tel, 但Rollex send sms 就有可能一串
		AND (@pFromDate IS NULL OR  @pFromDate < sd.wSendDateTime)
		AND (@pToDate IS NULL OR  @pToDate > sd.wSendDateTime)
		AND (ISNULL(@pSmsType,'') = '' OR @pSmsType = sh.wType)
		AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
		AND (ISNULL(@pMessage,'')='' OR sh.wMessage LIKE N'%'+@pMessage+N'%')	
		AND (ISNULL(@pSMSGrp, '') = '' OR us.wSMSGrp = @pSMSGrp)
		AND (isnull(sd.wSMSProvider,'') !='INT')
		AND (sd.wSendSMS='Y')	  
		AND (isnull(sh.wSendType,'') !='MANAGE')
	ORDER BY sd.wSendDateTime DESC
END

GO
