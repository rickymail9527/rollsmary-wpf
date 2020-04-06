SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnFormatNumberToWording] (
	@sAmount NUMERIC(22, 4),
	@sLangCode VARCHAR(10) = 'HKG'
	)
RETURNS NVARCHAR(100)
AS
BEGIN
	DECLARE @sRtn AS NVARCHAR(100)
	DECLARE @sTenk AS NVARCHAR(20)
	DECLARE @sBillion AS NVARCHAR(20)



	IF @sAmount IS NULL
		RETURN '';

	IF @sLangCode = 'HKG'
	BEGIN
		SELECT @sTenk = ms.wMessage FROM dbo.mSMSLanguage ms WHERE ms.wItemCode = 'txtTenk' AND ms.wLangCode = @sLangCode
		SELECT @sBillion = ms.wMessage FROM dbo.mSMSLanguage ms WHERE ms.wItemCode = 'txtOneHundM' AND ms.wLangCode = @sLangCode
 
		-- 億
		IF @sAmount >= 100000000
		BEGIN
			SET @sRtn = CONCAT (FORMAT(@sAmount / 100000000.0, '#,##0.######'),@sBillion);
		END
				-- 萬
		ELSE
		BEGIN
			SET @sRtn = CONCAT (FORMAT(@sAmount / 10000.0, '#,##0.######'),	@sTenk);
		END
	END
	ELSE
	BEGIN
		SELECT @sTenk = ms.wMessage FROM dbo.mSMSLanguage ms WHERE ms.wItemCode = 'txtMil' AND ms.wLangCode = @sLangCode
		SELECT @sBillion = ms.wMessage FROM dbo.mSMSLanguage ms WHERE ms.wItemCode = 'txtBillion' AND ms.wLangCode = @sLangCode
		-- Billion
		IF @sAmount >= 1000000000
		BEGIN
			SET @sRtn = CONCAT (FORMAT(@sAmount / 1000000000.0, '#,##0.######'),' ' + @sBillion);
		END
				-- Million 
		ELSE
		BEGIN
			SET @sRtn = CONCAT (FORMAT(@sAmount / 1000000.0, '#,##0.######'),' '+ @sTenk);
		END
	END

	RETURN ISNULL(@sRtn, '');
END


GO
