SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookUpByTypeByActive]
(
	@pType		VARCHAR(1000),
	@pCode		VARCHAR(30)
)
AS
BEGIN
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode 
		FROM mLookUp WHERE wType IN (SELECT item FROM dbo.fnSplit(@pType,'|') WHERE item <> '') AND (ISNULL(@pCode,'') = '' OR wCode = @pCode) AND wActive = 'Y'
	ORDER BY wSeqNo
END


GO
