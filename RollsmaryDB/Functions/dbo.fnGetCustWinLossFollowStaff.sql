SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCustWinLossFollowStaff]
(
	/*
	版面：場面平面圖， Ipad場面平面圖
	Remark:用於 [spq].[GetFloorPlan] Get FollwStaff

	SELECT * from [dbo].[fnGetCustWinLossStaff_test](10000000020883)
	*/
	@pCustWinLossTranRID   BIGINT

)
RETURNS @sList TABLE
    (
      RowId BIGINT,
      wFollowBy NVARCHAR(200)
    )
AS
    BEGIN
    
		
			INSERT  INTO @sList (RowId,wFollowBy)
			SELECT  st.wFollowBy, u.wCName 
				FROM [dbo].[eCustWinLossStaff] AS st INNER JOIN 
				mUsr AS u ON st.wFollowBy = u.RowID
			WHERE u.wCName  IS NOT NULL 
			AND st.wCustWinLossTranRID = @pCustWinLossTranRID
			AND st.wStatus = 'O'
			GROUP BY st.wFollowBy, u.wCName;

        RETURN;
    END;


GO
