SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	戶口層級樹列表
*/

CREATE PROCEDURE [spq].[GetRptAgentLevelList]
(
	/*
		exec spqGetAgentLevelList '1000010180', '2012', '10', ''
		exec spqGetAgentLevelList '', '2014', '10', 'ZU'
	*/
	@pAgentCodeIn varchar(14) = null,
	@pYear varchar(4),
	@pMonth varchar(2),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON

	IF (@pAgentCodeIn = '')
	BEGIN
		RAISERROR (N'請填寫戶口', 11,1)
		RETURN;
	END

	if @pAgentCodeIn = '' begin
		;with c (wAgentCodeIn, wUpLvlAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentName, wColumn, wAgentLevel, wTreeIndex ) as (
			select b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wAgentCode_Display, b.wCName, 1 as wColumn, b.wAgentLevel, cast(b.wAgentCode as nvarchar(max))  as wTreeIndex
				from mAgent b
				where  b.wType = 'agent'
                	and b.wStatus IN ('A', 'I')
					and b.wAgentLevel = 1
					and (@pLineGrp = '' or b.wLineGrp=@pLineGrp or b.wViewGrp=@pLineGrp)
			union all
			select b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wAgentCode_Display, b.wCName, wColumn + 1, b.wAgentLevel, c.wTreeIndex + '.' + b.wAgentCode 
				from mAgent b 
					inner join mAgentLevel l on b.wAgentCodeIn = l.wAgentCodeIn and b.wAgentLevel - 1 = l.wAgentLevel 
						and wEffectYearMth <= @pYear + @pMonth and (wExpireYearMth = '' or wExpireYearMth >= @pYear+@pMonth)
					inner join c on l.wLvlAgentCodeIn = c.wAgentCodeIn 
				where b.wType = 'agent'
                and b.wStatus IN ('A', 'I')
				and (@pLineGrp = '' or b.wLineGrp=@pLineGrp or b.wViewGrp=@pLineGrp)
			)
		select wColumn, wAgentCode, wAgentCode_Display, wAgentName from c
		order by wTreeIndex
	end
	else begin
		;with c (wAgentCodeIn, wUpLvlAgentCodeIn, wAgentCode, wAgentName, wAgentCode_Display, wColumn, wAgentLevel, wTreeIndex ) as (
			select b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wAgentCode_Display, b.wCName, 1 as wColumn, b.wAgentLevel, cast(b.wAgentCode as nvarchar(max))  as wTreeIndex
				from mAgent b 
					inner join mAgentLevel l on b.wAgentCodeIn = l.wAgentCodeIn and b.wAgentLevel - 1 = l.wAgentLevel 
						and wEffectYearMth <= @pYear + @pMonth and (wExpireYearMth = '' or wExpireYearMth >= @pYear+@pMonth)
				where  b.wType = 'agent' 
                	and b.wStatus IN ('A', 'I')
					and l.wLvlAgentCodeIn = @pAgentCodeIn
					and (@pLineGrp = '' or b.wLineGrp=@pLineGrp or b.wViewGrp=@pLineGrp)
			union all
			select b.wAgentCodeIn, b.wUpLvlAgentCodeIn, b.wAgentCode, b.wAgentCode_Display, b.wCName, wColumn + 1, b.wAgentLevel, c.wTreeIndex + '.' + b.wAgentCode 
				from mAgent b 
					inner join mAgentLevel l on b.wAgentCodeIn = l.wAgentCodeIn and b.wAgentLevel - 1 = l.wAgentLevel 
						and wEffectYearMth <= @pYear + @pMonth and (wExpireYearMth = '' or wExpireYearMth >= @pYear+@pMonth)
					inner join c on l.wLvlAgentCodeIn = c.wAgentCodeIn 
				where b.wType = 'agent'
                and b.wStatus IN ('A', 'I')
				and (@pLineGrp = '' or b.wLineGrp=@pLineGrp or b.wViewGrp=@pLineGrp)
			)
		select wColumn, wAgentCode, wAgentCode_Display, wAgentName from c
		order by wTreeIndex
	end



END


GO
