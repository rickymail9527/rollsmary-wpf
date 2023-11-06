SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoCustomerIOUList] (
	--account_A3
	-- exec uoa.[spqGetEliUoCustomerIOUList] '40', '10','2013-11-28'
	@pEliteCodeIn AS NVARCHAR(10)
	,@pCompNo AS INT
	,-- 0 for ALL
	@pDateTime AS DATETIME2 = '0001-01-01 00:00:00'
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sCurrentDate DATETIME
		,@sCutOffDate DATETIME
	SET @pDateTime = (
			CASE 
				WHEN @pDateTime > CONVERT(DATE, GETDATE())
					THEN CONVERT(DATE, GETDATE())
				ELSE @pDateTime
				END
			)
	SET @sCutOffDate = @sCurrentDate;

	SELECT 
	i.RowID
		,isnull(mc.wCustCName, '') AS wBorrowerCName
		,i.wAgentCodeIn
		,i.wRefNo
		,wCurDateTime
		,wAmountHKD As wBorrowerIouAmt
		,wAmountHKD - wTotSetAmtHKD AS wPendingAmount
		,i.wCreditDay
		,Convert(INT, DATEDIFF(day, i.wCurDateTime, getdate()) + 1) AS wDaypassed
	FROM eIOUTran i
	Left join mCustomer mc on i.wCustomerRid = mc.RowID	
	WHERE i.wEliteCodeIn = @pEliteCodeIn
		AND wTranType IN ('SO', 'IO', 'CIO','PO')
		AND (
			i.wStatus = 'O'
			OR convert(DATE, i.wLastSettleDate) > @sCutOffDate
			)
		AND wCurDateTime <= @pDateTime
	Order by wCurDateTime desc
END
	




GO
