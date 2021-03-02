SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetOperateTranDtl_PLACE]
(
/*
	 版面:	營運確認
	 Remark:  用於初始化數據		@LoadData   function
	 exec [spq].[OPDB_GetValue_GetOperateTranDtl_PLACE] @pCompNo = 10
*/
	@pCompNo  INT
)
AS
BEGIN

	SET NOCOUNT ON;	

	--WITH cteOperateTranSeqNo AS (
	--	SELECT
 --   		wOperateTranRID,
	--		wLastSeqNo = MAX(wSeqNo),
	--		wRolling = SUM(wRolling),
	--		wWinLoss = SUM(wWinLoss)
	--	FROM eOperateTranDtl
	--	WHERE wStatusOperate != '9'
	--	GROUP BY wOperateTranRID
	--)
	SELECT	
		otd.wGameSite,
		'' AS wHaveStaff --wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0)		
	FROM [dbo].[eOperateTran] ot Inner Join
		[dbo].[eOperateTranDtl] otd on ot.RowID=otd.wOperateTranRID --LEFT Join 
		 --mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn Left Join 
		 -- 	 mUsr p on p.RowId = otd.wUpdBy LEFT JOIN
		 -- 	 mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
	WHERE otd.wGameSite = CAST(@pCompNo AS VARCHAR) AND wStatusPlace = '1' AND 
		  --ISNULL(comp.wHavePlaceStaff, 0) > 0 AND
		   otd.wStatusOperate NOT IN('1','9') --要求離場改為要確認2017-4-7, ---以下是舊的要求，已改(不用確認, 因為改成場面離場, 自動營運離場)
	ORDER BY otd.wUpdDt DESC 

END
GO
