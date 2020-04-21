SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	;WITH cteAllCreditControlBookmark AS (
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
		FROM dbo.eCreditControlBookmark AS ecb WITH (nolock)
		UNION ALL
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
		FROM arch.vwCreditControlBookmark AS vcb WITH (nolock)
	)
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
	FROM cteAllCreditControlBookmark
	WHERE wAgentCodeIn = @pAgentCodeIn 
	AND wType = @pType
	AND wActive = 'A'
	AND wBookmarkTeam = @pBookmarkTeam
END


GO
