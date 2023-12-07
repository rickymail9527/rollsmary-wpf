SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPreferenceProfile]
(	
		@pDeptCode  VARCHAR(20)='',
		@pSysPage VARCHAR(30)='',
		@pRefRID BIGINT='1000049437',
		@pRefTable   VARCHAR(50)   ='mAgent'
)
AS 
   BEGIN	  
		
	-----handle 關聯戶口
	SET @pRefRID =ISNULL((SELECT DISTINCT r.PreferenceRefRid FROM SUNERP.dbo.RelationDtl AS rd 
		INNER JOIN SUNERP.dbo.Relation AS r ON rd.RelationRid = r.RowID AND r.Relation = 'SELF'
		INNER JOIN SUNERP.dbo.RelationDtl AS rd2 ON rd2.RelationRid = r.RowID
		WHERE rd.RefTable like @pRefTable AND rd.RefRid = @pRefRID),@pRefRID)

		
		
		
	SET @pRefTable =ISNULL((SELECT DISTINCT r.PreferenceRefTable FROM SUNERP.dbo.RelationDtl AS rd 
		INNER JOIN SUNERP.dbo.Relation AS r ON rd.RelationRid = r.RowID AND r.Relation = 'SELF'
		INNER JOIN SUNERP.dbo.RelationDtl AS rd2 ON rd2.RelationRid = r.RowID
		WHERE rd.RefTable like @pRefTable AND rd.RefRid = @pRefRID),@pRefTable)



		CREATE TABLE #sPreferenceCombineName(
			RowID BIGINT,
			PreferenceCd VARCHAR(50),
			ParentCd VARCHAR(50),
			HeaderPreferenceRID  BIGINT,
			HeaderPreferenceCName NVARCHAR(100),
			HeaderPreferenceType VARCHAR(20),
			CName NVARCHAR(2000),
			EName VARCHAR(2000),
			CNameWithoutHeaderName   NVARCHAR(2000)
		)


		;WITH cteCombineName AS (	   
			SELECT ps.RowID ,
				   ps.PreferenceCd,
				   ps.ParentCd,
				   ps.RowID HeaderPreferenceRID,
				   ps.CName AS HeaderPreferenceCName,
				   ps.PreferenceType HeaderPreferenceType,
				   ps.EName AS EName,
				   ps.CName AS CName,
				   '' AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			WHERE ps.PreferenceLevel = 1 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID, ps.PreferenceCd,ps.ParentCd,
				   ps2.RowID HeaderPreferenceRID,
				   ps2.CName AS HeaderPreferenceCName,
				   ps2.PreferenceType HeaderPreferenceType,
				   (ps2.EName+' > '+ps.EName) AS EName,
				   (ps2.CName+' > '+ps.CName) AS CName,
				   (ps.CName) AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			WHERE ps.PreferenceLevel = 2 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID,
				   ps.PreferenceCd,
				   ps.ParentCd,
				   ps3.RowID HeaderPreferenceRID,
				   ps3.CName AS HeaderPreferenceCName,
				   ps3.PreferenceType HeaderPreferenceType,
				   (ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,
				   (ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName,
				   (ps2.CName+' > '+ps.CName) AS CNameWithoutHeaderName 
			FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd  AND ps3.RecStatus='A'
			WHERE ps.PreferenceLevel = 3 AND ps.RecStatus='A'
			UNION ALL 
			SELECT ps.RowID,
				   ps.PreferenceCd,ps.ParentCd,
				   ps4.RowID AS HeaderPreferenceRID,
				   ps4.CName AS HeaderPreferenceCName,
				   ps4.PreferenceType HeaderPreferenceType,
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
			ParentCd,
			HeaderPreferenceRID,
			HeaderPreferenceCName,
			HeaderPreferenceType,
			CName,
			EName,
			CNameWithoutHeaderName
		)
		SELECT 
		ccn.RowID,
		ccn.PreferenceCd,
		ccn.ParentCd,
		ccn.HeaderPreferenceRID,
		ccn.HeaderPreferenceCName,
		ccn.HeaderPreferenceType,
		ccn.CName,
		ccn.EName,
		ccn.CNameWithoutHeaderName
		FROM cteCombineName ccn
	



		;WITH cteIsReadOnlyList as( 
				SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsReadOnly
				FROM dbo.PreferenceScene pse
				INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
				INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
				WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
						AND  pse.RecStatus='A' AND psd.IsReadOnly='Y'
		   ),cteExistList AS (
				SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsReadOnly
				FROM dbo.PreferenceScene pse
				INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
				INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
				WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
						AND  pse.RecStatus='A' 		   
		   ),ctePageNoList as( 
					SELECT ROW_NUMBER() OVER(PARTITION BY ps2.RowID ORDER BY ps.PreferenceCd desc ) RowNum, ps2.RowID,ps2.PreferenceCd,ps2.CName,psd.PageNo
				FROM dbo.PreferenceScene pse
				INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
				INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
				INNER JOIN dbo.PreferenceSetting ps2 ON (ps2.PreferenceCd LIKE ps.PreferenceCd+'\_%' escape '\')  OR ps2.PreferenceCd= ps.PreferenceCd --ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
				WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
						AND  pse.RecStatus='A' 
		   )
		SELECT DISTINCT
		ccn.RowID AS PreferenceSettingRID,
		ccn.PreferenceCd,
		ccn.ParentCd,	
		ISNULL(cteill.IsReadOnly,'N') IsReadOnly,
		ISNULL(ctepnl.PageNo,1) PageNo
		INTO #tmpDistinctPreferenceSceneSettingTree
		FROM #sPreferenceCombineName ccn		
	    LEFT JOIN cteIsReadOnlyList cteill ON (ccn.PreferenceCd LIKE cteill.PreferenceCd+'\_%' escape '\') OR  ccn.PreferenceCd = cteill.PreferenceCd
	   	LEFT JOIN cteExistList cteel  ON (ccn.PreferenceCd LIKE cteel.PreferenceCd+'\_%' escape '\')  OR ccn.PreferenceCd= cteel.PreferenceCd
		LEFT JOIN ctePageNoList ctepnl ON ctepnl.RowID=ccn.RowID  AND ctepnl.RowNum=1
		WHERE (cteel.RowID IS NOT NULL OR ISNULL(@pSysPage,'')='')
		



		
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
		),cteResult AS(
		SELECT pt.PreferenceRID AS PreferenceSettingRID,
			   pt.RowID AS PreferenceTranRID,		
			   pt.RefTable,
               pt.RefRid,		
			   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
			   pcn2.HeaderPreferenceCName,
			   pcn2.HeaderPreferenceType,
			   CASE WHEN   pt.IsOther ='Y' THEN pcn2.CNameWithoutHeaderName else  pcn.CNameWithoutHeaderName END    AS  ParentPreferenceName,			
			   CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue ELSE CASE WHEN ps.PreferenceType ='SYSTEM' THEN   ps.CName + ' '+pt.RecValue  ELSE  ps.CName END END + CASE WHEN ISNULL(pt.Remark,'')!='' THEN ' ('+pt.Remark+')' ELSE '' END AS PreferenceName,
               ps.PreferenceType,
               CASE WHEN  ps.PreferenceType ='SYSTEM' THEN '' ELSE pt.IsLike END IsLike,		
               pt.IsOther,
               pt.Remark,
               pt.SysPage,
			   'N' IsMust,
			   ps.PreferenceCd,
			   CASE WHEN   pt.IsOther ='Y' THEN pt.PreferenceRID else   pcn.RowID  END  AS ParentSettingRID,
			   CASE WHEN   pt.IsOther ='Y' THEN ps.PreferenceCd else   ps.ParentCd  END     ParentCd,
               pt.UpdBy,
               pt.UpdDT
		FROM dbo.PreferenceTran pt
		LEFT JOIN dbo.PreferenceSetting ps ON ps.RowID=pt.PreferenceRID AND ps.RecStatus='A'
		LEFT JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=ps.ParentCd		
     	LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.RowID=pt.PreferenceRID		
		WHERE pt.RecStatus='A' --AND ps.PreferenceType='CUSTOM'
		AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID		 AND pcn2.HeaderPreferenceCName<>N'個人資料'
	 UNION ALL
        SELECT cteiml.PreferenceSettingRID,
			   0 AS PreferenceTranRID,           
			   @pRefTable AS RefTable,
			   @pRefRID AS RefRid,	
			   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
			   pcn2.HeaderPreferenceCName,
			   pcn2.HeaderPreferenceType,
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
		 LEFT JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=cteiml.PreferenceSettingRID AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID AND pt.RecStatus='A'
		 LEFT JOIN dbo.PreferenceSetting ps ON ps.RowID=cteiml.PreferenceSettingRID AND ps.RecStatus='A' 
     	 LEFT JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=ps.ParentCd		
		 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.RowID=cteiml.PreferenceSettingRID	
		 WHERE pt.RowID IS NULL
		 UNION ALL 
		 --handle System data wType是Agent		 
		 SELECT pt.PreferenceRID AS PreferenceSettingRID,
			   pt.RowID AS PreferenceTranRID,		
			   pt.RefTable,
               auth.wAgentCodeIn  AS RefRid,		
			   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
			   pcn2.HeaderPreferenceCName,
			   pcn2.HeaderPreferenceType,
			   CASE WHEN   pt.IsOther ='Y' THEN pcn2.CNameWithoutHeaderName else  pcn.CNameWithoutHeaderName END    AS  ParentPreferenceName,			
			   CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue ELSE CASE WHEN ps.PreferenceType ='SYSTEM' THEN   ps.CName + ' '+pt.RecValue  ELSE  ps.CName END END + CASE WHEN ISNULL(pt.Remark,'')!='' THEN ' ('+pt.Remark+')' ELSE '' END AS PreferenceName,
               ps.PreferenceType,
               CASE WHEN  ps.PreferenceType ='SYSTEM' THEN '' ELSE pt.IsLike END IsLike,		
               pt.IsOther,
               pt.Remark,
               pt.SysPage,
			   'N' IsMust,
			   ps.PreferenceCd,
			   CASE WHEN   pt.IsOther ='Y' THEN pt.PreferenceRID else   pcn.RowID  END  AS ParentSettingRID,
			   CASE WHEN   pt.IsOther ='Y' THEN ps.PreferenceCd else   ps.ParentCd  END     ParentCd,
               pt.UpdBy,
               pt.UpdDT
		FROM 	RollsMary.dbo.mAgent auth 			
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=auth.wUpLvlAgentCodeIn		
		INNER JOIN dbo.PreferenceTran pt ON ma.wAgentCodeIn=pt.RefRid AND pt.RefTable='mAgent'  AND pt.PreferenceType='SYSTEM'
		LEFT JOIN dbo.PreferenceSetting ps ON ps.RowID=pt.PreferenceRID AND ps.RecStatus='A'
		LEFT JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=ps.ParentCd		
     	LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.RowID=pt.PreferenceRID		
		WHERE pt.RecStatus='A' and auth.wAgentCodeIn=@pRefRID AND pcn2.HeaderPreferenceCName<>N'個人資料' AND  auth.wType='Auth'	


	) 
	SELECT cteResult.PreferenceSettingRID,
           cteResult.PreferenceTranRID,
           cteResult.RefTable,
           cteResult.RefRid,
           cteResult.HeaderPreferenceRID,
           cteResult.HeaderPreferenceCName,
           cteResult.ParentPreferenceName,
		   cteResult.HeaderPreferenceType,
           cteResult.PreferenceName,
           cteResult.PreferenceType,
           cteResult.IsLike,
           cteResult.IsOther,
           cteResult.Remark,
           cteResult.SysPage,
           cteResult.IsMust,
           cteResult.PreferenceCd,
           cteResult.ParentSettingRID,
           cteResult.ParentCd,
           cteResult.UpdBy,
           cteResult.UpdDT
	INTO #tmpResult	
	FROM cteResult

			

	    ;WITH cteAgentInfoResult AS (
			SELECT pt.PreferenceRID AS PreferenceSettingRID,
					   pt.RowID AS PreferenceTranRID,		
					   pt.RefTable,
					   pt.RefRid,		
					   pcn2.HeaderPreferenceRID AS HeaderPreferenceRID,
					   pcn2.HeaderPreferenceCName,
					   pcn2.HeaderPreferenceType,
					   pcn2.CNameWithoutHeaderName   AS  ParentPreferenceName,			
					   pt.RecValue PreferenceName,
					   ps.PreferenceType,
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
				WHERE pt.RecStatus='A' --AND ps.PreferenceType='CUSTOM'
				AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID		 AND pcn2.HeaderPreferenceCName=N'個人資料'
			),cteGrpAgentInfoResult AS (
			 SELECT    cte.PreferenceSettingRID AS PreferenceSettingRID,             
						cte.HeaderPreferenceRID,
						cte.HeaderPreferenceCName,
						cte.ParentPreferenceName,
						cte.HeaderPreferenceType,
						cte.PreferenceName PreferenceName,    
						'' IsLike ,    
						cte.IsMust
				 FROM cteAgentInfoResult cte
				 LEFT JOIN cteAgentInfoResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N'--  AND cte2.PreferenceType='SYSTEM'		
				 WHERE cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL --filter走有喜好設定的item
				 AND cte.PreferenceType='SYSTEM' AND cte.HeaderPreferenceCName=N'個人資料'
			 ),cteAgentInfoLastUpdatedBy as(
		 			 SELECT ROW_NUMBER() OVER( PARTITION BY ISNULL(cte.PreferenceSettingRID,0)  ORDER BY cte.UpdDT ) RowNum,
							ISNULL(cte.PreferenceSettingRID,0) PreferenceSettingRID ,
							 cte.UpdBy,
							 cte.UpdDT AS UpdDT
					 FROM cteAgentInfoResult cte 		 
		  ),cteSystemResultWithOutAgentInfo AS (		 
			 SELECT cte.ParentSettingRID AS PreferenceSettingRID,             
					cte.HeaderPreferenceRID,
					cte.HeaderPreferenceCName,
					cte.ParentPreferenceName,
					cte.HeaderPreferenceType,
				   STRING_AGG( cte.PreferenceName,N'、') PreferenceName,    
					cte.IsLike ,    
					cte.IsMust
			 FROM #tmpResult cte
			 LEFT JOIN #tmpResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N'--  AND cte2.PreferenceType='SYSTEM'
			 WHERE cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL --filter走有喜好設定的item
			 AND cte.PreferenceType='SYSTEM' AND cte.HeaderPreferenceCName<>N'個人資料'
			 GROUP BY cte.ParentSettingRID,
		 			  cte.HeaderPreferenceRID,
					  cte.HeaderPreferenceCName,
					  cte.HeaderPreferenceType,
					  cte.ParentPreferenceName,      
					  cte.IsLike,
					  cte.IsMust
			),cteSystemLastUpdatedBy as(
		 			 SELECT ROW_NUMBER() OVER( PARTITION BY ISNULL(cte.ParentSettingRID,0)  ORDER BY cte.UpdDT ) RowNum,
							ISNULL(cte.ParentSettingRID,0) ParentSettingRID ,
							 cte.UpdBy,
							 cte.UpdDT AS UpdDT						
					 FROM #tmpResult cte 		 
			 ), cteGroupNotReadOnlyPrferenceList AS (
					SELECT DISTINCT parent.RowID AS PreferenceSettingRID,PSD.IsReadOnly
					FROM #tmpResult cte
					LEFT JOIN #tmpResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N' AND cte2.PreferenceType='CUSTOM'
					INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID 	 AND ps.RecStatus='A'	
					INNER JOIN dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd-- AND parent.PreferenceType='CUSTOM'
					INNER JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=ps.RowID AND psd.RecStatus='A' 
					INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND  pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode 		 	
					LEFT JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.ParentSettingRID		
					WHERE   ctedpsst.PreferenceSettingRID IS NULL
					AND  cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL  AND   psd.IsReadOnly='N' AND cte.PreferenceType='CUSTOM'
		   )	,cteLastUpdatedBy as(
		 			 SELECT ROW_NUMBER() OVER( PARTITION BY ISNULL(cte.ParentSettingRID,0) , cte.IsLike ORDER BY cte.UpdDT ) RowNum,
							ISNULL(cte.ParentSettingRID,0) ParentSettingRID ,
							 cte.UpdBy,
							 cte.UpdDT AS UpdDT,
							 cte.IsLike
					 FROM #tmpResult cte 		 
		 ),cteGroupResult AS (		 
			 SELECT cte.ParentSettingRID AS PreferenceSettingRID,             
					cte.HeaderPreferenceRID,
					cte.HeaderPreferenceCName,
					cte.ParentPreferenceName,
					cte.HeaderPreferenceType,
				   STRING_AGG( cte.PreferenceName,N'、') PreferenceName,    
					cte.IsLike ,    
					cte.IsMust
			 FROM #tmpResult cte
			 LEFT JOIN #tmpResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N' AND cte2.PreferenceType='CUSTOM'
			 WHERE cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL and --filter走有喜好設定的item
			 cte.PreferenceType='CUSTOM'
			 GROUP BY cte.ParentSettingRID,
		 			  cte.HeaderPreferenceRID,
					  cte.HeaderPreferenceCName,
					  cte.HeaderPreferenceType,
					  cte.ParentPreferenceName,      
					  cte.IsLike,
					  cte.IsMust
	),cteExistPreferenceAndNoAddParentOnScence AS(
			SELECT CASE WHEN cte.IsOther='Y' THEN cte.PreferenceSettingRID else parent.RowID  END AS PreferenceSettingRID,
							cte.HeaderPreferenceRID,
							parent.SeqNo,
						   psd.PageNo,				
								cte.HeaderPreferenceCName,
								cte.ParentPreferenceName,
								cte.HeaderPreferenceType,
							   STRING_AGG( cte.PreferenceName,N'、') PreferenceName,    
								cte.IsLike ,    
								cte.IsMust,
								parent.PreferenceType,
								ISNULL(ctegnrpl.IsReadOnly,'Y') IsReadOnly
					FROM #tmpResult cte
					LEFT JOIN #tmpResult cte2 ON cte.PreferenceSettingRID=cte2.ParentSettingRID AND cte.IsOther='N'  AND cte2.PreferenceType='CUSTOM'
					INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID --AND ps.IsOption='Y'	
					INNER JOIN dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd --AND parent.PreferenceType='CUSTOM'
					INNER JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=ps.RowID AND psd.RecStatus='A' 
					INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND  pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode 
					LEFT JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.ParentSettingRID
					LEFT JOIN cteGroupNotReadOnlyPrferenceList ctegnrpl ON ctegnrpl.PreferenceSettingRID= parent.RowID
					WHERE   ctedpsst.PreferenceSettingRID IS NULL
							AND  cte.ParentSettingRID IS NOT NULL AND cte2.PreferenceSettingRID IS NULL 
							AND cte.PreferenceType='CUSTOM'
					--WHERE pt.RecStatus='A' AND pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID
					GROUP BY CASE WHEN cte.IsOther='Y' THEN cte.PreferenceSettingRID else parent.RowID  END,psd.PageNo,
								 cte.ParentSettingRID,
								 parent.SeqNo,
		 						  cte.HeaderPreferenceRID,
								  cte.HeaderPreferenceCName,
								  cte.HeaderPreferenceType,
								  cte.ParentPreferenceName,      
								  cte.IsLike,
								  cte.IsMust,
								  parent.PreferenceType,
								  ctegnrpl.IsReadOnly
	),cteResult AS(
		SELECT cte.PreferenceSettingRID,
			   cte.HeaderPreferenceRID,		   
			   ps.SeqNo,
			   ISNULL(ctedpsst.PageNo,1) AS PageNo,
			   cte.HeaderPreferenceCName,
			   cte.HeaderPreferenceType,
			   ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName,
			   cte.PreferenceName,
			   cte.IsLike,
			   CASE when   
			   ISNULL(cte.IsMust,'')='' THEN 'N' ELSE  cte.IsMust END  IsMust,
			   ctelub.UpdBy,
			   ISNULL(mu.wCName,'') AS UpdByName, 
			   ctelub.UpdDT,
			   ctedpsst.IsReadOnly,
			   ps.PreferenceType
		 FROM cteGroupResult cte 
		 INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID-- AND ps.PreferenceType='CUSTOM'
		 INNER JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.PreferenceSettingRID
		 LEFT JOIN cteLastUpdatedBy ctelub ON ctelub.ParentSettingRID=cte.PreferenceSettingRID AND ctelub.IsLike = cte.IsLike AND ctelub.RowNum=1	
		 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy
		 UNION ALL
		 --Handle 推上一層
		 SELECT	 cte.PreferenceSettingRID,
					  cte.HeaderPreferenceRID,
					  cte.SeqNo,
					  cte.PageNo,
					  cte.HeaderPreferenceCName,
					  cte.HeaderPreferenceType,
					  cte.ParentPreferenceName,
					  cte.PreferenceName,
					  cte.IsLike,
					  cte.IsMust,
					  ctelub.UpdBy,
					  ISNULL(mu.wCName,'') AS UpdByName, 
					   ctelub.UpdDT,
					   cte.IsReadOnly,
					   cte.PreferenceType
		  FROM cteExistPreferenceAndNoAddParentOnScence cte
		  LEFT JOIN cteLastUpdatedBy ctelub ON ctelub.ParentSettingRID=cte.PreferenceSettingRID AND ctelub.IsLike = cte.IsLike AND ctelub.RowNum=1	
		  LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy	  
		  UNION ALL
		  --系統計算
			 SELECT cte.PreferenceSettingRID,
				   cte.HeaderPreferenceRID,		   
				   ps.SeqNo,
				   ISNULL(ctedpsst.PageNo,1) AS PageNo,
				   cte.HeaderPreferenceCName,
				   cte.HeaderPreferenceType,
				   ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName,
				   cte.PreferenceName,
				   cte.IsLike,
				   CASE when   
				   ISNULL(cte.IsMust,'')='' THEN 'N' ELSE  cte.IsMust END  IsMust,
				   ctelub.UpdBy,
				   ISNULL(mu.wCName,'') AS UpdByName, 
				   ctelub.UpdDT,
				   ctedpsst.IsReadOnly,
				   ps.PreferenceType
			 FROM cteSystemResultWithOutAgentInfo cte 
			 INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID-- AND ps.PreferenceType='CUSTOM'
			 INNER JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.PreferenceSettingRID
			 LEFT JOIN cteSystemLastUpdatedBy ctelub ON ctelub.ParentSettingRID=cte.PreferenceSettingRID AND ctelub.RowNum=1	
			 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy
	 		 UNION ALL
			 --個人資料
				 SELECT cte.PreferenceSettingRID,
				   cte.HeaderPreferenceRID,		   
				   ps.SeqNo,
				   ISNULL(psd.PageNo,1) AS PageNo,
				   cte.HeaderPreferenceCName,
				   cte.HeaderPreferenceType,
				   ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName,
				   cte.PreferenceName,
				   cte.IsLike,
				   CASE when   
				   ISNULL(cte.IsMust,'')='' THEN 'N' ELSE  cte.IsMust END  IsMust,
				   ISNULL(ctelub.UpdBy,0) UpdBy,
				   ISNULL(mu.wCName,'') AS UpdByName, 
				    ISNULL(ctelub.UpdDT,'') AS UpdDT,
				   ctedpsst.IsReadOnly,
				   ps.PreferenceType
			 FROM cteGrpAgentInfoResult cte 
			 LEFT JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=cte.PreferenceSettingRID AND psd.RecStatus='A' AND @pSysPage<>''
			 LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND ( (pse.SysPage=@pSysPage AND pse.DeptCode=@pDeptCode)OR @pSysPage='')
			 INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=cte.PreferenceSettingRID-- AND ps.PreferenceType='CUSTOM'
 			 INNER JOIN #tmpDistinctPreferenceSceneSettingTree ctedpsst ON ctedpsst.PreferenceSettingRID = cte.PreferenceSettingRID
			 LEFT JOIN cteAgentInfoLastUpdatedBy ctelub ON ctelub.PreferenceSettingRID=cte.PreferenceSettingRID  AND ctelub.RowNum=1	
			 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy	 
			 )
			 SELECT cteResult.PreferenceSettingRID,
					cteResult.HeaderPreferenceRID,
					cteResult.SeqNo,
					cteResult.PageNo,
					cteResult.HeaderPreferenceCName,
					cteResult.HeaderPreferenceType,
					cteResult.ParentPreferenceName,
					cteResult.PreferenceName,
					cteResult.IsLike,
					cteResult.IsMust,
					ISNULL(cteResult.UpdBy,0) UpdBy,
					cteResult.UpdByName,
					ISNULL(cteResult.UpdDT,'') UpdDT,
					cteResult.IsReadOnly,
					cteResult.PreferenceType FROM cteResult
					ORDER BY cteResult.HeaderPreferenceRID




	 IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
		DROP TABLE #sPreferenceCombineName				

	 IF OBJECT_ID('tempdb..#tmpDistinctPreferenceSceneSettingTree') IS NOT NULL 
		DROP TABLE #tmpDistinctPreferenceSceneSettingTree		
		
	 IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL 
		DROP TABLE #tmpResult	
		
    END;
GO
