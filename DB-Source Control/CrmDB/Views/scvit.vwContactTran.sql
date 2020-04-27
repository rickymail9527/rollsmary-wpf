SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwContactTran] as
select RowID, wRefNo, wLocation, wDeptCd, wCategoryCd, wSubCategoryCd, 
wExpAmount, wExpAmountCurrCode, wDateFrom, wDateTo, wIsFullDay, wContactStatus, 
wRemark, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, 
wContactTypeName, wReason, wPurpose, wPeriod, wApproverDt, wApprover, 
wRegion, wAssistantDt
from eContactTran;
GO
