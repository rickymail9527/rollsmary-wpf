SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetSMSQueProcsByRowID]
(   
	  @pRowID BIGINT
)
AS
BEGIN
SET NOCOUNT ON
	SELECT
		qp.RowID,
		qp.ActionDT,
		qp.JsonRequest,
		qp.CrtBy,
		qp.CrtDT
	FROM
		[SUNERP].[dbo].[SMSQueProcs] qp
	WHERE
		qp.RowID = @pRowID
END
GO
