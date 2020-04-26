SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentOverdueMarkerSummaryByAgentCodeIn]
(
   /*
    取得某個戶口的OverdueMarker天數&金額
    版面：RollsMary -> 轉碼 -> 賬房轉碼 ->加彩（現金入場）
	OP#30229 R#59372 20190617 帪房出碼電話通知

	2019-07-04 OverIOUAmt的單位是萬,加上轉換
	2019-07-05 OverIOUAmt不需要乘一萬，set時已經處理  ***s***
	2019-08-09 過期借貸額的判斷需要加上所有下線
	2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示

    EXEC [spq].[GetAgentOverdueMarkerSummaryByAgentCodeIn] '1000031235'   
	*/

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAgentlevel AS(
		--找出戶口的所有下線（包括自己）
		SELECT 
			mal.wLvlAgentCodeIn AS UpLvlAgentCodeIn,
			mal.wAgentCodeIn AS AgentCodeIn
		FROM 
			Rollsmary.dbo.mAgentLevel mal WITH(NOLOCK)
		WHERE 
			mal.wLvlAgentCodeIn = @pAgentCodeIn AND
			mal.wExpireYearMth = ''
		GROUP BY mal.wLvlAgentCodeIn, mal.wAgentCodeIn
	),cteIOU AS (
		--所有下線借貸的過期天數和金額
		SELECT cal.UpLvlAgentCodeIn AS AgentCodeIn,
			   miou.wOutstanding AS Amount,  --尚欠的貸款金額 
			   DATEDIFF(DAY,ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime),dbo.fnUTC8Now()) + 1 - miou.wCreditDay AS OverdueDays --過期天數
		FROM RollsMary.dbo.mAgentIOU miou WITH(NOLOCK)
		INNER JOIN cteAgentlevel cal ON cal.AgentCodeIn = miou.wAgentCodeIn
	),cteAppsSetting AS (
		SELECT  ma.wAgentCodeIn as AgentCodeIn,
			    ISNULL(aps.EnableAppsSetting,'N') AS  EnableAppsSetting,
				ISNULL(ms.IsOverdueMarkerNotify,'N') AS IsOverdueMarkerNotify,
				ISNULL(ms.IOUOverdueDay,0) AS IOUOverdueDay,
				ISNULL(ms.OverIOUAmt,0) AS OverIOUAmt,
				ISNULL(ms.IsChipBNotify,'N') AS IsChipBNotify,
				ISNULL(ms.IsReturnIOUNotify,'N') AS IsReturnIOUNotify,
				ISNULL(ms.IsCashInRolling,'N') AS IsCashInRolling		
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		LEFT JOIN dbo.AgentProfileSet aps WITH(NOLOCK) ON aps.AgentCodeIn = ma.wUpLvlAgentCodeIn
		LEFT JOIN dbo.AgentProfileOverdueMarkerSet ms WITH(NOLOCK) ON ma.wUpLvlAgentCodeIn = ms.AgentCodeIn AND ms.RecStatus = 'A'
		WHERE ma.wStatus IN('A','I') AND 
			  ma.wType = 'AGENT' AND 
			  ma.wAgentCodeIn = @pAgentCodeIn
	),cteIOUOverdueAmount AS(
		SELECT AgentCodeIn,SUM(Amount) AS IOUOverdueAmt 
		FROM cteIOU 
		WHERE OverdueDays > (SELECT MIN(IOUOverdueDay) FROM cteAppsSetting) 
		GROUP BY AgentCodeIn
	)
	SELECT ast.AgentCodeIn, 
	       ast.IsOverdueMarkerNotify,
		   IOUOverdueDay = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y',ISNULL(ast.IOUOverdueDay,0),0), --開啟下線過期出碼通知,過期天數才有意義
		   OverIOUAmt = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y',ISNULL(ast.OverIOUAmt,0),0), ---開啟下線過期出碼通知,過期金額才有意義
		   IsChipBNotify = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y' AND ISNULL(cioa.IOUOverdueAmt,0) > ast.OverIOUAmt, ast.IsChipBNotify,'N'), --開啟下線過期出碼通知，並且達道過期條件才有意義
		   IsReturnIOUNotify = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y' AND ISNULL(cioa.IOUOverdueAmt,0) > ast.OverIOUAmt, ast.IsReturnIOUNotify,'N'), --開啟下線過期出碼通知，並且達道過期條件才有意義
		   IsCashInRolling = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y' AND ISNULL(cioa.IOUOverdueAmt,0) > ast.OverIOUAmt, ast.IsCashInRolling,'N'), --開啟下線過期出碼通知，並且達道過期條件才有意義
		   IsOverCondition = IIF(EnableAppsSetting = 'Y' AND ast.IsOverdueMarkerNotify = 'Y' AND ISNULL(cioa.IOUOverdueAmt,0) > ast.OverIOUAmt,'Y','N')  --是否超出設定的貸款過期天期 & 貸款金額
	FROM cteAppsSetting ast
	LEFT JOIN cteIOUOverdueAmount cioa ON cioa.AgentCodeIn = ast.AgentCodeIn

END
GO
