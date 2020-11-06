SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranDtl_PLACE]
(
/*
	 版面:	營運確認
	 Remark:  用於初始化數據		@LoadData   function
     exec [spq].[GetOperateTranDtl_PLACE] @pCompNo = 10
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
		-- wGameStatus 是Extent取得: Rollex->WcfExtent.shared.cs
		 --wCapital=wCapitalAmt? 舊版沒有找到wCapitalAmt，只看到wCapital
		otd.RowID, 
		otd.wSeqNo,
		otd.wLastSectionNo, --最後一場的最後一局才需要操作 
		ot.wRefNo, 
		otd.wStatusOperate, 
		otd.wStatusPlace, 
		'' AS wAgentCode, --wAgentCode =ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName),
		ISNULL(otd.wExternalAgentCodeName ,'')AS wAgentCode_Display ,--wAgentCode_Display = ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName),
		ISNULL(otds.wOrgCapital,otds.wCapital) AS wCapital,--2017-07-15改 因为wOrgCapital是要recall的，所以可能没值，就先用wCapital
		otd.wOnTableCapitalAmt,
		(CASE WHEN otd.wStatusOperate = '7' THEN ISNULL(otst.wNextCapitalTemp,0) ELSE otd.wCapitalTemp END) AS wCapitalTemp, --2017-07-07要求修改佔成的時候需要顯示下一句的加彩
		otd.wOpenBalanceRemark,
		(CASE WHEN otd.wStatusOperate = '7' THEN otst.wCurrentSectionRolling ELSE otd.wLastSectionRolling END) AS wLastSectionRolling, --轉碼數用最後一場最後一局的轉碼數,如果是要求修改佔成的話需要顯示修改佔成popup中的轉碼數
        (CASE WHEN otd.wStatusOperate = '7' THEN otst.wCurrentSectionWinLoss ELSE otd.wLastSectionWinLoss END) AS wLastSectionWinLoss, --轉碼數用最後一場最後一局的上下數,如果是要求修改佔成的話需要顯示修改佔成popup中的上下數	
		--2017-4-12 場面 當修改佔成時...,所顯示的其實係以股東的角度來看的,所以需要SHOW 返 本局本金, 轉碼, 輸贏, 以及下局開場本金
	    (CASE WHEN otd.wStatusOperate = '7' THEN CAST((otds.wOrgCapital + ISNULL(otst.wNextCapitalTemp,0)) AS NUMERIC(18,4)) ELSE NULL END) AS wNextCapital,
		'' AS wUpdCName ,--p.wCName AS wUpdCName,
		otd.wGameSite,
		otd.wAgentCodeIn,
		otd.wUpdBy,
		'' AS wHaveStaff --wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0)		
	FROM [dbo].[eOperateTran] ot INNER JOIN
		[dbo].[eOperateTranDtl] otd ON ot.RowID = otd.wOperateTranRID LEFT JOIN
		[dbo].[eOperateTranSectionTemp] otst ON otst.wOperateTranDtlRID = otd.RowID AND otst.wCurrentSectionNo = otd.wLastSectionNo AND otd.wStatusOperate = '7' AND otst.wStatusPlace = '1' LEFT JOIN--場面管理那邊要求修改佔成要顯示轉碼數和上下數 2017-04-05
		[dbo].[eOperateTranDtlSection] otds ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = otd.wLastSectionNo
		 --mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn Left Join 
		 -- 	 mUsr p on p.RowId = otd.wUpdBy LEFT JOIN
		 -- 	 mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
	WHERE otd.wGameSite = CAST(@pCompNo AS VARCHAR) AND otd.wStatusPlace = '1' AND 
		  --ISNULL(comp.wHavePlaceStaff, 0) > 0 AND
		   otd.wStatusOperate NOT IN('1','9') -- 2017-3-9 要求離場改為要確認'6',
										     ----要求離場不用確認, 因為改成場面離場, 自動營運離場
													  --2017-1-8 增加wStatusOperate=7，要求修改佔成
	ORDER BY otd.wUpdDt DESC 

END




GO
