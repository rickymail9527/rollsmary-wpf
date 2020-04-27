SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSummaryProfileNotifyByAgentCodeIn]
(
   /*
    取得某個戶口的貸款，存儲款，出碼時必須電話通知上線的設定
    版面：RollsMary -> 查數易
	2019-06-28 更改取下線方式
	2019-07-04 增加貸款天數&金額判斷
	2019-07-05 OverIOUAmt不需要乘一萬，set時已經處理  ***s***
	2019-08-09 過期借貸額的判斷需要加上所有下線
	2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示

    EXEC [spq].[GetAgentSummaryProfileNotifyByAgentCodeIn] '1000010856'
   */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
	DECLARE @sEnableAppsSetting VARCHAR(1) = 'N'

	--判斷股東有沒有開啟股東下線功能
	IF dbo.fnGetAgentIsShare(@pAgentCodeIn,'N') = 'Y'
	BEGIN
		SET @sEnableAppsSetting = dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'N')
	END
	ELSE
	BEGIN
		SET @sEnableAppsSetting = dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'Y')
	END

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
	), cteIOU AS (
		--所有下線借貸的過期天數和金額
		SELECT cal.UpLvlAgentCodeIn AS AgentCodeIn,
			   miou.wOutstanding AS Amount,  --尚欠的貸款金額 
			   DATEDIFF(DAY,ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime),dbo.fnUTC8Now()) + 1 - miou.wCreditDay AS OverdueDays --過期天數
		FROM RollsMary.dbo.mAgentIOU miou WITH(NOLOCK)
		INNER JOIN cteAgentlevel cal ON cal.AgentCodeIn = miou.wAgentCodeIn
	),cteAppsSetting AS (
		SELECT  ma.wAgentCodeIn AS AgentCodeIn,
		        ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn,
				ISNULL(ms.IsOverdueMarkerNotify,'N') AS IsOverdueMarkerNotify,
				ISNULL(ms.IOUOverdueDay,0) AS IOUOverdueDay,
				ISNULL(ms.OverIOUAmt,0) AS OverIOUAmt,
				ISNULL(ms.IsChipBNotify,'N') AS IsChipBNotify,
				ISNULL(ms.IsReturnIOUNotify,'N') AS IsReturnIOUNotify,
				ISNULL(ms.IsCashInRolling,'N') AS IsCashInRolling		
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		LEFT JOIN  dbo.AgentProfileOverdueMarkerSet ms WITH(NOLOCK) ON ma.wUpLvlAgentCodeIn = ms.AgentCodeIn AND ms.RecStatus = 'A'
		WHERE ma.wStatus IN('A','I') AND 
			  ma.wType = 'AGENT' AND 
			  ma.wAgentCodeIn = @pAgentCodeIn
	),cteIOUOverdueAmount AS(
		SELECT AgentCodeIn,SUM(Amount) AS IOUOverdueAmt 
		FROM cteIOU 
		WHERE OverdueDays > (SELECT MIN(IOUOverdueDay) FROM cteAppsSetting) 
		GROUP BY AgentCodeIn
	)
  SELECT        cas.AgentCodeIn,
				cas.IsOverdueMarkerNotify,
				IIF(@sEnableAppsSetting = 'Y' AND cas.IsOverdueMarkerNotify = 'Y',cas.IOUOverdueDay,0) AS IOUOverdueDay,
				IIF(@sEnableAppsSetting = 'Y' AND cas.IsOverdueMarkerNotify = 'Y',cas.OverIOUAmt,0) AS OverIOUAmt,
				IIF(@sEnableAppsSetting = 'Y' AND cas.IsOverdueMarkerNotify = 'Y' AND ISNULL(iou.IOUOverdueAmt,0) > cas.OverIOUAmt, cas.IsChipBNotify,'N') AS IsChipBNotify,
				IIF(@sEnableAppsSetting = 'Y' AND cas.IsOverdueMarkerNotify = 'Y' AND ISNULL(iou.IOUOverdueAmt,0) > cas.OverIOUAmt, cas.IsReturnIOUNotify,'N') AS IsReturnIOUNotify,
				IIF(@sEnableAppsSetting = 'Y' AND cas.IsOverdueMarkerNotify = 'Y' AND ISNULL(iou.IOUOverdueAmt,0) > cas.OverIOUAmt, cas.IsCashInRolling,'N') AS IsCashInRolling,
				IIF(@sEnableAppsSetting = 'Y',IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'N',ISNULL(ap.IsBeforeMarkerNotify,'N'),ISNULL(aplvl.IsBeforeMarkerNotify,'N')),'N') AS IsBeforeMarkerNotify	
  FROM cteAppsSetting cas
  LEFT JOIN cteIOUOverdueAmount iou ON iou.AgentCodeIn = cas.AgentCodeIn 
  LEFT JOIN [dbo].[AgentProfileConditionSet] aplvl 
         ON cas.UpLvlAgentCodeIn = aplvl.AgentCodeIn 
		 AND aplvl.RecStatus = 'A' 
		 AND aplvl.ProfileTranType = 'D'
  LEFT JOIN [dbo].[AgentProfileConditionSet] ap 
         ON cas.AgentCodeIn = ap.AgentCodeIn 
		 AND ap.RecStatus = 'A' 
		 AND ap.ProfileTranType = 'I'
END
GO
