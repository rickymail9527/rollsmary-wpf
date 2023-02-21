SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPreferenceSceneList]
    (
		@pPreferenceSceneRID BIGINT=0,
		@pRecStatus VARCHAR(1),
		@pDeptCode VARCHAR(20) ,
		@pSysPage VARCHAR(30),
		@pPageSize		INT = 999,
		@pPageNum		INT = 1,
	    @pToTalCount    int OUTPUT
    )
AS 
    BEGIN	  


		SET @pToTalCount=(SELECT COUNT(1)    FROM dbo.PreferenceScene ps 	
			  INNER JOIN RollsMary.dbo.mDepartment md ON md.RowID=ps.DeptRID
			  left JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ps.UpdBy
			  left JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=ps.CrtBy
			  WHERE (ps.RowID=@pPreferenceSceneRID OR  ISNULL(@pPreferenceSceneRID,0)=0) AND 
				(ps.RecStatus=@pRecStatus OR ISNULL(@pRecStatus,'') ='') AND 
				(ps.DeptCode=@pDeptCode OR ISNULL(@pDeptCode,'')='') AND
                (ps.SysPage=@pSysPage OR ISNULL(@pSysPage,'')=''))
	
	 IF ISNULL(@pPageNum,0)=0 BEGIN 
		 SET @pPageNum=1;
	 END
    

		;WITH cteSceneSettingNum AS (
			SELECT pse.RowID AS PreferenceSceneRID,COUNT(1) AS PreferenceSettingNum 
			FROM dbo.PreferenceScene pse
			INNER JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSceneRID=pse.RowID AND psd.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
			WHERE pse.RecStatus='A'
			GROUP BY pse.RowID
		)		
		SELECT 
		      ps.RowID PreferenceSceneRID,
			  ISNULL(cte.PreferenceSettingNum,0) PreferenceSettingNum,
              ps.DeptRID,
              ps.DeptCode,
			  md.wCName DeptCName,
			  md.wEName  DeptEName,
              ps.SysPage,
              ps.SceneName,
              ps.RecStatus,
              ps.UpdBy,
			  ISNULL(mu.wName,'') UpdByName,
			  ISNULL(mu.wCName,'') UpdByCName,
              ps.UpdDT,
              ps.CrtBy,
			 ISNULL( mu2.wCName,'') CrtByCName,
			 ISNULL( mu2.wName,'') CrtByName,
              ps.CrtTimestamp			  
			  FROM dbo.PreferenceScene ps 	
			  INNER JOIN RollsMary.dbo.mDepartment md ON md.RowID=ps.DeptRID
			  left JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ps.UpdBy
			  left JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=ps.CrtBy
			  LEFT JOIN cteSceneSettingNum cte ON cte.PreferenceSceneRID=ps.RowID
			  WHERE (ps.RowID=@pPreferenceSceneRID OR  ISNULL(@pPreferenceSceneRID,0)=0)	AND 
					(ps.RecStatus=@pRecStatus OR ISNULL(@pRecStatus,'') ='') AND 
					(ps.DeptCode=@pDeptCode OR ISNULL(@pDeptCode,'')='') AND
					(ps.SysPage=@pSysPage OR ISNULL(@pSysPage,'')='')
			  ORDER BY   ps.CrtTimestamp	
			  OFFSET  (@pPageNum - 1) * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY OPTION  ( RECOMPILE )
	 
		
    END;



GO
