SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrSMSGroupList]
	@pType VARCHAR(10)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT wSMSGrp 
	FROM mUsrSMSGroup 
	WHERE wType = @pType 	
	GROUP BY wSMSGrp,wSeq
	ORDER BY wSeq

END


GO
