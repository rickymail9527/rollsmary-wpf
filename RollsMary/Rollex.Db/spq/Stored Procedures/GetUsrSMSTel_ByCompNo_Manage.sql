
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrSMSTel_ByCompNo_Manage]
	@pSMSGrp varchar(50)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT * 
	FROM eUsrSMSTel 
	WHERE dbo.eUsrSMSTel.wSMSGrp = @pSMSGrp
	
END