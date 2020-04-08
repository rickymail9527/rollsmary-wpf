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
ALTER TABLE eChipTran DISABLE TRIGGER treChipTranLog;

UPDATE eCHipTran SET wDepositor = LTRIM(RTRIM(wDepositor)) WHERE wDepositor!= LTRIM(RTRIM(wDepositor))

Update 
	ECT 
set 
	wCustomerRid=mc.RowID
from 
	eChipTran as ECT  
left join 
	mCustomer as MC on mc.wAgentCodeIn=ect.wAgentCodeIn and Ltrim(RTRIM(mc.wCustCName))=Ltrim(RTRIM(ect.wDepositor)) 
WHERE
	mc.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	mc.rowid IS NOT NULL

ALTER TABLE eChipTran ENABLE TRIGGER treChipTranLog;


ALTER TABLE eIOUTran DISABLE TRIGGER treIOUTranLog;

UPDATE eIOUTran SET wBorrower = LTRIM(RTRIM(wBorrower)) WHERE wBorrower!= LTRIM(RTRIM(wBorrower))

Update 
	ECT 
set 
	wCustomerRid=mc.RowID
from 
	eIOUTran as ECT left join mCustomer as MC on mc.wAgentCodeIn=ect.wAgentCodeIn and Ltrim(RTRIM(mc.wCustCName))=Ltrim(RTRIM(ect.wBorrower)) 
WHERE
	mc.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	mc.rowid IS NOT NULL

ALTER TABLE eIOUTran ENABLE TRIGGER treIOUTranLog;


ALTER TABLE eCustWinLossTran DISABLE TRIGGER treCustWinLossTranLog;

UPDATE eCustWinLossTran SET wCustName = LTRIM(RTRIM(wCustName)) WHERE wCustName!= LTRIM(RTRIM(wCustName))

;WITH cteAllRollTran AS (
		  SELECT wAgentCodeIn, ert.wTranNo FROM dbo.eRollTran AS ert
		  UNION
		  SELECT wAgentCodeIn, wTranNo FROM arch.vwRollTran AS vrt
		)
Update 
	Ect
set 
	wCustomerRid=mc.RowID
from 
	eCustWinLossTran as ECT inner join cteAllRollTran as ERT on ect.wRollTranNo=ert.wTranNo left join  mCustomer as MC on mc.wAgentCodeIn=ert.wAgentCodeIn and Ltrim(RTRIM(mc.wCustCName))=Ltrim(RTRIM(ect.wCustName)) 
WHERE
	mc.wStatus='A'
AND
	ECT.wCustomerRid IS NULL
AND
	mc.rowid IS NOT NULL

ALTER TABLE eCustWinLossTran ENABLE TRIGGER treCustWinLossTranLog;




select count(*) AS eChipTran from eChipTran where wDepositor!='' and wCustomerRid is null
select count(*) AS eCapitalTran from eCapitalTran where wDepositor!='' and wCustomerRid is null
select count(*) AS eIOUTran from eIOUTran where wBorrower!='' and wCustomerRid is null
select count(*) AS eCustWinLossTran from eCustWinLossTran where wCustName!='' and wCustomerRid is null
END


GO
