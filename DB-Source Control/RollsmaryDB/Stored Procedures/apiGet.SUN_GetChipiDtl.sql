SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetChipiDtl]
(	
	/*
	SUN Apps 2016, 
	1.16  Get CHIPI Detail (存單明細)
	exec  [apiGet].[SUN_GetChipiDtl] '1000010180','HKD',''
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(6)='',
	@pYearMth varchar(6)=''
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sLastYearMth VARCHAR(6), @sLastYearMth2 VARCHAR(6)
	if isnull(@pYearMth,'')=''
	begin		
		--set @pYearMth =convert(varchar (6), getdate(), 112) 
		--2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
		SELECT @pYearMth = msp.wYear + msp.wMonth
		FROM dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND getdate() BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	END

    IF ISNULL(@pYearMth,'')<>''
	BEGIN
	 SET @sLastYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, -1, CAST(@pYearMth+'01' AS DATETIME2)) AS DATETIME2), 112)
	 SET @sLastYearMth2 = CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, -2, CAST(@pYearMth+'01' AS DATETIME2)) AS DATETIME2), 112)
	END 

	SELECT 
	'TT_TRAN_TYPE' AS wprocess_type_TT,
	ct.wTranType,
	ct.wCurDateTime,
	'TT_COMPANY' AS wcompany_no_TT,
	ct.wCompNo,
	c.wCName as wCompCName,
	ct.wDepositor,
	ct.wRefNo,
	'TT_CURRENCY' AS  wcurrency_code_TT,
	ct.wCurrCode,
	ct.wCashChip,
	ct.wRemark
	FROM eChipTran ct
	INNER JOIN mCompany c
	ON c.wCompNo = ct.wCompNo
	INNER JOIN mSettlePeriod s
	ON s.wPeriodCodeIn = ct.wPeriodCodeIn
	where (ct.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND (ISNULL(ct.wCurrCode,'') = @pCurrCode OR @pCurrCode = '')
	--AND ((s.wYear = SUBSTRING(@pYearMth, 0, 4) AND s.wMonth = SUBSTRING(@pYearMth, 4, 2)) OR @pYearMth='')
	AND (s.wYear + s.wMonth IN (@pYearMth, @sLastYearMth, @sLastYearMth2) OR @pYearMth='')
	AND ct.wType = 'I' 
	--AND ct.wStatus ='O'


END


GO
