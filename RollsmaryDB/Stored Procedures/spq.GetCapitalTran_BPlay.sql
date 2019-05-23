SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCapitalTran_BPlay] (@pBPlayTranRefNo VARCHAR(20))
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCapitalTran AS (
			SELECT RowID, wRefNo, wAmount, wBPlayRefNo, wType, wIsVoid FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wAmount, wBPlayRefNo, wType, wIsVoid FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT wRefNo
		,wAmount
	FROM cteAllCapitalTran
	WHERE wBPlayRefNo = @pBPlayTranRefNo
		AND wType = 'H'
		AND ISNULL(wIsVoid,'N') = 'N'
END

GO
