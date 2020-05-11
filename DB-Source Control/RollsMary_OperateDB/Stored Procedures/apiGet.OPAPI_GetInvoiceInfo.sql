SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[OPAPI_GetInvoiceInfo](
/*
	版面: WebAPI.OpAPI
	From Task: OP#14753 [OpsMan Api] 上載客人圖片

	Exec apiGet.OPAPI_GetInvoiceInfo 'YTA101187'
*/
	@pRefNo  AS VARCHAR(20)
)
AS
BEGIN

	SET NOCOUNT ON;
	SELECT wRefNo, wCustCName, wCustomerRID, wStatus
		FROM dbo.eOperateTran
		WHERE wRefNo = @pRefNo ;

END
GO
