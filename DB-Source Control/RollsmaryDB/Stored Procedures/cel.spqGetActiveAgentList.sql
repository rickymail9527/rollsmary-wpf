SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select  RowID, wTranNo, wRolling, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteRollAgent as (
		Select r.wagentCodeIn, sum(rd.wRolling)/10000 as wTotRoll
		From cteAllRollTran r WITH (nolock)
			inner join cteAllRollTranDtl rd WITH (nolock) on rd.wTranNo=r.wTranNo		
		Where rd.wyear +rd.wMonth between @pFromYearMth and @pToYearMth
		AND ISNULL(wShowType,'') in ('','BX', 'E')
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



GO
GRANT EXECUTE ON  [cel].[spqGetActiveAgentList] TO [ITUserSU]
GO
