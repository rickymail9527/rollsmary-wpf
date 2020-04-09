SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [cel].[spqGetAgentLevelList]
(
	-- exec spqGetAgentLevelList '1000010180', '2012', '10', ''
	@pAgentCodeIn	as varchar(18) = null,
	@pYear			as nvarchar(4),
	@pMonth			as nvarchar(2),
	@pLineGrp		as nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON

		;with c as (
			select 
            	b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wCName, 1 as wColumn, b.wAgentLevel, cast(b.wAgentCode as nvarchar(max))  as wTreeIndex,
                b.wTel, b.wIntroducerCodeIn
				from mAgent b 
					inner join mAgentLevel l on b.wAgentCodeIn = l.wAgentCodeIn and b.wAgentLevel - 1 = l.wAgentLevel 
						and wEffectYearMth <= @pYear + @pMonth and (wExpireYearMth = '' or wExpireYearMth >= @pYear+@pMonth)
				where  b.wType = 'agent' 
                	and b.wStatus='A'
					and l.wLvlAgentCodeIn = @pAgentCodeIn
					and (@pLineGrp = '' or b.wLineGrp=@pLineGrp)
			union all
			select b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wCName, wColumn + 1, b.wAgentLevel, c.wTreeIndex + '.' + b.wAgentCode,
	            b.wTel, b.wIntroducerCodeIn
				from mAgent b 
					inner join mAgentLevel l on b.wAgentCodeIn = l.wAgentCodeIn and b.wAgentLevel - 1 = l.wAgentLevel 
						and wEffectYearMth <= @pYear + @pMonth and (wExpireYearMth = '' or wExpireYearMth >= @pYear+@pMonth)
					inner join c on l.wLvlAgentCodeIn = c.wAgentCodeIn 
				where b.wType = 'agent'
                and b.wStatus='A'
				and (@pLineGrp = '' or b.wLineGrp=@pLineGrp)
			)
            
		select wColumn, c.wAgentCode, c.wCName AS wAgentName, c.wtel, a.wCName AS wIntroduceCName  from c LEFT JOIN magent a ON c.wIntroducerCodeIn = a.wAgentCodeIn
		order by wTreeIndex
	end



GO
GRANT EXECUTE ON  [cel].[spqGetAgentLevelList] TO [ITUserSU]
GO
