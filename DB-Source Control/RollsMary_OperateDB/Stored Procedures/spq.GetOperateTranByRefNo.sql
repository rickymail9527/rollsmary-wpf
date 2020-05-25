SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranByRefNo](
/*
	版面:	運營管理Dtl
	Remark:  搜尋及新增		@LoadOperateTranByRefNo   function
*/
	@pRefNo AS VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT TOP 1 t.RowID, t.wDate, t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD, 
	             (CASE WHEN (SELECT COUNT(1) FROM dbo.eOperateTranDtl d WHERE wOperateTranRID = t.RowID AND d.wCapitalTempSMSStr LIKE '%+%') > 0 THEN 'Y' ELSE 'N' END) AS wAddCapital
	FROM dbo.eOperateTran t
	WHERE t.wRefNo = @pRefNo
END
GO
