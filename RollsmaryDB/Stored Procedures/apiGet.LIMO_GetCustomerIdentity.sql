SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerIdentity]
(	
	-- exec apiGet.LIMO_GetCustomerIdentity '2017-01-01 00:00:00.000'

	@pLstUpdDt	DATETIME
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mai.RowID, mai.wAgentCodeIn, mai.wDeptRid, mai.wType, mai.wValue, mai.wCurDateTime, mai.wUpdBy,
		   CONVERT(DATETIME,mai.wUpdDt) AS wUpdDt, mai.wRemark
	FROM dbo.mAgentIdentity mai 
	WHERE mai.wType = 'HIGHLY_VALUED' AND
		  mai.wUpdDt > @pLstUpdDt
END

GO
