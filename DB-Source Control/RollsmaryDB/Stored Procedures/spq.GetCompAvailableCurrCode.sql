SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
create PROCEDURE [spq].[GetCompAvailableCurrCode](
	@pCompNo INT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCurrCodeAvailable VARCHAR(50)

	SELECT TOP 1 @sCurrCodeAvailable = mc.wCurrCodeAvailable FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo

	SELECT item AS CurrCode FROM dbo.fnSplit(ISNULL(@sCurrCodeAvailable, ''), ',')
	

END


GO
