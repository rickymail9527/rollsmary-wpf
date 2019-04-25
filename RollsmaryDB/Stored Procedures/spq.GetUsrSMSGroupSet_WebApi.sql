SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrSMSGroupSet_WebApi]
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllUsrSMSGroupSet AS (
		SELECT RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus FROM dbo.eUsrSMSGroupSet AS eusgs WITH (nolock)
		--UNION ALL
		--SELECT RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus FROM arch.vwUsrSMSGroupSet AS vusgs WITH (nolock)
	)
	SELECT usgs.* , usg.wSeq
	FROM cteAllUsrSMSGroupSet usgs
	INNER JOIN (SELECT DISTINCT wSMSGrp, wSeq FROM dbo.mUsrSMSGroup) usg
	ON usgs.wSMSGrp = usg.wSMSGrp
	WHERE (wAgentCodeIn = @pAgentCodeIn AND ISNULL(@pCustomerRid,'') = '')
	OR (wCustomerRid = @pCustomerRid AND ISNULL(@pAgentCodeIn,'') = '')
	ORDER BY usg.wSeq
	
END


GO
