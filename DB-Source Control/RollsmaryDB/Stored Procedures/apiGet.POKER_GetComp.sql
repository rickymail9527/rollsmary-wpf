SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[POKER_GetComp] 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here 
	SELECT mc.wCageCodeIn AS CageCodeIn, 
	       mc.wCName AS CageCName, 
		   mc.wEName AS CageEName, 
		   mt.RowID AS TableRowID, 
		   mt.wTableCName AS TableCName, 
		   mt.wTableEName AS TableEName,
		   ml.wTitle AS LocationCName,
		   mcp.wLocation AS LocationEName,
		   mcp.wCompNo AS CompNo
    FROM RollsMary.dbo.mTable AS mt
    INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mt.wGameRid = mlu.wSeqNo AND mlu.wType = 'GAMETYPE' AND mlu.wTitle = 'POKER'
    INNER JOIN RollsMary.dbo.mCage AS mc ON mc.wCageCodeIn = mt.wCageCodeIn
	INNER JOIN dbo.mCompany mcp ON mt.wCompNo = mcp.wCompNo
	INNER JOIN mLookUp ml ON ml.wCode = mcp.wLocation AND ml.wtype='COUNTRY'
    WHERE mt.wStatus = 'O';

END;
GO
