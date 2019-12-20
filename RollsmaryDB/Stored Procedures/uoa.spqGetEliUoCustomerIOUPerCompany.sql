SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoCustomerIOUPerCompany] (
	@pEliteCodeIn AS NVARCHAR(20)
	,@pDate AS DATETIME
	)
AS
BEGIN
	DECLARE @sCurrentDate DATETIME
		,@sCutOffDate DATETIME

	SET @sCurrentDate = (
			CASE 
				WHEN @pDate > CONVERT(DATE, GETDATE())
					THEN CONVERT(DATE, GETDATE())
				ELSE @pDate
				END
			)
	SET @sCutOffDate = @sCurrentDate;

	SELECT i.wCompNo AS compNo
		,c.wCName AS compCName
		,sum(wAmountHKD - wTotSetAmtHKD) AS iouAmount
	FROM eIOUTran i
	INNER JOIN mCompany c ON i.wCompNo = c.wCompNo
	WHERE i.wEliteCodeIn = @pEliteCodeIn
		AND wTranType IN ('SO', 'IO', 'CIO','PO')
		AND (
			i.wStatus = 'O'
			OR convert(DATE, i.wLastSettleDate) > @sCutOffDate
			)
		AND wCurDateTime <= @pDate
	GROUP BY i.wCompNo
		,c.wCName
END




GO
