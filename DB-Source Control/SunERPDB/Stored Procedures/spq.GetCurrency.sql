SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCurrency]
(
	@pCurrCode		VARCHAR(3)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
		@sCurrCode		VARCHAR(3) = @pCurrCode

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		CurrCode		VARCHAR(3),
		CName			NVARCHAR(20),
		EName			NVARCHAR(20),
		UpdBy			BIGINT,
		UpdDt			DATETIME2(7)
	)
	--*/

	SELECT 
		RowID,
		wCompNo AS CompNo,
		wCageCodeIn AS CageCodeIn,
		wCurrCode AS CurrCode,
		wCName AS CName,
		wEName AS EName,
		ISNULL(wUpdBy, 0) AS UpdBy,
		wUpdDt AS UpdDt
	FROM RollsMary.dbo.mCurrency 
	WHERE 
		wCurrCode = @pCurrCode 
		OR RTRIM(LTRIM(ISNULL(@pCurrCode,''))) = ''

END


GO
