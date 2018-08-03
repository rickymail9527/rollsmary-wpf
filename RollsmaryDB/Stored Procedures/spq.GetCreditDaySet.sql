SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditDaySet]
/*
	IOU Credit Day Setting
*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT wLocation
	,wAgentType
	,wCurrCode
	,wRollSource
	,wCreditDay
	,wIsDefault 
	FROM dbo.mCreditDaySet cds

END
GO
