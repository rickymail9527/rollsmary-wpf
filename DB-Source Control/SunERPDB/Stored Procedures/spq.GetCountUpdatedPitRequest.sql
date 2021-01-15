SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedPitRequest] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的場面提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
	
	SELECT 
		CompNo,
		CageCodeIn,
		COUNT(*) AS RecCount,
		MAX(ptr.UpdDT) AS UpdDT,
		MAX(mu.wCName) AS UpdByName
	FROM dbo.PitTranRequest ptr
	LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ptr.UpdBy = mu.RowID
	WHERE 
		RecStatus IN ('W', 'I', 'C') 
		AND ptr.UpdDT > @pLatestUpdateTime
	GROUP BY 
		CompNo,
		CageCodeIn
	
END;

GO
