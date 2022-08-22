SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetEventRule]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT 
	RowID
	,wName
	,wDesc
	,wStatus
	,wGiftType 
	FROM dbo.mEventRule mer
	WHERE mer.wStatus = 'A'

END
GO
