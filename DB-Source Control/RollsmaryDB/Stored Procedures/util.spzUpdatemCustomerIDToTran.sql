SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [util].[spzUpdatemCustomerIDToTran]
	
AS
BEGIN
ALTER TABLE dbo.eChipTran DISABLE TRIGGER treChipTranLog;

WITH cteAllChipTran AS (
    SELECT wDepositor FROM dbo.eChipTran AS ect
    UNION ALL
    SELECT wDepositor FROM arch.vwChipTran AS vct
)
UPDATE cteAllChipTran SET wDepositor = LTRIM(RTRIM(wDepositor)) WHERE wDepositor!= LTRIM(RTRIM(wDepositor))

;WITH cteAllChipTran AS (
    SELECT wDepositor, wAgentCodeIn, wCustomerRid FROM dbo.eChipTran AS ect
    UNION ALL
    SELECT wDepositor, wAgentCodeIn, wCustomerRid FROM arch.vwChipTran AS vct
)
Update 
	ECT 
set 
	ECT.wCustomerRid=MC.RowID
from 
	cteAllChipTran as ECT  
left join 
	dbo.mCustomer as MC on MC.wAgentCodeIn=ECT.wAgentCodeIn and Ltrim(RTRIM(MC.wCustCName))=Ltrim(RTRIM(ECT.wDepositor)) 
WHERE
	MC.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	MC.RowID IS NOT NULL

ALTER TABLE dbo.eChipTran ENABLE TRIGGER treChipTranLog;


ALTER TABLE dbo.eIOUTran DISABLE TRIGGER treIOUTranLog;

WITH cteAllIOUTran AS (
    SELECT wBorrower FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT wBorrower FROM arch.vwIOUTran AS vit
)
UPDATE cteAllIOUTran SET wBorrower = LTRIM(RTRIM(wBorrower)) WHERE wBorrower!= LTRIM(RTRIM(wBorrower))

;WITH cteAllIOUTran AS (
    SELECT wAgentCodeIn, wBorrower, wCustomerRid FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT wAgentCodeIn, wBorrower, wCustomerRid FROM arch.vwIOUTran AS vit
)
Update 
	ECT 
set 
	ECT.wCustomerRid=MC.RowID
from 
	cteAllIOUTran as ECT left join dbo.mCustomer as MC on MC.wAgentCodeIn=ECT.wAgentCodeIn and Ltrim(RTRIM(MC.wCustCName))=Ltrim(RTRIM(ECT.wBorrower)) 
WHERE
	MC.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	MC.RowID IS NOT NULL

ALTER TABLE dbo.eIOUTran ENABLE TRIGGER treIOUTranLog;


ALTER TABLE dbo.eCustWinLossTran DISABLE TRIGGER treCustWinLossTranLog;

WITH cteAllCustWinLossTran AS (
    SELECT wCustName FROM dbo.eCustWinLossTran AS ecwlt
    UNION ALL
    SELECT wCustName FROM arch.vwCustWinLossTran AS vcwlt
)
UPDATE cteAllCustWinLossTran SET wCustName = LTRIM(RTRIM(wCustName)) WHERE wCustName!= LTRIM(RTRIM(wCustName))

;WITH cteAllRollTran AS (
		  SELECT ert.wAgentCodeIn, ert.wTranNo FROM dbo.eRollTran AS ert
		  UNION ALL
		  SELECT vrt.wAgentCodeIn, vrt.wTranNo FROM arch.vwRollTran AS vrt
		),
	 cteAllCustWinLossTran AS (
		  SELECT wCustomerRid, wRollTranNo, wCustName FROM dbo.eCustWinLossTran AS ecwlt
		  UNION ALL
		  SELECT wCustomerRid, wRollTranNo, wCustName FROM arch.vwCustWinLossTran AS vcwlt
	 )
Update 
	Ect
set 
	ECT.wCustomerRid=MC.RowID
from 
	cteAllCustWinLossTran as ECT inner join cteAllRollTran as ERT on ECT.wRollTranNo=ERT.wTranNo left join  dbo.mCustomer as MC on MC.wAgentCodeIn=ERT.wAgentCodeIn and Ltrim(RTRIM(MC.wCustCName))=Ltrim(RTRIM(ECT.wCustName)) 
WHERE
	MC.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	MC.RowID IS NOT NULL

ALTER TABLE dbo.eCustWinLossTran ENABLE TRIGGER treCustWinLossTranLog;



WITH cteAllChipTran AS (
    SELECT wDepositor, wCustomerRid FROM dbo.eChipTran AS ect
    UNION ALL
    SELECT wDepositor, wCustomerRid FROM arch.vwChipTran AS vct
)
select count(*) AS eChipTran from cteAllChipTran where wDepositor!='' and wCustomerRid is NULL;
WITH cteAllCapitalTran AS (
    SELECT wDepositor, wCustomerRid FROM dbo.eCapitalTran AS ect
    UNION ALL
    SELECT wDepositor, wCustomerRid FROM arch.vwCapitalTran AS vct
)
select count(*) AS eCapitalTran from cteAllCapitalTran where wDepositor!='' and wCustomerRid is NULL;
WITH cteAllIOUTran AS (
    SELECT wBorrower, wCustomerRid FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT wBorrower, wCustomerRid FROM arch.vwIOUTran AS vit
)
select count(*) AS eIOUTran from cteAllIOUTran where wBorrower!='' and wCustomerRid is NULL;
WITH cteAllCustWinLossTran AS (
    SELECT wCustName, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt
    UNION ALL
    SELECT wCustName, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt
)
select count(*) AS eCustWinLossTran from cteAllCustWinLossTran where wCustName!='' and wCustomerRid is NULL;
END



GO
