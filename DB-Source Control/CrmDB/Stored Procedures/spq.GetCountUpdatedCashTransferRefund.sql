SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCashTransferRefund] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的場面提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
	
	SELECT 
		COUNT(1) AS RecCount,
		MAX(ctr.wUpdDt) AS UpdDT,
		MAX(mu.wCName) AS UpdByName
	FROM [CRM].[dbo].[eCashTransferRefund] ctr
	LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ctr.wUpdBy = mu.RowID
	WHERE 
		ctr.wStatus IN ('P', 'A') 
		AND ctr.wUpdDT > @pLatestUpdateTime
	HAVING MAX(ctr.wUpdDt) IS NOT NULL
END;

GO
