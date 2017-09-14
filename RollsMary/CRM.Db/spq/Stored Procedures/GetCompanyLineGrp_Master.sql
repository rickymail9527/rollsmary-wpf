CREATE PROCEDURE [spq].[GetCompanyLineGrp_Master]
AS
BEGIN
	SELECT 
	  clp.RowID, clp.wLineGrp, wLineGrpCompCName = MAX(clp.wLineGrpCompCName), wLineGrpCompEName = MAX(clp.wLineGrpCompEName)
	  FROM 
	  Rollsmary.dbo.mCompanyLineGrp clp 
	  WHERE 
	   clp.wExpireYearMth = '' 
	  AND 
	   clp.wLineGrp != ''
	  GROUP BY
	   clp.wLineGrp,RowID
	  ORDER BY
	  clp.wLineGrp
END