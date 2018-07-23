SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spa].[SetQueProcsAccAppForm]
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	DECLARE @vXML XML

	SELECT @vXML=
		(SELECT 
				@pAgentCodeIn as pAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'))


	--select @vXML
	EXEC [spa].[SetQueProcs] 'ACCAPPFORM', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
	IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

END
GO
