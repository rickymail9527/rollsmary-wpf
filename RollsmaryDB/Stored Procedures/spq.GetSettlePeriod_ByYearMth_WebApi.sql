SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlePeriod_ByYearMth_WebApi]
/*
	版面：Web\Api_For_CRM
	Remark: spq.GetCRMOperateOrForeignPeriod Join mSettlePeriod部分

	EXEC  [spq].[GetSettlePeriod_ByYearMth_WebApi] '201301', '201603'
*/
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)
AS
BEGIN

	SET NOCOUNT ON;

	SELECT wPeriodCodeIn 
		FROM [dbo].[mSettlePeriod]
		WHERE 
			(wYear + wMonth >=  @pFYearMth  and wYear + wMonth <= @pTYearMth);

END

GO
