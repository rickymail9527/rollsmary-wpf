SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spq].[GetTelebetCompSetOptLst]
/*
    版面：電投->E城佣金設定  
*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
			
	SELECT ZoneCD,
           CompNo,
           CageCodeIn,
		   mcomp.wCName CompCName,
		   mcomp.wLocation Location
	FROM dbo.TelebetCompSet	tcs		 
	INNER JOIN RollsMary.dbo.mCompany mcomp ON mcomp.wCompNo=tcs.CompNo
	INNER JOIN RollsMary.dbo.mCage mcage ON mcage.wCompNo=mcomp.wCompNo AND mcage.wCageCodeIn=tcs.CageCodeIn 

END
GO
