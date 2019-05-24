
CREATE PROCEDURE  [apiGet].[SUN_GetAgentSMSByPhoneNoBySequence]
(	
	/*
	Uo Apps 2015, 
	7.5   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
	*/
	--  exec apiGet.SUN_GetAgentSMSByPhoneNoBySequence '853', '66663300', NULL, NULL, 100, '', '', 0 , ''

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
		eSMS sh WITH (NOLOCK)
		INNER JOIN eSMSDtl sd WITH (NOLOCK) ON sh.RowID =sd.wRefRowID
		INNER JOIN mCompany c WITH (NOLOCK) ON c.wCompNo = sh.wCompNo		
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