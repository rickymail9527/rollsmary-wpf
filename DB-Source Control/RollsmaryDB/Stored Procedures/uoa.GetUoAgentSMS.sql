SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[GetUoAgentSMS]
(	
	/*
	Uo Apps 2015, 
	7.3   Get Agent SMS (SMS 查詢)
	*/

	-- exec uoa.GetUoAgentSMS '1000031235', '2014-05-01', '2015-05-30', '', 10
	-- exec uoa.GetUoAgentSMS '1000031235', '2014-05-01', '2015-05-30', 'SMS_IOU', 0

	@pAgentCodeIn	VARCHAR(14),			-- 戶口 (必填)
	@pFromDate		DATETIME2(7),			-- 發送時間 由
	@pToDate		DATETIME2(7),			-- 發送時間 至
	@pSmsType		VARCHAR(50),			-- SMS類型
	@pCompNo		INT,					--公司編號
	@pPageNo		INT = 0,					
	@pPageSize		INT = 100		
)
AS
BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT TOP(@pPageSize) 
		sd.wSendDateTime AS wSendDateTime,
		sh.wType AS wSMSType,
		'' AS wSMSTypeName,       -- where can find the sms type Chinese name?
		sh.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		sm.wMessage AS wMessage
	FROM 
		eSMSMessage sm (NOLOCK)
		INNER JOIN eSMSDtl sd on sm.wLang =sd.wLang AND sm.wRefRowID =sd.wRefRowID 
		INNER JOIN eSMS sh on sh.RowID =sd.wRefRowID
		INNER JOIN mCompany c ON c.wCompNo = sh.wCompNo
		--LEFT JOIN mLookUp t ON t.wCode = sh.wType AND t.w
	WHERE 
		sm.wLang = 'HKG' 
		AND (@pAgentCodeIn = '' OR sd.wAgentCodeIn = @pAgentCodeIn)
		AND (sd.wSendDateTime BETWEEN @pFromDate AND @pToDate)
		AND (@pSmsType = '' OR @pSmsType = sh.wType)
		AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
END
GO
