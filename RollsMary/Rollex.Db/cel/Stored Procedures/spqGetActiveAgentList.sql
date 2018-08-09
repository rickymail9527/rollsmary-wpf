
CREATE PROCEDURE [cel].[spqGetActiveAgentList]
(
	/*
		exec cel.spqGetActiveAgentList '201306', '201312'
	*/
	@pFromYearMth	as nvarchar(6),
	@pToYearMth		as nvarchar(6)
)
AS
BEGIN
	SET NOCOUNT ON
	;With cteRollAgent as (
		Select r.wagentCodeIn, sum(rd.wRolling)/10000 as wTotRoll
		From eRollTran r
			inner join eRollTranDtl rd on rd.wTranNo=r.wTranNo		
		Where rd.wyear +rd.wMonth between @pFromYearMth and @pToYearMth
		AND ISNULL(wShowType,'') in ('','BX')
		Group by r.wAgentCodeIn --Having sum(rd.wRolling) <>0
	)
	Select --m.wAgentCodeIn,
		m.wAgentCode, m.wAgentCode_Old, wCName, 
		(case when m.wAccountType in ('vvip','vip') then m.wAccountType 
			when m.wAccountType = 'golden' then N'金卡' 
			when m.wAccountType in ('normal','new') then N'基本' 
			else m.wAccountType 
			end ) as wAccountTypeName, r.wTotRoll --, @pFromYearMth + ' - ' + @pToYearMth as wPeriod
		From cteRollAgent r
			inner join mAgent m on m.wAgentCodeIn = r.wAgentCodeIn
		Where m.wAgentLevel >=3
		Order by m.wSort1, m.wSort2, m.wSort3
END