CREATE PROCEDURE [spq].[GetRptCompExpShareGrpList](
	-- exec  [spq].[GetRptCompExpShareGrpList] '201505', 0, ''
	--copy from [spq].[GetCompExpShareGrp]

	@pYearMth AS varchar(6) -- '' for all
	,@pCompNo AS INT = 0 -- 0 for all
	,@pLocationGrp AS varchar(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	;with CompShareList as (
		select 
			ces.wCompGrp as wCompNo, sum(ces.wShareRate) as wShareRate, MIN(ces.wOrdering) as wOrdering
		from CompExpShare ces
		LEFT OUTER JOIN dbo.RollsMary_Company AS c 
			ON ces.wCompNo = c.wCompNo
		where 
			(wExpireYearMth = '' or wExpireYearMth >= @pYearMth)
			and wEffectYearMth <= @pYearMth
			and (ces.wCompNo = @pCompNo or @pCompNo = '')
			and (c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			and ces.wShareRate > 0
			and ces.wCompGrp is not null
		group by ces.wCompGrp)

	select 
		csl.wCompNo, ceg.wGrpName as wCompName, csl.wShareRate, csl.wOrdering
	from CompShareList csl
	inner join 
		CompExpGrp ceg on ceg.RowID = csl.wCompNo
END
