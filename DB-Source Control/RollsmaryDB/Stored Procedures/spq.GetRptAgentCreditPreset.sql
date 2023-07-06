SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentCreditPreset](
	/* 
		版面:報表->借貸批額->代理臨時批額報表
		備註:						@ExportExcelReport function
		exec  [spq].[GetRptAgentCreditPreset]  '','','',NULL,NULL,NULL,NULL,'','N'
	*/
	@pAgentCodeIn    VARCHAR(14),
	@pCurrCode   VARCHAR(3),
	@pStatus    CHAR(1),
	@pCreditStartDateFm DATE,--開始日期 從
	@pCreditStartDateTo DATE,--開始日期 到
	@pCreditEndDateFm  DATE, --結束日期  從
	@pCreditEndDateTo  DATE,  --結束日期  到
	@pLineGrp		NVARCHAR(10),		--20170516 R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN

	SET NOCOUNT ON;

	SET @pAgentCodeIn =  ISNULL(@pAgentCodeIn,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
	SET @pStatus = ISNULL(@pStatus,'');

	--代理名稱	貨幣	公司名稱	開始日期	結束日期	狀態	U可簽額(萬)		經手人	備註

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pCreditStartDateFm)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCreditTranPreset VARCHAR(1);

		SET @sTable = 'eCreditTranPreset';
		SET @sDateTime = @pCreditStartDateFm;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchCreditTranPreset OUTPUT;	--varchar(1)

	;WITH cteAllCreditTranPreset AS (
		SELECT RowID, wCurrCode, wCreditStartDate, wCreditEndDate, wStatus, wCreditCapitalAmt, wURemark, wRemark, wAgentCodeIn,
		wCompNo, wUpdBy
		FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wCurrCode, wCreditStartDate, wCreditEndDate, wStatus, wCreditCapitalAmt, wURemark, wRemark, wAgentCodeIn,
		wCompNo, wUpdBy 
		FROM arch.vwCreditTranPreset AS vctp WITH (nolock) WHERE @sUseArchCreditTranPreset = 'Y'
	)
    SELECT a.wCName AS wAgentName,c.wCurrCode AS wCurrCode, cu.wCName AS wCapitalCurrCName, m.wCName AS wCompName, c.wCreditStartDate, c.wCreditEndDate,
		 c.wStatus,  c.wCreditCapitalAmt, c.wURemark, c.wRemark, u.wCName AS  wUpdByName, u.wUsrId
		FROM cteAllCreditTranPreset AS c INNER JOIN
			 [dbo].[mAgent]  AS a ON c.wAgentCodeIn = a.wAgentCodeIn INNER JOIN
			 [dbo].[mCompany] AS m ON c.wCompNo = m.wCompNo  LEFT OUTER JOIN
			 [dbo].[mUsr] AS u ON c.wUpdBy = u.RowID	LEFT JOIN
			 [dbo].[mCurrency] cu ON cu.wCurrCode = c.wCurrCode
		WHERE (@pAgentCodeIn  = '' OR c.wAgentCodeIn = @pAgentCodeIn) AND
			  (@pCurrCode = '' OR c.wCurrCode =  @pCurrCode) AND
			  (@pStatus = '' OR c.wStatus = @pStatus) AND
			  (@pCreditStartDateFm IS  NULL OR @pCreditStartDateFm <= wCreditStartDate) AND
			  (@pCreditStartDateTo IS NULL OR @pCreditStartDateTo >= wCreditStartDate) AND
			  (@pCreditEndDateFm IS  NULL OR wCreditEndDate >= @pCreditEndDateFm) AND
			  (@pCreditEndDateTo IS NULL OR wCreditEndDate <= @pCreditEndDateTo) AND 
			  (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) AND	--20170516 R#30577 加上wLineGrp處理
			  (a.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND a.wStatus <> 'T'))

END





GO
