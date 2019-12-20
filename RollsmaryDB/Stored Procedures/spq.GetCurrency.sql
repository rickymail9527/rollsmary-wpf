SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCurrency](@pCurrCode varchar(3))
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wCurrCode]
      ,[wCName]
      ,[wEName]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM RollsMary.[dbo].[mCurrency] WHERE wCurrCode = @pCurrCode OR RTRIM(LTRIM(ISNULL(@pCurrCode,''))) = ''

END
GO
