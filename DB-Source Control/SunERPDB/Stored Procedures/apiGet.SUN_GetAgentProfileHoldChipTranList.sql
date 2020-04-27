SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileHoldChipTranList]
(
    /*
	API SUNV2
		18.7.1 getAgentProfileHoldChipTranList 凍結下線存款
	
	  2019-06-24 參照API, 更改Return  Value
	  2019-06-27 Fix bug,應該參數是上線AgentCodeIn，查詢下線記錄，不是查詢自己
	  2019-06-28 更改取下線方式
	  2019-07-04 add AgentCodeDisplay 字段
	  2019-07-05 HoldChipAmt界面以萬為單位，所以返回时除以10000

	exec [apiGet].[SUN_GetAgentProfileHoldChipTranList] '1000010180'
*/
        @pAgentCodeIn VARCHAR(14)   --上線
)
AS
BEGIN
SET NOCOUNT ON;

    DECLARE @sYearMth VARCHAR(6) = CONVERT(VARCHAR(6), dbo.fnUTC8Now(), 112);

    ;WITH cteSubAgent AS
	(
	    --下線
		SELECT ma.wAgentCodeIn AS AgentCodeIn,
		  ma.wAgentCode AS AgentCode, 
		  ma.wCName AS AgentCName
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT' 
		  AND (ma.wStatus = 'A' OR ma.wStatus = 'I') AND ma.wIsShareGrp = ''
	) 
	SELECT aphc.RowID,
			aphc.AgentCodeIn,
			ma.wAgentCode AS AgentCode,
			CONCAT(ma.wAgentCode, ' | ', ma.wCName) AS AgentCodeDisplay,
			ma.wCName AS AgentCName,
			aphc.RequestRefNo,
			aphc.HoldStatus,
			aphc.CrtTimestamp,
			aphc.HoldType,
			aphc.ExpiryType,
			aphc.ExpiryDate,
			aphc.CurrCode,
			aphc.HoldChipAmt/10000 AS HoldChipAmt ,
			aphc.ConfirmCompNo,
			mc.wCName AS ConfirmCompCName,
			aphc.ConfirmBy,
			u.wCName AS ConfirmByCName,
			aphc.UpdDT
		FROM dbo.AgentProfileHoldChipTran aphc
		INNER JOIN cteSubAgent sa ON sa.AgentCodeIn = aphc.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON aphc.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mCompany mc WITH(NOLOCK) ON aphc.ConfirmCompNo = mc.wCompNo
		LEFT JOIN  RollsMary.dbo.mUsr u ON u.RowID = aphc.ConfirmBy
		WHERE aphc.RecStatus = 'A' 
END;

GO
