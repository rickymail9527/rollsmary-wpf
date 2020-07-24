SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedRemittanceShift]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	SELECT 
		rs.CompNo,
		rs.CageCodeIn,
		rs.RemittanceDate AS ShiftDate,
		MAX(rs.UpdDT) AS UpdDT,
        MAX(u.wCName) AS UpdByName
	FROM dbo.RemittanceShift rs
	LEFT JOIN RollsMary.dbo.mUsr u WITH (NOLOCK)
		ON rs.UpdBy = u.RowID
	WHERE 
		rs.UpdDT > @pLatestUpdateTime
	GROUP BY 
		rs.CompNo,
        rs.CageCodeIn,
		rs.RemittanceDate

END;




GO
