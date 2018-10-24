SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Batch submitted through debugger: SQLQuery4.sql|7|0|C:\Users\lego.ACS\AppData\Local\Temp\~vsEB51.sql
/*
	貴賓房使用率報表
*/

CREATE PROCEDURE [spq].[GetRptVIPUsage]
(
    @pCompNo	  AS	INT ,			-- 0 for all 
    @pFromDate	  AS	DATETIME,		 
	@pToDate	  AS	DATETIME,
	@pLineGrp NVARCHAR(10)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType from dbo.eRollTran WITH (nolock)
	),  cteAllCustWinLossTran AS (
		SELECT RowID, wCompNo, wTableCodeIn, wDate, wStartTime, wEndTime, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wTableCodeIn, wDate, wStartTime, wEndTime, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
	), CustUsage AS (
		SELECT m.wCompNo, m.wTableCodeIn, m.wDate, m.wStartTime, m.wEndTime, m.wRollTranNo 
			FROM cteAllCustWinLossTran m 
			WHERE wDate BETWEEN @pFromDate AND @pToDate
				AND wTableCodeIn IS NOT NULL
				AND (@pCompNo = 0 OR wCompNo = @pCompNo)
		)
	SELECT m.wCompNo, c.wCName AS wCompName, m.wTableCodeIn, t.wTableCName AS wTableName, m.wDate, m.wStartTime, m.wEndTime, rt.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName AS wAgentName
		FROM CustUsage m
			INNER JOIN mTable t ON t.wTableCodeIn = m.wTableCodeIn 
			INNER JOIN cteAllRollTran rt ON m.wRollTranNo = rt.wTranNo 
			INNER JOIN mAgent ag ON ag.wAgentCodeIn = rt.wAgentCodeIn 
			INNER JOIN mCompany c ON c.wCompNo = m.wCompNo 
		WHERE (@pLineGrp = '' OR ag.wLineGrp = @pLineGrp
				OR ag.wViewGrp = @pLineGrp --20170503  R#30577 加上wLineGrp處理
				)
		AND ISNULL(rt.wShowType,'') IN ('','BX','E')
		ORDER BY m.wCompNo, m.wTableCodeIn, m.wDate , m.wStartTime 
END



GO
