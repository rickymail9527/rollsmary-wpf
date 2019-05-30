SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwCapitalTranFreezeDtl]
AS
SELECT
	ectf.RowID,
	ectf.wIOUAgentCodeIn,
	ma.wAgentCode,
	ma.wCName as wAgentCName,
	ectf.wIOURefNo,
	ectf.wFreezeAmtHKD-ectf.wSettleAmtHKD as wFreezeAmt,
	ectf.wStartDate

FROM 
	eCapitalTranFreezeDtl ectf 
left join
	mAgent as ma on ectf.wAgentCodeIn = ma.wAgentCodeIn







GO
