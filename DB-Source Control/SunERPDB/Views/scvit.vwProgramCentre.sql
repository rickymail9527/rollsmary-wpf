SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwProgramCentre] as
select RowID, AgentCodeIn, ProgramGroupRID, ProgramRID, RefNo, CustType, CustomerRID, CustName, NickName, CustRemark, 
RecStatus, CurrCode, CapitalAmt, StartDate, EndDate, ExpFreeAmt, Remark, UpdDT, UpdBy
from ProgramCentre;
GO
