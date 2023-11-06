SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollType]
	@pCompNo INT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,0);

	SELECT (ROW_NUMBER() OVER (PARTITION BY r.wCompNo ORDER BY r.RowID)) AS wSeqNo,
		r.RowID, r.wCompNo, r.wRollTypeCode, r.wCName, r.wEName, r.wStatus, 
		r.wTerminateDate, r.wUpdBy, r.wUpdDt,c.wCName AS wCompCName, 
		c.wEName AS wCompEName, c.wSortSeq AS wCompSeq,
		p.wCName AS wUpdCName, p.wName AS wUpdEName 
	From mRollType r
		Left Join mCompany c ON c.wCompNo = r.wCompNo
		Left Join mUsr p WITH (NOLOCK) ON p.RowId = r.wUpdBy
	WHERE (@pCompNo = 0 OR r.wCompNo = @pCompNo)
END

GO
