SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetAgentActivityList_SUNPPL]
/*
	Description:
	************
	OP# 40739
	[Sunpeople CRM] 旅程記錄顯示優化

	Remarks: 
	********
	reference SP 
	RollsMary.[apiGet].[SUNMD_GetAgentTripLstByRowID]
	
	Example Execution:
	******************
	exec apiGet.GetAgentActivityList_SUNPPL 1000010180, 1, 10
	exec apiGet.GetAgentActivityList_SUNPPL 1000029724, 1, 10
	

	*/
	@pAgentCodeIn VARCHAR(14),
	@pPageNum INT,
	@pPageSize INT

    
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
	@sAgentCodeIn varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	/*
	DECLARE @sResult TABLE
	(
		Rowid	BIGINT,
		StartDatetime DATETIME2(7),
		EndDatetime DATETIME2(7),
		Title NVARCHAR(30),
		Type VARCHAR(30), -- (wTripType)
		Location VARCHAR(50),
		CreatedBy VARCHAR(10)
	)
	*/
	;WITH cteLocation AS (
		SELECT mc.wLocation,
			mc.wLocationGrp
		FROM RollsMary.dbo.mCompany mc
		GROUP BY mc.wLocation,
			mc.wLocationGrp
	), 
	cteRtn AS (
		SELECT 
			et.RowID AS Rowid,
			et.wCreateDateTime AS CreateDateTime,
			et.wStartDateTime AS StartDatetime,
			et.wEndDateTime AS EndDatetime,
			et.wTripTitle AS Title,
			mc.wLocation AS [Location],
			et.wTripType AS [Type],
			ISNULL(mu.wCName, '') AS CreatedBy
		FROM RollsMary.dbo.eTrip et
		INNER JOIN cteLocation mc
			ON mc.wLocationGrp = et.wLocationGrp
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = et.wCreateBy
		WHERE 
			et.wAgentCodeIn = @sAgentCodeIn
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteRtn
	)
	SELECT 
	cr.Rowid,
    cr.StartDatetime,
    cr.EndDatetime,
    cr.Title,
    cr.[Location],
    cr.[Type],
    cr.CreatedBy,
	tc.RecordCount
	FROM cteRtn cr,tCount tc
	ORDER BY
    	cr.StartDatetime DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY
	
	

END
GO
