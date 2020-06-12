SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPreferenceProfile]
(	
	    @pDeptCode  VARCHAR(20)='FRONT',
		@pSysPage VARCHAR(30)='PitPad_CheckOut',
		@pRefRID BIGINT='1000044076',
		@pRefTable   VARCHAR(50)   ='mAgent'
)
AS 
   BEGIN	  

		CREATE TABLE #sPreferenceCombineName(
			RowID BIGINT,
			PreferenceCd VARCHAR(50),
			HeaderPreferenceRID  BIGINT,
			HeaderPreferenceCName NVARCHAR(100),
			CName NVARCHAR(2000),
			EName VARCHAR(2000),
			CNameWithoutHeaderName   NVARCHAR(2000)
		)

			;WITH cteCombineName AS (	   
			SELECT ps.RowID ,
				   ps.PreferenceCd,
				   ps.RowID HeaderPreferenceRID,
				   ps.CName AS HeaderPreferenceCName,
				   ps.EName AS EName,
				   ps.CName AS CName,
				   '' AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			WHERE ps.PreferenceLevel = 1 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID, ps.PreferenceCd,
				   ps2.RowID HeaderPreferenceRID,
				   ps2.CName AS HeaderPreferenceCName,
				   (ps2.EName+' > '+ps.EName) AS EName,
				   (ps2.CName+' > '+ps.CName) AS CName,
				   (ps.CName) AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			WHERE ps.PreferenceLevel = 2 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID,
				   ps.PreferenceCd,
				   ps3.RowID HeaderPreferenceRID,
				   ps3.CName AS HeaderPreferenceCName,
				   (ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,
				   (ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName,
				   (ps2.CName+' > '+ps.CName) AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd  AND ps3.RecStatus='A'
			WHERE ps.PreferenceLevel = 3 AND ps.RecStatus='A'
			UNION ALL 
			SELECT ps.RowID,
				   ps.PreferenceCd,
				   ps4.RowID AS HeaderPreferenceRID,
				   ps4.CName AS HeaderPreferenceCName,
				   (ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,
				   (ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName,
				   (ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd AND ps4.RecStatus='A'
			WHERE ps.PreferenceLevel = 4  AND ps.RecStatus='A'
		)
		INSERT INTO #sPreferenceCombineName
		(
			RowID,
			PreferenceCd,
			HeaderPreferenceRID,
			HeaderPreferenceCName,
			CName,
			EName,
			CNameWithoutHeaderName
		)
		SELECT 
		ccn.RowID,
		ccn.PreferenceCd,
		ccn.HeaderPreferenceRID,
		ccn.HeaderPreferenceCName,
		ccn.CName,
		ccn.EName,
		ccn.CNameWithoutHeaderName
		FROM cteCombineName ccn
	
		

		

		;WITH  ctPreferenceSceneSettingTree AS
							(
										SELECT 1 AS level, 
												ps.RowID AS PreferenceSettingRID,
												ps.PreferenceCd,
												ps.ParentCd,
												ps.IsOption ,
												CASE WHEN ISNULL(psd.RowID,0)!=0 OR ISNULL(pse.SysPage,'')=@pSysPage  THEN 'Y' ELSE  'N' END AS IsExist ,
												CASE WHEN ISNULL(psd.RowID,0)!=0   THEN psd.IsReadOnly ELSE  'N' END AS IsReadOnly 												
										FROM dbo.PreferenceSetting ps
										LEFT JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=ps.RowID AND psd.RecStatus='A'  AND @pSysPage<>''-- AND ISNULL(@pPrefereneceSettingRID,0)<>0
										LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND (ISNULL(pse.DeptCode,'')=@pDeptCode AND ISNULL(pse.SysPage,'')=@pSysPage)
									WHERE  ps.RecStatus='A'  AND (pse.RowID IS NOT NULL OR  ISNULL(pse.SysPage,'')=@pSysPage) 							
										UNION ALL 
										SELECT s.level+1,
											   a.RowID AS PreferenceSettingRID,
											   a.PreferenceCd,
											   a.ParentCd,
											   CASE WHEN s.IsOption='Y' THEN s.IsOption ELSE a.IsOption   END AS IsOption ,
												CASE WHEN s.IsExist='Y'
												THEN
														s.IsExist
												ELSE 
														CASE WHEN  EXISTS(SELECT 1 FROM PreferenceSceneDtl psd
																				INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A'
																				WHERE  ((pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage)   OR (ISNULL(@pSysPage,'')='' ))
																				AND 	psd.PreferenceSettingRID=a.RowID AND psd.RecStatus='A' 
																		 ) 
															 THEN
																			'Y'
															 ELSE
																			'N' 														
															 END
												END  IsExist,
												CASE WHEN s.IsReadOnly='Y'	THEN 
												
													ISNULL(s.IsReadOnly,'N') ELSE
																			cASE WHEN EXISTS(SELECT 1 FROM PreferenceSceneDtl psd
																								INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND  (ISNULL(@pSysPage,'')<>'')
																								WHERE  ((pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage)   OR (ISNULL(@pSysPage,'')='' ))
																								AND 	psd.PreferenceSettingRID=a.RowID AND psd.RecStatus='A' AND psd.IsReadOnly='Y')
																			 THEN
																							'Y'
																			 ELSE
																							'N' 														
																		 	END
												    END IsReadOnly
										FROM PreferenceSetting a
										INNER JOIN ctPreferenceSceneSettingTree s ON a.ParentCd = s.PreferenceCd 
										WHERE a.RecStatus='A'
		)
			SELECT DISTINCT cte.PreferenceSettingRID,CTE.PreferenceCd,CTE.ParentCd,cte.IsExist,cte.IsReadOnly 
				INTO #tmpDistinctPreferenceSceneSettingTree
				FROM ctPreferenceSceneSettingTree CTE



		;WITH ctePreferenceSceneTranGroupParentLst  AS (
			  SELECT DISTINCT parent.RowID AS PreferenceSettingRID
			 FROM dbo.PreferenceTran pt 
			 INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=pt.PreferenceRID 
			 INNER JOIN dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd
			 INNER JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=parent.RowID AND psd.RecStatus='A'  AND psd.IsMust='Y'
			 INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND ps.RecStatus='A'
			WHERE pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode AND pt.RecStatus='A' AND pt.IsOther='N' AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID
		)
		,cteIsMustList  AS (
			SELECT psd.PreferenceSceneRID,psd.PreferenceSettingRID,psd.IsMust FROM  dbo.PreferenceScene ps
			INNER JOIN dbo.PreferenceSceneDtl psd ON ps.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
			LEFT JOIN ctePreferenceSceneTranGroupParentLst  ctepstgp  ON ctepstgp.PreferenceSettingRID=psd.PreferenceSettingRID 
			WHERE ps.SysPage=@pSysPage AND ps.DeptCode=@pDeptCode AND ps.RecStatus='A' AND psd.IsMust='Y' AND ctepstgp.PreferenceSettingRID IS NULL
		),ctePreferenceSceneList AS (
			SELECT psd.PreferenceSettingRID,psd.IsMust FROM  dbo.PreferenceScene ps
			INNER JOIN dbo.PreferenceSceneDtl psd ON ps.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
			WHERE ps.SysPage=@pSysPage AND ps.DeptCode=@pDeptCode AND ps.RecStatus='A' 
		),cteResult AS(
		SELECT pt.PreferenceRID AS PreferenceSettingRID,
			   pt.RowID AS PreferenceTranRID,		
			   pt.RefTable,
               pt.RefRid,		
			   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
			   pcn2.HeaderPreferenceCName,
			   CASE WHEN   pt.IsOther ='Y' THEN pcn2.CNameWithoutHeaderName else  pcn.CNameWithoutHeaderName END   AS  ParentPreferenceName,			
			   CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue else  ps.CName END  AS PreferenceName,
               pt.PreferenceType,
               pt.IsLike,		
               pt.IsOther,
               pt.Remark,
               pt.SysPage,
			   '' IsMust,
			   ps.PreferenceCd,
			   CASE WHEN   pt.IsOther ='Y' THEN pt.PreferenceRID else   pcn.RowID  END  AS ParentSettingRID,
			   CASE WHEN   pt.IsOther ='Y' THEN ps.PreferenceCd else   ps.ParentCd  END     ParentCd,
               pt.UpdBy,
               pt.UpdDT
		FROM dbo.PreferenceTran pt
		LEFT JOIN dbo.PreferenceSetting ps ON ps.RowID=pt.PreferenceRID AND ps.RecStatus='A'
		LEFT JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=ps.ParentCd		
     	LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.RowID=pt.PreferenceRID		
		WHERE pt.RecStatus='A' AND pt.PreferenceType='CUSTOM' AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID		
	 UNION ALL
        SELECT cteiml.PreferenceSettingRID,
			   0 AS PreferenceTranRID,           
			   @pRefTable AS RefTable,
			   @pRefRID AS RefRid,	
			   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
			   pcn2.HeaderPreferenceCName,
			   pcn.CNameWithoutHeaderName AS  ParentPreferenceName,	   
			   ps.CName AS PreferenceName,
			   ps.PreferenceType,
			   '' AS IsLike,
			   '' AS IsOther,
			   '' AS Remark,    				
			   '' AS SysPage,
			   CAST(cteiml.IsMust AS VARCHAR(1)) IsMust,
			   ps.PreferenceCd,
		       cteiml.PreferenceSettingRID AS ParentSettingRID,
			   ps.ParentCd,  
			   0 AS   UpdBy,
			   ''  as  UpdDT
		 FROM cteIsMustList cteiml
		 LEFT JOIN dbo.PreferenceSetting ps ON ps.RowID=cteiml.PreferenceSettingRID AND ps.RecStatus='A' 
     	 LEFT JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=ps.ParentCd		
		 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.RowID=cteiml.PreferenceSettingRID	
		 WHERE ps.PreferenceType='CUSTOM' 		 
	) ,cteLastUpdatedBy as(
		 		 SELECT ROW_NUMBER() OVER( PARTITION BY 		ISNULL(cte.ParentSettingRID,0) , cte.IsLike ORDER BY cte.UpdDT ) RowNum,
						ISNULL(cte.ParentSettingRID,0) ParentSettingRID ,
						 cte.UpdBy,
						 cte.UpdDT AS UpdDT,
						 cte.IsLike
				 FROM cteResult cte 		 
	 ),cteGroupResult AS (
		 
		 SELECT cte.ParentSettingRID AS PreferenceSettingRID,             
				cte.HeaderPreferenceRID,
                cte.HeaderPreferenceCName,
                cte.ParentPreferenceName,
               STRING_AGG( cte.PreferenceName,N'、') PreferenceName,    
                cte.IsLike ,    
                cte.IsMust
		 FROM cteResult cte
		 LEFT JOIN cteResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N'
	     WHERE cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL --filter走有喜好設定的item
		 GROUP BY cte.ParentSettingRID,
		 		  cte.HeaderPreferenceRID,
                  cte.HeaderPreferenceCName,
                  cte.ParentPreferenceName,      
                  cte.IsLike,
                  cte.IsMust
),cteExistPreferenceAndNoAddParentOnScence AS(
		SELECT parent.RowID AS PreferenceSettingRID,
						cte.HeaderPreferenceRID,
						parent.SeqNo,
					   psd.PageNo,				
							cte.HeaderPreferenceCName,
							cte.ParentPreferenceName,
						   STRING_AGG( cte.PreferenceName,N'、') PreferenceName,    
							cte.IsLike ,    
							cte.IsMust,
							CASE WHEN EXISTS(SELECT 1 FROM PreferenceSceneDtl psd
												INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND  (ISNULL(@pSysPage,'')<>'')
												INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID 		
												INNER JOIN dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd
												WHERE  ((pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage)   OR (ISNULL(@pSysPage,'')='' ))
												AND 	parent.RowID=parent.RowID AND psd.RecStatus='A' AND psd.IsReadOnly='N')
																								THEN
																									'N'
																								ELSE 
																									'Y'
																								END IsReadOnly
				FROM cteResult cte
				 LEFT JOIN cteResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N'
				INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID 		
				INNER JOIN dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd
				INNER JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=ps.RowID AND psd.RecStatus='A' 
				INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND ps.RecStatus='A' AND  pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode 
				LEFT JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.ParentSettingRID		
				WHERE   ctedpsst.PreferenceSettingRID IS NULL
					AND  cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL 
				--WHERE pt.RecStatus='A' AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID
				GROUP BY parent.RowID,psd.PageNo,
							 cte.ParentSettingRID,
							 parent.SeqNo,
		 					  cte.HeaderPreferenceRID,
							  cte.HeaderPreferenceCName,
							  cte.ParentPreferenceName,      
							  cte.IsLike,
							  cte.IsMust					  
)
	SELECT cte.PreferenceSettingRID,
	       cte.HeaderPreferenceRID,		   
		   ps.SeqNo,
		   ISNULL(psd.PageNo,1) AS PageNo,
           cte.HeaderPreferenceCName,
           ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName,
           cte.PreferenceName,
           cte.IsLike,
           CASE when   
		   ISNULL(cte.IsMust,'')='' THEN 'N' ELSE  cte.IsMust END  IsMust,
		   ctelub.UpdBy,
		   ISNULL(mu.wCName,'') AS UpdByName, 
		   ctelub.UpdDT,
		   ctedpsst.IsReadOnly
	 FROM cteGroupResult cte 
	 LEFT JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=cte.PreferenceSettingRID AND psd.RecStatus='A' AND @pSysPage<>''
	 LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A'
	 INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID
	 INNER JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.PreferenceSettingRID
	 LEFT JOIN cteLastUpdatedBy ctelub ON ctelub.ParentSettingRID=cte.PreferenceSettingRID AND ctelub.IsLike = cte.IsLike AND ctelub.RowNum=1	
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy
	 	 WHERE (pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode) OR @pSysPage=''          

	
	 UNION ALL
      SELECT	 cte.PreferenceSettingRID,
				  cte.HeaderPreferenceRID,
				  cte.SeqNo,
				  cte.PageNo,
				  cte.HeaderPreferenceCName,
				  cte.ParentPreferenceName,
				  cte.PreferenceName,
				  cte.IsLike,
				  cte.IsMust,
				   ctelub.UpdBy,
				   ISNULL(mu.wCName,'') AS UpdByName, 
				   ctelub.UpdDT,
				   cte.IsReadOnly
	  FROM cteExistPreferenceAndNoAddParentOnScence cte
	  LEFT JOIN cteLastUpdatedBy ctelub ON ctelub.ParentSettingRID=cte.PreferenceSettingRID AND ctelub.IsLike = cte.IsLike AND ctelub.RowNum=1	
	  LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy
	
	-- ORDER BY ps.SeqNo asc


	 IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
		DROP TABLE #sPreferenceCombineName		

		
	 IF OBJECT_ID('tempdb..#tmpDistinctPreferenceSceneSettingTree') IS NOT NULL 
		DROP TABLE #tmpDistinctPreferenceSceneSettingTree		
    END;
GO
