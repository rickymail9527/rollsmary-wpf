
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

	SELECT usgs.* , usg.wSeq
	FROM eUsrSMSGroupSet usgs
	INNER JOIN (SELECT DISTINCT wSMSGrp, wSeq FROM dbo.mUsrSMSGroup) usg
	ON usgs.wSMSGrp = usg.wSMSGrp
	WHERE (wAgentCodeIn = @pAgentCodeIn AND ISNULL(@pCustomerRid,'') = '')
	OR (wCustomerRid = @pCustomerRid AND ISNULL(@pAgentCodeIn,'') = '')
	ORDER BY usg.wSeq
	
END