SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentProfileOverdueMarkerSet]
(
    @pAgentCodeIn VARCHAR(14)
	/*
	 18.2.1 Get Agent Profile OverdueMarkerSet 下線過期出碼通知
          下線過期出碼通知(zeplin:Taro-股東下線設定->下線過期出碼通知)

    2019-06-22 加上NULL值處理, AgentProfileOverdueMarkerSet沒有Value也要返回Record
	2019-07-05 OverIOUAmt界面以萬為單位，所以返回时除以10000
	   
	   EXEC [apiGet].[SUN_GetAgentProfileOverdueMarkerSet]  '1000010180'
	   EXEC [apiGet].[SUN_GetAgentProfileOverdueMarkerSet]  '10000101860'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteParamInValue AS ( --沒有Value時也要Default 
		SELECT @pAgentCodeIn AS AgentCodeIn
	),
	cteAgentProfileOverdueMarkerSet AS (
		SELECT  RowID,
			AgentCodeIn,
	        IsOverdueMarkerNotify, 
			IOUOverdueDay, 
			OverIOUAmt, 
			IsChipBNotify, 
			IsReturnIOUNotify,
			IsCashInRolling 
	  FROM  dbo.AgentProfileOverdueMarkerSet apoms
	  WHERE  RecStatus = 'A' AND AgentCodeIn = @pAgentCodeIn
	)
	SELECT  RowID = ISNULL(apoms.RowID,0),
			pv.AgentCodeIn,
	        IsOverdueMarkerNotify = ISNULL(apoms.IsOverdueMarkerNotify,'N'), 
			apoms.IOUOverdueDay, 
			apoms.OverIOUAmt/10000 AS OverIOUAmt, 
			apoms.IsChipBNotify, 
			apoms.IsReturnIOUNotify,
			apoms.IsCashInRolling 
	 FROM cteParamInValue pv 
		LEFT JOIN cteAgentProfileOverdueMarkerSet apoms
		ON 1 = 1;
END
GO
