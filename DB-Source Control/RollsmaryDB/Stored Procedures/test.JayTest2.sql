SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE Procedure [test].[JayTest2]
AS
BEGIN
	
	CREATE TABLE #tmpTable (
		wCol INT
	)

	INSERT INTO #tmpTable (wCol) EXEC test.JayTest1;

	select * from #tmpTable
END
GO
