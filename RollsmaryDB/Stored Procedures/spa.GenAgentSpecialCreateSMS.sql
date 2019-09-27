SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenAgentSpecialCreateSMS](
	/*
		版面:2018-07-23 OP#20576,會計開戶條件，特批開戶SMS

		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)
		EXEC [spa].[GenAgentSpecialCreateSMS] '1000049965',@sErrCode OUTPUT,@sErrMsg OUTPUT
		SELECT @sErrCode AS wErrCode,@sErrMsg AS wErrMsg
	*/
	@pAgentCodeIn VARCHAR(14),
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sXML XML
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
	BEGIN
		IF(ISNULL(@pAgentCodeIn,'') <> '')
		BEGIN
			SELECT @sXML = (SELECT @pAgentCodeIn AS wAgentCodeIn
							FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'AGENTSPECIALCREATESMS', @sXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
		END
	END
END 
GO
