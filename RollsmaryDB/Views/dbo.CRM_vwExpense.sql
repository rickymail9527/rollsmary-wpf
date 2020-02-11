SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[CRM_vwExpense]
AS

SELECT 
	e.wCompNo, e.wExpTypeCode, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wExpParentCode, e.wCName, e.wEName, e.wPrice, e.wDeductType, e.wStatus, e.wTerminateDate, e.wSortNo, e.wPrtGrp, e.wLevel, e.wType
FROM
	mExpense e




GO
