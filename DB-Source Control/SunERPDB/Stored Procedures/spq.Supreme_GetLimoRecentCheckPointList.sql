SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[Supreme_GetLimoRecentCheckPointList] (
	/*
	Description:
	************
	SunSupreme LIMO CheckPoint List



	Remarks: 
	********
	拎最近10 個
	
	
	Example Execution:
	******************	
	exec [spq].[Supreme_GetLimoRecentCheckPointList] '852', '88888888'

	*/
	@pDialCode VARCHAR(5),
	@pTel			VARCHAR(50)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 
	@sDialCode VARCHAR(5) = @pDialCode,
	@sTel			VARCHAR(50) = @pTel;


	/*
    DECLARE @sRtn TABLE (
		RowID			BIGINT,
		SeqNo			INT,
		HistoryJson		NVARCHAR(MAX)
		
    )
    SELECT * FROM @sRtn AS sr;
    RETURN;

	*/

	SELECT TOP 10
	ssh.RowID,
	ROW_NUMBER() OVER (ORDER BY ssh.UpdDT DESC) AS SeqNo,
	ssh.HistoryJson
	FROM dbo.SupremeSearchHistory AS ssh
	WHERE 
	ssh.DialCode = @sDialCode
	AND 
	ssh.Tel = @sTel
	



END
GO
