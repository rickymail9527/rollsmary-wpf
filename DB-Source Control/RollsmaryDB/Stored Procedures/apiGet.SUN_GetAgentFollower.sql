SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentFollower]
(
	/*
		版面：當Rollsmary 新增/修改/刪除 某一個戶口/戶口資料時, 會直接經下面API射data去一熊後台
		Remark:新版太陽城apps 將取代現有的API
			   將以Rollsmary主動傳數據, 使一熊能實時取得戶口數據

		EXEC [apiGet].[SUN_GetAgentFollower] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000031235"},{"wAgentCodeIn":"5000029651"}]'
		2019-11-25 OP#34700, FEATURE [新會籍] apiSUN/V1 API  Update 獲取 MD和VIP 主-跟進人
	*/
	@pAgentList NVARCHAR(max)  --爲了方便處理,可以接收Json或單個Agent(不是Json格式)
)
AS

BEGIN
   /*
    DECLARE @sRtn TABLE (
	   wAgentCodeIn   VARCHAR(14),
	   wMainFollowerGroup VARCHAR(15),
	   wMainFollower NVARCHAR(200)
    );
    SELECT * FROM @sRtn AS sr; RETURN;
	*/
	CREATE TABLE #sAgentList_SUN_GetAgentFollower (
	   wIndex INT IDENTITY(1,1),
	   wAgentCodeIn varchar(14)
	);
	--
	IF ISNULL(@pAgentList,'') <> '' 
	   BEGIN
		   IF  @pAgentList LIKE '%{%'
		   BEGIN
	   			INSERT #sAgentList_SUN_GetAgentFollower(wAgentCodeIn)
				 SELECT wAgentCodeIn
					FROM OPENJSON(@pAgentList)
					WITH(
					 wAgentCodeIn varchar(14)
					);
		   END
		   ELSE 
		   BEGIN
		 		INSERT #sAgentList_SUN_GetAgentFollower(wAgentCodeIn)
					VALUES(@pAgentList);
		   END
	   END

	SELECT maf.wAgentCodeIn, wDeptCode_CRM AS wMainFollowerGroup, mt.wName +'-'+mu.wCName + N'(主)'AS  wMainFollower
	   FROM dbo.mAgentFollow maf 
	   INNER JOIN #sAgentList_SUN_GetAgentFollower sagls ON sagls.wAgentCodeIn = maf.wAgentCodeIn
	   INNER JOIN mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
	   INNER JOIN dbo.mDepartment md ON maf.wDeptRid = md.RowID AND md.wActive = 'A'
	   INNER JOIN dbo.mTeam mt	ON maf.wTeamRid = mt.RowID AND mt.wStatus = 'A'
	   INNER JOIN dbo.mUsr mu	ON mafd.wUsrRid = mu.RowID AND mu.wStatus = 'ACTIVE'
	 WHERE maf.wStatus = 'A' AND maf.wYearMth = ''  AND wDeptCode_CRM IN ('MD','VIP') AND mafd.wIsMainInCharge = 'Y' 
	 ORDER BY maf.wAgentCodeIn

	IF OBJECT_ID('tempdb..#sAgentList_SUN_GetAgentFollower') IS NOT NULL
		DROP TABLE #sAgentList_SUN_GetAgentFollower;
END






GO
