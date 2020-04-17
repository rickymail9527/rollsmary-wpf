SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsDailyFollowTips]
	@pType VARCHAR(10),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	DECLARE @vXML XML;

	SELECT @vXML=
		(SELECT 
				@pType as pType
		FOR XML RAW('Record'), ROOT('DataSet'))


	--select @vXML
	EXEC [spa].[SetQueProcs] 'FOLLOWTIPS', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
	IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

END
GO
