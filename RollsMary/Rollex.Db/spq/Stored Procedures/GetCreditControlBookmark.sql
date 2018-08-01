
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCreditControlBookmark]
	-- Add the parameters for the stored procedure here
	@pAgentCodeIn VARCHAR(14)
	,-- necessary
	@pType VARCHAR(5) = 'AGENT', -- AGENT | IOU
	@pBookmarkTeam CHAR(1)='A'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	SELECT RowID
		,wCompNo
		,wCageCodeIn
		,wCurDateTime
		,wDate
		,wShift
		,wPeriodCodeIn
		,wType
		,wAgentCodeIn
		,wRefNo
		,wBookmarkStaff
		,wBookmarkTeam
		,wRemark
		,wActive
		,wUpdBy
		,wUpdDt
	FROM eCreditControlBookmark
	WHERE wAgentCodeIn = @pAgentCodeIn 
	AND wType = @pType
	AND wActive = 'A'
	AND wBookmarkTeam = @pBookmarkTeam
END