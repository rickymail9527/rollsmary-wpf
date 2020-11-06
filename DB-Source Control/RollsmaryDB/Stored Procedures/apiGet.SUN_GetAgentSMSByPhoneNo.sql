SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSMSByPhoneNo]
(	
	/*
	Uo Apps 2015, 
	7.4   Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
	*/
	--  exec apiGet.SUN_GetAgentSMSByPhoneNo '853', '66663300', '2010-08-01', '2016-08-31','', '', 0 , '', 1, 100

	@pDialCode 		VARCHAR(5),				-- Dial Code
	@pTel	  		VARCHAR(20),			-- Telephone No.
	@pFromDate		DATETIME2(7),			-- 發送時間 由
	@pToDate		DATETIME2(7),			-- 發送時間 至
	@pSmsType		VARCHAR(50),			-- SMS類型
	@pSMSGrp		VARCHAR(50),
	@pCompNo		INT,					--公司編號
	@pMessage		NVARCHAR(200),			-- Message Contains xxxx
	@pPageNo		INT = 0,					
	@pPageSize		INT = 100		
)
AS
BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
  
  -- dbml
 -- declare @sRtnList AS TABLE
 -- (
	--wAgentCodeIn	varchar(14),
	--wSendDateTime	datetime2(7),
	--wSMSType_TT		varchar(50),			-- wSMSType Translate type
	--wSMSType		varchar(50), 	
	--wSMSTypeName	nvarchar(50),
	--wSMSGrp_TT		varchar(50),					-- wSMSGrp Translate Type
	--wSMSGrp			varchar(50),
	--wCompNo_TT		varchar(50),			-- wCompNo Translate type
	--wCompNo			int,
	--wCompCName		nvarchar(30),
	--wMessage		nvarchar(4000) NOT null
 -- )  
 -- SELECT * FROM @sRtnList
 -- RETURN
  
	declare @sSMSTel varchar(30) 
	set @sSMSTel ='+' + @pDialCode +'-'+ @pTel

	--------------------------------------------------------------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sTable = 'eSMS';
	SET @sDateTime = @pFromDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)

	;With cteAllSMS AS
	(
		Select RowID, wCurDateTime, wType, wCompNo, wMessage, wSendType from eSMS WITH (nolock)
		UNION ALL
		Select RowID, wCurDateTime, wType, wCompNo, wMessage, wSendType from arch.vwSMS WITH (nolock) WHERE @sUseArchSMS = 'Y'
	),
	cteAllSMSDtl AS
	(
		Select wAgentCodeIn, wRefRowID, wTel, wSendDateTime, wSMSProvider, wSendSMS from eSMSDtl WITH (nolock)
		UNION ALL
		Select wAgentCodeIn, wRefRowID, wTel, wSendDateTime, wSMSProvider, wSendSMS from arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
	)
	SELECT TOP(@pPageSize) 
		--sd.wSendDateTime AS wSendDateTime,
		sd.wAgentCodeIn,
		sh.wCurDateTime AS wSendDateTime,
		'TT_SMS_TYPE' as wSMSType_TT,
		sh.wType AS wSMSType,
		'' AS wSMSTypeName,       -- where can find the sms type Chinese name?
		'TT_SMS_GRP' as wSMSGrp_TT,
		us.wSMSGrp AS wSMSGrp,
		'TT_COMPANY' as wCompNo_TT,
		sh.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		--sm.wMessage AS wMessage
		sh.wMessage AS wMessage		
	FROM 
		cteAllSMS sh with (nolock)
		--eSMSMessage sm WITH (NOLOCK)
		--INNER JOIN (SELECT wLang,wAgentCodeIn,wRefRowID,wSendDateTime FROM eSMSDtl GROUP BY wLang,wAgentCodeIn,wRefRowID,wSendDateTime ) sd  on sm.wLang =sd.wLang AND sm.wRefRowID =sd.wRefRowID 
		--INNER JOIN eSMS sh WITH (NOLOCK) on sh.RowID =sd.wRefRowID
		--INNER JOIN (SELECT wAgentCodeIn, wRefRowID,wSendDateTime FROM eSMSDtl GROUP BY wAgentCodeIn, wRefRowID, wSendDateTime ) sd  on sh.RowID =sd.wRefRowID 
		
		INNER JOIN cteAllSMSDtl sd WITH (NOLOCK) on sh.RowID =sd.wRefRowID
		--INNER JOIN (SELECT max(RowID) as RowID, wRefRowID FROM eSMSDtl where wAgentCodeIn=@pAgentCodeIn GROUP BY wRefRowID) d  on d.RowID=sd.RowID and d.wRefRowID =sd.wRefRowID 
		INNER JOIN mCompany c WITH (NOLOCK) ON c.wCompNo = sh.wCompNo		
		LEFT JOIN dbo.mUsrSMSGroup us WITH (NOLOCK) ON us.wSMSType = sh.wType AND us.wType = 'AGENT'
		--LEFT JOIN mLookUp t ON t.wCode = sh.wType AND t.w
	WHERE 
		--sm.wLang = 'HKG' 
		 --(@pAgentCodeIn = '' OR sd.wAgentCodeIn = @pAgentCodeIn)
	    (sd.wTel like '%'+@sSMSTel +'%')
		--AND (sh.wCurDateTime BETWEEN @pFromDate AND @pToDate)
		AND (sd.wSendDateTime BETWEEN @pFromDate AND @pToDate)
		AND (ISNULL(@pSmsType,'') = '' OR @pSmsType = sh.wType)
		AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
		--AND (ISNULL(@pMessage,'')='' OR sm.wMessage LIKE N'%'+@pMessage+N'%')	
		AND (ISNULL(@pMessage,'')='' OR sh.wMessage LIKE N'%'+@pMessage+N'%')	
		AND (ISNULL(@pSMSGrp, '') = '' OR us.wSMSGrp = @pSMSGrp)
		AND (isnull(sd.wSMSProvider,'') !='INT')
		AND (sd.wSendSMS='Y')	  
		AND (isnull(sh.wSendType,'') !='MANAGE')
	Order by 
		sd.wSendDateTime desc
END


GO
