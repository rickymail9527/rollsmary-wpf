SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Batch submitted through debugger: SQLQuery4.sql|7|0|C:\Users\lego.ACS\AppData\Local\Temp\~vsEB51.sql
/*
	貴賓房使用率報表
*/

CREATE PROCEDURE [dbo].[spqGetVIPUsage]
(
    @pCompNo	  AS	int ,			-- 0 for all 
    @pFromDate	  AS	DATETIME,		 
	@pToDate	  AS	DATETIME,
	@pLineGrp	  AS	NVARCHAR(10)

)
AS
BEGIN
	SET NOCOUNT ON

	;with CustUsage as (
		select m.wCompNo, m.wTableCodeIn, m.wDate, m.wStartTime, m.wEndTime, m.wRollTranNo 
			from eCustWinLossTran m 
			where wDate between @pFromDate and @pToDate
				and wTableCodeIn is not null
				and (@pCompNo = 0 or wCompNo = @pCompNo)
		)
	select m.wCompNo, c.wCName as wCompName, m.wTableCodeIn, t.wTableCName as wTableName, m.wDate, m.wStartTime, m.wEndTime, rt.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName
		from CustUsage m
			inner join mTable t on t.wTableCodeIn = m.wTableCodeIn 
			inner join eRollTran rt on m.wRollTranNo = rt.wTranNo 
			inner join mAgent ag on ag.wAgentCodeIn = rt.wAgentCodeIn 
			inner join mCompany c on c.wCompNo = m.wCompNo 
		where (@pLineGrp = '' or ag.wLineGrp = @pLineGrp)
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
		order by m.wCompNo, m.wTableCodeIn, m.wDate , m.wStartTime 
END




GO
