SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCmpyLineGrp] 
   
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
	
	SELECT 
		clp.RowID, clp.wLineGrp, wLineGrpCompCName = MAX(clp.wLineGrpCompCName), wLineGrpCompEName = MAX(clp.wLineGrpCompEName)
		FROM 
		 dbo.mCompanyLineGrp clp 
		WHERE 
		 clp.wExpireYearMth = '' 
		AND 
		 clp.wLineGrp != ''
		GROUP BY
		 clp.wLineGrp,RowID
		ORDER BY
		 clp.wLineGrp

END
GO
