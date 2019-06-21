CREATE  PROCEDURE [spq].[GetRptAgentTempCredit](
	/*
		版面:報表->借貸批額->代理臨時批額報表
		備註:						@ExportExcelReport function
	*/
	@pAgentCodeIn    VARCHAR(14),
	@pCurrCode   VARCHAR(3),
	@pStatus    CHAR(1)=' ',
	@pCreditStartDate DATE,
	@pCreditEndDate  DATE
)
AS
BEGIN

	SET NOCOUNT ON;

	SET @pAgentCodeIn =  ISNULL(@pAgentCodeIn,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');

	--代理名稱	貨幣	公司名稱	開始日期	結束日期	狀態	U可簽額(萬)		經手人	備註

    SELECT a.wCName AS wAgentName,c.wCurrCode AS wCurrCode, cu.wCName AS wCapitalCurrCName, m.wCName AS wCompName, c.wCreditStartDate, c.wCreditEndDate,
		 c.wStatus,  c.wCreditCapitalAmt, c.wURemark, c.wRemark, u.wCName AS  wUpdByName  
		FROM [dbo].[eCreditTranPreset] AS c INNER JOIN
			 [dbo].[mAgent]  AS a ON c.wAgentCodeIn = a.wAgentCodeIn INNER JOIN
			 [dbo].[mCompany] AS m ON c.wCompNo = m.wCompNo  LEFT OUTER JOIN
			 [dbo].[mUsr] AS u ON c.wUpdBy = u.RowID	LEFT JOIN
			 [dbo].[mCurrency] cu ON cu.wCurrCode = c.wCurrCode
		WHERE (@pAgentCodeIn  = '' OR c.wAgentCodeIn = @pAgentCodeIn) AND
			  (@pCurrCode = '' OR c.wCurrCode =  @pCurrCode) AND
			  (@pStatus = '' OR c.wStatus = @pStatus) AND
			  (@pCreditStartDate IS  NULL OR @pCreditStartDate <= wCreditStartDate) AND
			  (@pCreditEndDate IS  NULL OR @pCreditEndDate >= wCreditEndDate)


END



GO


