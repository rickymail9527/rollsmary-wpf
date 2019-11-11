SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE Procedure [test].[JayTest3]
AS
BEGIN
	
	CREATE TABLE #tmpTable (
		wCol INT
	)

	INSERT INTO #tmpTable (wCol) EXEC test.JayTest2;

	select * from #tmpTable
END
GO
