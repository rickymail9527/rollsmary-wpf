SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [testvipRpt].[vwAdditionalExpense]
AS
SELECT e.wBookingRefRid,
       e.wCurrcode,
       e.wTotalAmt,
       e.wPaymentMethod
FROM dbo.eAdditionalExpense AS e;




GO
