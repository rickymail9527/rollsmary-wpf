SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[RS_APP_GetDialCode]
	
AS
BEGIN
	
	SET NOCOUNT ON;
   
	SELECT mc.wCname AS CName, mc.wDialCode AS DialCode
	FROM [RollsMary].[dbo].[mCountry] mc
END
GO
