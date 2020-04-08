SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCreditApplication] (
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
		MAX(ca.UpdDt) AS UpdDT,
		MAX(mu.wCName) AS UpdByName
	FROM [SUNERP].[dbo].[CreditApplication] ca
	LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ca.UpdBy = mu.RowID
	WHERE 
		ca.CreditTranRID IS NULL AND ca.RecStatus = 'A' 
		AND ca.UpdDT > @pLatestUpdateTime
END;

GO
