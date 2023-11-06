SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[CheckSunpplFuncEnquiryMapping]
	@pOperateName	VARCHAR(200) = '',
    @pMissingRecord	CHAR(1)  OUTPUT

-- Example call:
-- EXEC [spa].[CheckSunpplFuncEnquiryMapping] '/sc.scService/GetUserList','N';
AS
BEGIN
	Set Nocount On;


	DECLARE @sOperateName VARCHAR(200) = @pOperateName
	SET @pMissingRecord = 'N';

	IF (SELECT COUNT(1) FROM dbo.SunpplFuncEnquiryMapping AS sfem
	WHERE sfem.OperateName = @sOperateName) = 0 BEGIN

		INSERT INTO dbo.SunpplFuncEnquiryMapping
		(
			OperateName,
			PageName,
			FunctionCode,
			ActionType,
			IsMain,
			JsonCol,
			ColStr,
			InsertColStr
		)
		VALUES
		(   @sOperateName,  -- OperateName - varchar(200)
			N'', -- PageName - nvarchar(100)
			'',  -- FunctionCode - varchar(40)
			'',  -- ActionType - varchar(15)
			'N',  -- IsMain - varchar(1)
			N'', -- JsonCol - nvarchar(max)
			N'', -- ColStr - nvarchar(max)
			''   -- InsertColStr - varchar(max)
			)
			SET @pMissingRecord = 'Y';
	END

	
END
GO
