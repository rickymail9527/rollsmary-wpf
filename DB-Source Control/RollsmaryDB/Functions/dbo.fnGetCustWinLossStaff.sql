SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetCustWinLossStaff]
(
	/*
	版面：場面平面圖， Ipad場面平面圖
	Remark:用於 [spq].[GetFloorPlan] Get FollwStaff

	SELECT [dbo].[fnGetCustWinLossStaff](20)
	*/
	
	@pCustWinLossTranRID   bigint
)
RETURNS nvarchar(200)
AS
BEGIN
	DECLARE @sFollowStaff nvarchar(200)	

	SELECT 	@sFollowStaff  = @sFollowStaff  + u.wCName + ', '
			FROM [dbo].[eCustWinLossStaff] as st INNER JOIN 
			mUsr AS u ON st.wFollowBy = u.RowID
			WHERE u.wCName  is not null AND st.RowID = @pCustWinLossTranRID
			GROUP BY u.wCName;

	RETURN @sFollowStaff;
END
GO
