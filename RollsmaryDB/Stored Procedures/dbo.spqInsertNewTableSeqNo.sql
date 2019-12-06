SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqInsertNewTableSeqNo]
(
	@pTableCode AS			VARCHAR(50)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	INSERT INTO 
		mSeqNo (wCompNo, wTableCode, wSeqNo)
	SELECT
    	wCompNo,
    	@pTableCode,
    	CAST(c.wCompNo AS VARCHAR(2)) + '00000100'
	FROM
		mCOmpany c;
END



GO
