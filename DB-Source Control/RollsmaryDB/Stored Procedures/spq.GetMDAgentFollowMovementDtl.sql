SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMDAgentFollowMovementDtl] (
/*
版面:新代理跟進管理Dtl
	EXEC [spq].[GetMDAgentFollowMovementDtl] 0,'',''
	EXEC [spq].[GetMDAgentFollowMovementDtl] 10000000010101,10000000019753,'','Y'

*/
	@pAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
    @pUsrRid BIGINT , --預留, 用於Check是否有權限
    @pLineGrp NVARCHAR(10),  --預留, 用於Check是否有權限Get
	@pIsOnlyAgentFollowMovementDtl VARCHAR(1) = 'N'  --Y/N Y:仅修改的数据   N:包括所有的数据
)
AS
BEGIN
	SET NOCOUNT ON;
	--戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
	DECLARE @sRtnFollowMovementDtl AS TABLE(
		wIndex  INT IDENTITY( 1,1 ),--自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
		wFromTable  VARCHAR(30),--eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
		RowID  BIGINT,--eAgentFollowMovementDtl.RowID,默認為0
		wAgentCode_Display  NVARCHAR(30), --戶口編號 *Join Later*
		wAgentCName  NVARCHAR(50),--戶口名稱   *Join Later*
		wTeamName_org NVARCHAR(40),-- 跟進組別(現) *Join Later*
		wUsrCName_org NVARCHAR(30),--跟進員工(現), *Join Later*
		wIsMainInCharge_org CHAR(1),-- 主/副跟進(現)  
		wAction CHAR(1),-- U/I/D =改/新/刪,
		wTeamName NVARCHAR(40),-- 跟進組別(新)  *Join Later*
		wUsrCName NVARCHAR(30),--跟進員工(新), *Join Later*
		wIsMainInCharge CHAR(1),-- 主/副跟進(新),
		wAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
		wAgentFollowDtlRid BIGINT NULL,
		wAgentCodeIn VARCHAR(14),
		wTeamRid_org  BIGINT NULL,
		wUsrRid_org BIGINT NULL,
		wTeamRid  BIGINT NULL,
		wUsrRid BIGINT NULL,
		wDeptRid BIGINT NULL,
		wUpdDt  DATETIME2(7),
		wUpdBy  BIGINT,
		wIsCommOrg CHAR(1), 
		wIsCommNew CHAR(1),
		wActionCode             VARCHAR(15),
        wActionDesc             VARCHAR(20),
        wActionRemark           NVARCHAR(50),
		wType	VARCHAR(10)
	);
	--select * from @sRtnFollowMovementDtl 
	--return;
	CREATE TABLE #sMDAgentLst (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt	  DATETIME2(7)
    );
	
	/*************************************
	主要Logic:
	Relate: mAgentFollow, mAgentFollowDtl, mAgent, mUsr, mTeam
	Step1:先從eAgentFollowMovementDtl裏面找記錄,放到 (現) & (新) wFromTable='eAgentFollowMovementDtl'
	Step2: 排除Step1的,再從mAgentFollow, mAgentFollowDtl裏面找出記錄,放到(現) wFromTable='mAgentFollowDtl'
	Step3:再從dbo.fnGetMDAgentLst()找出市場部未有Follow的, 只有戶口信息 wFromTable='mAgent'

	**********************************************/

	--Step1:先從eAgentFollowMovementDtl裏面找記錄,放到 (現) & (新)
	;WITH cteAllAgentFollowMovementDtl
	AS (
		SELECT eafmd.RowID,
			   eafmd.wAgentFollowMovementRid,
			   eafmd.wAgentFollowDtlRid,
			   eafmd.wAgentCodeIn,
			   eafmd.wTeamRid,
			   eafmd.wUsrRid,
			   eafmd.wIsMainInCharge,
			   eafmd.wTeamRid_org,
			   eafmd.wUsrRid_org,
			   eafmd.wIsMainInCharge_org,
			   eafmd.wAction,
			   eafmd.wUpdDt,
			   eafmd.wUpdBy,
			   eafmd.wIsCommOrg,
			   eafmd.wIsCommNew,
			   eafmd.wActionCode,
			   eafmd.wActionDesc,
			   eafmd.wActionRemark,
			   eafmd.wType
		FROM dbo.eAgentFollowMovementDtl AS eafmd WITH (NOLOCK)
		UNION ALL
		SELECT vafmd.RowID,
			   vafmd.wAgentFollowMovementRid,
			   vafmd.wAgentFollowDtlRid,
			   vafmd.wAgentCodeIn,
			   vafmd.wTeamRid,
			   vafmd.wUsrRid,
			   vafmd.wIsMainInCharge,
			   vafmd.wTeamRid_org,
			   vafmd.wUsrRid_org,
			   vafmd.wIsMainInCharge_org,
			   vafmd.wAction,
			   vafmd.wUpdDt,
			   vafmd.wUpdBy,
			   vafmd.wIsCommOrg,
			   vafmd.wIsCommNew,
			   vafmd.wActionCode,
			   vafmd.wActionDesc,
			   vafmd.wActionRemark,
			   vafmd.wType
		FROM arch.vwAgentFollowMovementDtl AS vafmd WITH (NOLOCK)
	)
	INSERT INTO @sRtnFollowMovementDtl(wFromTable,RowID, wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wAction, wUpdDt, wUpdBy, wActionCode, wActionDesc, wActionRemark, wType)
		SELECT 'eAgentFollowMovementDtl' AS wFromTable,afmd.RowID, afmd.wAgentFollowMovementRid, afmd.wAgentFollowDtlRid, afmd.wAgentCodeIn, afmd.wTeamRid, afmd.wUsrRid, afmd.wIsMainInCharge, afmd.wTeamRid_org, afmd.wUsrRid_org, afmd.wIsMainInCharge_org, afmd.wAction, afmd.wUpdDt, afmd.wUpdBy, afmd.wActionCode, afmd.wActionDesc, afmd.wActionRemark, afmd.wType
		FROM cteAllAgentFollowMovementDtl AS afmd
		WHERE afmd.wAgentFollowMovementRid = @pAgentFollowMovementRid AND @pAgentFollowMovementRid <> 0; 

	IF @pIsOnlyAgentFollowMovementDtl <> 'Y'
	BEGIN
		  INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

		--Step2: 排除Step1的,再從mAgentFollow, mAgentFollowDtl裏面找出記錄,放到(現)
		;WITH cteFollowDtl AS(
			SELECT 0 AS RowID, @pAgentFollowMovementRid AS wAgentFollowMovementRid,mafd.RowID AS wAgentFollowDtlRid,maf.wAgentCodeIn,maf.wTeamRid AS wTeamRid_org,mafd.wUsrRid AS wUsrRid_org,
			mafd.wIsMainInCharge AS wIsMainInCharge_org, NULL AS wAction, mafd.wIsComm AS wIsCommOrg
			 FROM dbo.mAgentFollowDtl mafd 
				INNER JOIN dbo.mAgentFollow maf
					ON mafd.wAgentFollowRid = maf.RowID
					AND ISNULL(maf.wYearMth,'') = '' AND ISNULL(mafd.wYearMth,'') = ''
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = maf.wAgentCodeIn
				LEFT OUTER JOIN @sRtnFollowMovementDtl AS rfmd --排除Step1的
					ON mafd.RowID = rfmd.wAgentFollowDtlRid
			  WHERE mafd.wStatus = 'A' AND maf.wStatus = 'A' AND rfmd.RowID IS NULL
			)
			INSERT INTO @sRtnFollowMovementDtl(wFromTable,RowID, wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wIsCommOrg, wAction, wUpdDt, wUpdBy)
				SELECT 'mAgentFollowDtl' AS wFromTable,cteFollowDtl.RowID, cteFollowDtl.wAgentFollowMovementRid, cteFollowDtl.wAgentFollowDtlRid, cteFollowDtl.wAgentCodeIn, NULL, NULL, NULL, cteFollowDtl.wTeamRid_org, cteFollowDtl.wUsrRid_org, cteFollowDtl.wIsMainInCharge_org, cteFollowDtl.wIsCommOrg, cteFollowDtl.wAction, NULL, NULL
				 FROM cteFollowDtl;

			;WITH ctefgmal AS(
				SELECT fgmal.wAgentCodeIn 
					FROM #sMDAgentLst fgmal LEFT JOIN
						 @sRtnFollowMovementDtl AS rfmd ON fgmal.wAgentCodeIn = rfmd.wAgentCodeIn AND rfmd.wFromTable IN('eAgentFollowMovementDtl','mAgentFollowDtl') 
					WHERE rfmd.wAgentCodeIn IS NULL
				)
			INSERT INTO @sRtnFollowMovementDtl(wFromTable,RowID, wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wIsCommOrg, wAction, wUpdDt, wUpdBy)
				SELECT 'mAgent' AS wFromTable,0 AS RowID, @pAgentFollowMovementRid, 0 AS wAgentFollowDtlRid, ctefgmal.wAgentCodeIn, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
				 FROM ctefgmal;

	END
		--Update wAgentCode_Display  &  wAgentCName
		UPDATE rfmd SET rfmd.wAgentCode_Display  = m.wAgentCode_Display,rfmd.wAgentCName = m.wCName
			FROM @sRtnFollowMovementDtl as rfmd INNER JOIN
				 dbo.mAgent AS m ON rfmd.wAgentCodeIn = m.wAgentCodeIn;

			 		--Update 跟进组别wTeamName_org
		UPDATE rfmd SET rfmd.wTeamName_org  = t.wName
			FROM @sRtnFollowMovementDtl AS rfmd INNER JOIN
				 dbo.mTeam AS t ON rfmd.wTeamRid_org = t.RowID
			WHERE t.wStatus = 'A' AND rfmd.wTeamRid_org IS NOT NULL;

		UPDATE rfmd SET rfmd.wTeamName  = t.wName
			FROM @sRtnFollowMovementDtl AS rfmd INNER JOIN
				 dbo.mTeam AS t ON rfmd.wTeamRid = t.RowID
			WHERE t.wStatus = 'A' AND rfmd.wTeamRid IS NOT NULL;

	   --Update 跟進員工

	   UPDATE rfmd SET rfmd.wUsrCName_org  = u.wCName
		 FROM @sRtnFollowMovementDtl AS rfmd INNER JOIN
			 dbo.mUsr As u ON rfmd.wUsrRid_org = u.RowID
		 WHERE rfmd.wUsrRid_org IS NOT NULL;

	   UPDATE rfmd SET rfmd.wUsrCName  = u.wCName
		 FROM @sRtnFollowMovementDtl AS rfmd INNER JOIN
			 dbo.mUsr As u ON rfmd.wUsrRid= u.RowID
		  WHERE rfmd.wUsrRid IS NOT NULL;

		--Update Department Rid
		UPDATE rfmd SET rfmd.wDeptRid  = d.RowID
		 FROM @sRtnFollowMovementDtl AS rfmd 
		 INNER JOIN dbo.mUsr As u ON rfmd.wUsrRid_org= u.RowID
		 INNER JOIN dbo.mDepartment AS d on d.wCode = u.wDept AND d.wUserLineGrp = ''
		 WHERE rfmd.wUsrRid IS NOT NULL;



	SELECT *  FROM @sRtnFollowMovementDtl ORDER BY wAgentCode_Display, wTeamName_org, wUsrCName_org,wTeamName,wUsrCName  ;

	IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	DROP TABLE #sMDAgentLst;
END


GO
