SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetPreferenceDeptOptionList](
     @pType VARCHAR(15) = ''
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
	@sType VARCHAR(15) = @pType;


    SELECT 
	wCode AS DeptCode,
	wTitle AS DeptTitle
	FROM RollsMary.dbo.mLookUp mlu
	WHERE (@pType ='' OR (mlu.wType = @sType))  
	AND wActive = 'A'

END


GO
