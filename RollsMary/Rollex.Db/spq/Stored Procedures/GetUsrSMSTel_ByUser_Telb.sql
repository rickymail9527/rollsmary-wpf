
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
Create PROCEDURE [spq].[GetUsrSMSTel_ByUser_Telb]
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT * 
	FROM eUsrSMSTel 
	WHERE (wAgentCodeIn = @pAgentCodeIn AND ISNULL(@pCustomerRid,'') = '')
	OR (wCustomerRid = @pCustomerRid AND ISNULL(@pAgentCodeIn,'') = '')
	
END