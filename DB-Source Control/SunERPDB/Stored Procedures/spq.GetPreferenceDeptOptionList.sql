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

	--DECLARE @sType VARCHAR(15) = @pType;


	SELECT 
               md.wCode AS DeptCode,
               md.wCName AS DeptTitle
              FROM RollsMary.dbo.mDepartment md
		WHERE md.wActive = 'A'
		AND md.wUserLineGrp = '' ORDER BY md.wSeqNo ASC
	

END


GO
