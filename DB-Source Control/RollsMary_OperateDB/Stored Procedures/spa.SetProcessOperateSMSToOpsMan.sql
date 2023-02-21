SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOperateSMSToOpsMan](
	/*
		版面:	OP#20377,營運管理層報數信息(開場/續場/離場/結算)實時用新格式 OP#19876 發送到OPSMAN, 內容和報數結算信息收到的要一樣
		Remark: 用於插入數據到eApiLog,然後發出SMS
	*/
	@pRefNo			VARCHAR(20),
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF ISNULL(@pRefNo,'') <> ''
	BEGIN
		DECLARE @sXML XML;
		SELECT @sXML = (SELECT @pRefNo AS wRefNo,
							   'N' AS wIsShift
								FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[SetQueProcs] 'OPERATETABLEHISSMS', @sXML, 0, @pErrMsg OUTPUT;
	END
END

GO
