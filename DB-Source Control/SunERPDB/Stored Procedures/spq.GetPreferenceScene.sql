SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPreferenceScene]
    (
		@PreferenceSceneRID BIGINT
    )
AS 
    BEGIN	  
	
		SELECT 
		      ps.RowID,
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
			  WHERE (ps.RowID=@PreferenceSceneRID OR  ISNULL(@PreferenceSceneRID,0)=0)


	 
		
    END;



GO
