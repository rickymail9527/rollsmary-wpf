SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_GetCountryItemList]
(
	@pStr NVARCHAR(40),
	@pType VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;			
	
	DECLARE @sReturnTable TABLE (
		RowID bigint,
		wCode varchar(14),
		wTitle nvarchar(100),
		wTitle_Eng varchar(100),
		wLevel int
	)
	--SELECT * FROM @sReturnTable srt RETURN

	SET @pType = UPPER(@pType);

	IF (@pType = 'ALL' OR @pType = 'POI')
	BEGIN
		INSERT INTO @sReturnTable ( RowID, wCode, wTitle, wTitle_Eng, wLevel )
		SELECT 
			mc.RowID, mc.wCountryCode, mc.wCName, mc.wEName, 0
		FROM dbo.mCountry mc
		WHERE 
			mc.wCountryCode = @pStr
			OR mc.wCName LIKE '%' + @pStr + '%'
			OR mc.wEName LIKE '%' + @pStr + '%'
			OR @pStr = ''
		ORDER BY mc.wSeqNo, mc.wCountryCode
	END
	
	IF (@pType = 'ALL' OR @pType = 'POI' OR @pType = 'PRO')
	BEGIN
		INSERT INTO @sReturnTable ( RowID, wCode, wTitle, wTitle_Eng, wLevel )
		SELECT 
			mcd.RowID, mcd.wCountryDtlCode, mcd.wCName + mcd.wCSuffix, mcd.wEName, mcd.wLevel 
		FROM dbo.mCountryDtl mcd
		WHERE 
			mcd.wLevel = 1
			AND (
				mcd.wCName LIKE '%' + @pStr + '%'
				OR mcd.wEName LIKE '%' + @pStr + '%'
				OR @pStr = '')
		ORDER BY mcd.RowID
	END

	SELECT * FROM @sReturnTable
END





GO
