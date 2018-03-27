--GetVwCompExpShare
CREATE PROCEDURE [spq].[GetRptCompExpShare]
(
  @pShareRate AS decimal(9,3),
  @pCompNo AS int,
  @pLocationGrp  AS nvarchar(15)		
)
AS
BEGIN
	SET NOCOUNT ON
	;WITH cteVwCompExpShare
	AS(
		SELECT  ces.RowID, ces.wCompNo, ces.wShareRate, ces.wEffectYearMth, ces.wExpireYearMth, ces.wUpdDt, ces.wUpdBy, c.wCName AS wCompName, ces.wOrdering, c.wLocationGrp, ces.wCompGrp, ceg.wGrpName
		FROM    dbo.CompExpShare AS ces LEFT OUTER JOIN
				dbo.RollsMary_Company AS c ON ces.wCompNo = c.wCompNo left join 
				CompExpGrp ceg on ceg.RowID = ces.wCompGrp
	)
	SELECT *
	FROM cteVwCompExpShare AS w
	WHERE w.wShareRate >0 AND 
			(w.wCompNo = @pCompNo OR @pCompNo = 0) AND
			(w.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')							 
END