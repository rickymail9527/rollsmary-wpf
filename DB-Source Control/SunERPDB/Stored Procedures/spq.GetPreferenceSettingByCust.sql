SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingByCust]
(
   @pPrefereneceSettingRID BIGINT=0,
	@pSysPage VARCHAR(30)='PitPad_CheckOut',
	@pDeptCode  VARCHAR(20)='FRONT',
--	@pSysPage VARCHAR(30)='',
--	@pDeptCode  VARCHAR(20)='',
	@pRefRID BIGINT='1000044076',
	@pRefTable   VARCHAR(50)='mAgent'   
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


					
			;WITH cteExistList AS (
					SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsReadOnly
					FROM dbo.PreferenceSetting ps 
					left JOIN dbo.PreferenceSceneDtl psd ON ps.RowID=psd.PreferenceSettingRID AND psd.RecStatus='A'
					left JOIN dbo.PreferenceScene pse  ON  pse.RowID=psd.PreferenceSceneRID  AND pse.RecStatus='A'
					WHERE ( (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) OR ISNULL(@pSysPage,'')='') AND  ps.RecStatus='A'
						--	AND  pse.RecStatus='A' 		   
			   )
			SELECT DISTINCT
			ccn.RowID AS PreferenceSettingRID,
			ccn.PreferenceCd,
			ccn.ParentCd	
			INTO #tmpPreferenceSceneSettingList
			FROM #sPreferenceCombineName ccn		
	   		left JOIN cteExistList cteel  ON ((ccn.PreferenceCd LIKE cteel.PreferenceCd+'\_%' escape '\')  OR ccn.PreferenceCd= cteel.PreferenceCd )
			WHERE cteel.RowID IS NOT NULL OR (ISNULL(@pSysPage,'')='' AND ISNULL(@pPrefereneceSettingRID,0)=0)





			  ;WITH cteIsReadOnlyList as( 
						SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsReadOnly
						FROM dbo.PreferenceScene pse
						INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
						INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
						WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
								AND  pse.RecStatus='A' AND psd.IsReadOnly='Y'
				   ),cteExistList AS (
						SELECT  pssl.PreferenceSettingRID,
								pssl.PreferenceCd,
								pssl.ParentCd	
						FROM #tmpPreferenceSceneSettingList pssl
						WHERE  pssl.PreferenceSettingRID=@pPrefereneceSettingRID OR ISNULL(@pPrefereneceSettingRID,0)=0
				   ),cteIsOptionList AS(
					   SELECT  DISTINCT ps.RowID,ps.PreferenceCd,ps.IsOption
							FROM dbo.PreferenceSetting ps
							WHERE  	  ps.RecStatus='A' AND ps.IsOption='Y'		   
				   ),cteIsMustList AS(
			   			SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsMust
						FROM dbo.PreferenceScene pse
						INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
						INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
						WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
								AND  pse.RecStatus='A' AND psd.IsMust='Y'			   
				   ),cteIsShow AS(
			   			SELECT DISTINCT ps.RowID,ps.PreferenceCd,psd.IsShow
						FROM dbo.PreferenceScene pse
						INNER JOIN dbo.PreferenceSceneDtl psd ON pse.RowID=psd.PreferenceSceneRID AND psd.RecStatus='A'
						INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=psd.PreferenceSettingRID AND ps.RecStatus='A'
						WHERE  (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
								AND  pse.RecStatus='A' AND psd.IsShow='Y'
				   ) ,cteSubPreference AS (

				     
					  SELECT ps2.RowID FROM dbo.PreferenceSetting ps
					  INNER JOIN dbo.PreferenceSetting ps2 ON ps2.PreferenceCd LIKE ps.PreferenceCd+'\_%' escape '\'    OR ps.PreferenceCd= ps2.PreferenceCd
					  INNER JOIN #tmpPreferenceSceneSettingList tmppssl ON tmppssl.PreferenceSettingRID=ps2.RowID
					  WHERE ps.RowID=@pPrefereneceSettingRID
					  				   
				   ),cteExistPreferenceAndNoAddParentOnScence AS (
				   SELECT pcn.RowID AS PreferenceSettingRID,
						   pcn.PreferenceCd,
						   pcn.ParentCd,
						   pcn.HeaderPreferenceRID,
						   pcn.HeaderPreferenceCName,
						   pcn.HeaderPreferenceType,
						   pcn.CName,
						   pcn.EName,
						   pcn.CNameWithoutHeaderName	FROM #sPreferenceCombineName  pcn
					left JOIN cteExistList cteel ON cteel.PreferenceSettingRID=pcn.HeaderPreferenceRID				
					INNER  JOIN cteSubPreference ctesp ON ctesp.RowID=pcn.RowID
					where cteel.PreferenceSettingRID IS NULL
					/*					
					SELECT pcn.RowID AS PreferenceSettingRID,
						   pcn.PreferenceCd,
						   pcn.ParentCd,
						   pcn.HeaderPreferenceRID,
						   pcn.HeaderPreferenceCName,
						   pcn.HeaderPreferenceType,
						   pcn.CName,
						   pcn.EName,
						   pcn.CNameWithoutHeaderName	FROM #sPreferenceCombineName  pcn
					left JOIN cteExistList cteel ON cteel.PreferenceSettingRID=pcn.HeaderPreferenceRID
					LEFT JOIN cteIsMustList cteiml ON cteiml.RowID=pcn.RowID 
					WHERE pcn.HeaderPreferenceRID =@pPrefereneceSettingRID
					AND cteiml.RowID IS NOT NULL
					AND cteel.PreferenceSettingRID IS NULL*/
					),cteDistinctPreferenceSceneSettingResult AS (
			
					SELECT DISTINCT
							ccn.RowID AS PreferenceSettingRID,
							ccn.PreferenceCd,
							ccn.ParentCd,		
							ISNULL(cteill.IsReadOnly,'N') IsReadOnly,
							ISNULL(cteiol.IsOption,'N') IsOption,
							ISNULL(cteiml.IsMust,'N') IsMust,
							ISNULL(cteis.IsShow,'Y') IsShow			
					FROM #sPreferenceCombineName ccn	
					left JOIN cteExistList cteel  ON ((ccn.PreferenceCd LIKE cteel.PreferenceCd+'\_%' escape '\')  OR ccn.PreferenceCd= cteel.PreferenceCd) 
					LEFT JOIN cteIsReadOnlyList cteill ON (ccn.PreferenceCd LIKE cteill.PreferenceCd+'\_%' escape '\') OR  ccn.PreferenceCd = cteill.PreferenceCd
					LEFT JOIN cteIsOptionList cteiol ON (ccn.PreferenceCd LIKE cteiol.PreferenceCd+'\_%' escape '\') OR ccn.PreferenceCd = cteiol.PreferenceCd
					LEFT JOIN cteIsMustList cteiml ON  ccn.PreferenceCd LIKE cteiml.PreferenceCd+'\_%' escape '\' OR ccn.PreferenceCd = cteiml.PreferenceCd  
					LEFT JOIN cteIsShow cteis ON  ccn.PreferenceCd = cteis.PreferenceCd
					WHERE cteel.PreferenceSettingRID IS NOT NULL OR (ISNULL(@pSysPage,'')='' AND ISNULL(@pPrefereneceSettingRID,0)=0)
					UNION ALL
					SELECT 	 DISTINCT
							ccn.RowID AS PreferenceSettingRID,
							ccn.PreferenceCd,
							ccn.ParentCd,		
							ISNULL(cteill.IsReadOnly,'N') IsReadOnly,
							ISNULL(cteiol.IsOption,'N') IsOption,
							ISNULL(cteiml.IsMust,'N') IsMust,
							ISNULL(cteis.IsShow,'Y') IsShow		
					FROM #sPreferenceCombineName ccn	
					left JOIN cteExistPreferenceAndNoAddParentOnScence cteepanapos  ON ((ccn.PreferenceCd LIKE cteepanapos.PreferenceCd+'\_%' escape '\') )   OR  ccn.PreferenceCd = cteepanapos.PreferenceCd 
					left JOIN cteExistList cteel  ON ((ccn.PreferenceCd LIKE cteel.PreferenceCd+'\_%' escape '\')  OR ccn.PreferenceCd= cteel.PreferenceCd) 				
					LEFT JOIN cteIsReadOnlyList cteill ON (ccn.PreferenceCd LIKE cteill.PreferenceCd+'\_%' escape '\') OR  ccn.PreferenceCd = cteill.PreferenceCd
					LEFT JOIN cteIsOptionList cteiol ON (ccn.PreferenceCd LIKE cteiol.PreferenceCd+'\_%' escape '\') OR ccn.PreferenceCd = cteiol.PreferenceCd
					LEFT JOIN cteIsMustList cteiml ON  ccn.PreferenceCd LIKE cteiml.PreferenceCd+'\_%' escape '\' OR ccn.PreferenceCd = cteiml.PreferenceCd  
					LEFT JOIN cteIsShow cteis ON  ccn.PreferenceCd = cteis.PreferenceCd
					WHERE cteepanapos.PreferenceSettingRID IS NOT NULL AND cteel.PreferenceSettingRID IS NULL--OR (ISNULL(@pSysPage,'')='' AND ISNULL(@pPrefereneceSettingRID,0)=0)
					)
				SELECT  cte.PreferenceSettingRID,
					   cte.PreferenceCd,
					   cte.ParentCd,
					   cte.IsReadOnly,
					   cte.IsOption,
					   cte.IsMust,
					   cte.IsShow
				INTO #tmpDistinctPreferenceSceneSettingTree
				FROM cteDistinctPreferenceSceneSettingResult cte


			 IF @pPrefereneceSettingRID!=0 OR @pSysPage<>'' BEGIN
				 
					;WITH cteResult AS (
					SELECT  cte.PreferenceSettingRID AS PreferenceSettingRID,			
							ISNULL(pt.RowID ,0) AS PreferenceTranRID,
							pcn.HeaderPreferenceCName,		 			
							CASE WHEN   pt.IsOther ='Y' THEN pcn.CName else   ISNULL(pcn2.CName,'') END   AS  ParentPreferenceName ,  
							CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue else  ps.CName END   PreferenceName,    
							CASE WHEN   pt.IsOther ='Y' THEN 0 else ps.SeqNo END SeqNo ,
							CASE WHEN   pt.IsOther ='Y' THEN   ps.PreferenceLevel+1 else  ps.PreferenceLevel  END  AS PreferenceLevel,
							pt.IsLike AS IsLike,
							pt.IsOther IsOther,	
							ISNULL(cte.IsShow,'Y') AS IsShow,
							ISNULL(cte.IsReadOnly,'N') AS IsReadOnly,
							ISNULL(pt.Remark,'') Remark,			
							PS.PreferenceCd,
							CASE WHEN   pt.IsOther ='Y' THEN  pt.PreferenceRID else   ISNULL(pcn2.RowID,0)  END  AS ParentSettingRID,
							CASE WHEN   pt.IsOther ='Y' THEN  ps.PreferenceCd else   ps.ParentCd  END  AS ParentCd,  
							CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  cte.IsOption     END IsOption,
							cte.IsMust,
							ps.PreferenceType
					 FROM #tmpDistinctPreferenceSceneSettingTree 	cte
					 left JOIN dbo.PreferenceSetting PS ON cte.PreferenceSettingRID=ps.RowID AND PS.RecStatus='A' 
					 left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=cte.PreferenceCd	
					 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd		
					 left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=ps.RowID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable -- AND (@pPrefereneceSettingRID!=0 OR pt.IsOther='N')		   
					WHERE (ps.RowID !=@pPrefereneceSettingRID OR pt.IsOther ='Y')
					UNION ALL	
					SELECT cte.PreferenceSettingRID AS PreferenceSettingRID,
						ISNULL(pt.RowID ,0) AS PreferenceTranRID,
						pcn.HeaderPreferenceCName,
						pcn2.CName AS ParentPreferenceName,
						ps.CName AS PreferenceName,
						CASE WHEN   pt.IsOther ='Y' THEN 0 ELSE ps.SeqNo END SeqNo,
						 ps.PreferenceLevel ,
						pt.IsLike AS IsLike,
						pt.IsOther IsOther,	
						ISNULL(cte.IsShow,'Y') AS IsShow,
						ISNULL(cte.IsReadOnly,'N') AS IsReadOnly,
						ISNULL(pt.Remark,'') Remark,			
						PS.PreferenceCd,
						CASE WHEN   pt.IsOther ='Y' THEN  pt.PreferenceRID else   ISNULL(pcn2.RowID,0)  END  AS ParentSettingRID,
						CASE WHEN   pt.IsOther ='Y' THEN  ps.PreferenceCd else   ps.ParentCd  END  AS ParentCd,  
						CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  cte.IsOption   END IsOption,				
						cte.IsMust,
						ps.PreferenceType
					FROM #tmpDistinctPreferenceSceneSettingTree cte
					left JOIN dbo.PreferenceSetting PS ON cte.PreferenceSettingRID=ps.RowID  AND PS.RecStatus='A'
					left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=cte.PreferenceCd		
					LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd	
					left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=cte.PreferenceSettingRID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable AND pt.IsOther='N'	
					LEFT JOIN dbo.PreferenceSetting Ps2 ON cte.PreferenceCd=ps2.ParentCd
					WHERE   ps2.RowID IS NULL AND 
							cte.PreferenceSettingRID=@pPrefereneceSettingRID  AND 
							pcn2.RowID IS NOT NULL 
			),cteGroupByIsMust AS(	
				SELECT cte.ParentSettingRID, cte.IsMust
				FROM cteResult cte
				GROUP BY cte.ParentSettingRID, cte.IsMust
				HAVING cte.IsMust='Y'
			)	
			SELECT cte.PreferenceSettingRID,
				   cte.PreferenceTranRID,
				   cte.HeaderPreferenceCName,
				   ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName, 
				   cte.PreferenceName,
				   cte.SeqNo,
				   cte.PreferenceLevel,
				   ISNULL(CAST(cte.IsLike AS  varchar(1)),'') IsLike,
				   ISNULL(CAST(cte.IsOther AS  varchar(1)),'') IsOther,  
				   cte.IsShow,
				   cte.IsReadOnly,
				   cte.Remark,
				   cte.PreferenceCd,
				   cte.ParentSettingRID,
				   cte.ParentCd,
				   cte.IsOption,		
				   ISNULL(ctegbim.IsMust,cte.IsMust)   IsMust
				 --  cte.PreferenceType
				   FROM cteResult cte				
				   LEFT JOIN cteGroupByIsMust ctegbim ON cte.ParentSettingRID=ctegbim.ParentSettingRID
				   WHERE CTE.PreferenceType='CUSTOM'  AND  cte.PreferenceLevel>1
				   ORDER BY ISNULL(ctegbim.IsMust,'N') DESC, cte.PreferenceLevel ,cte.PreferenceSettingRID ASC	 
		END
		
		
		 IF @pPrefereneceSettingRID=0 AND @pSysPage='' BEGIN
				

			;WITH cteResult AS (
			SELECT tpssl.PreferenceSettingRID AS PreferenceSettingRID,			
					ISNULL(pt.RowID ,0) AS PreferenceTranRID,
					pcn.HeaderPreferenceCName,		 			
				    ISNULL(pcn2.CName,'')    AS  ParentPreferenceName ,  
					ps.CName    PreferenceName,    
					ps.SeqNo  SeqNo ,
					ps.PreferenceLevel    AS PreferenceLevel,
					ISNULL(CAST(pt.IsLike AS  VARCHAR(1)),'') AS IsLike,
					ISNULL(CAST(pt.IsOther AS  VARCHAR(1)),'') AS  IsOther,	
					ISNULL(tpssl.IsShow,'Y') AS IsShow,
					ISNULL(tpssl.IsReadOnly,'N') AS IsReadOnly,
					ISNULL(pt.Remark,'') Remark,			
					PS.PreferenceCd,
				    ISNULL(pcn2.RowID,0)    AS ParentSettingRID,
					ps.ParentCd    AS ParentCd,  
					--ctepit.IsOption,
					tpssl.IsOption IsOption,
					tpssl.IsMust
			 FROM #tmpDistinctPreferenceSceneSettingTree tpssl
			 INNER JOIN dbo.PreferenceSetting ps ON tpssl.PreferenceSettingRID=ps.RowID AND ps.PreferenceType='CUSTOM' AND PS.RecStatus='A'
			 left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=tpssl.PreferenceCd	
			 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd		
		     LEFT JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=ps.RowID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable  AND  pt.IsOther='N'
			-- ORDER BY ISNULL(tpssl.IsMust,'N') DESC,CASE WHEN   pt.IsOther ='Y' THEN   ps.PreferenceLevel+1 else  ps.PreferenceLevel  END, tpssl.PreferenceSettingRID ASC
			UNION ALL
		 	SELECT tpssl.PreferenceSettingRID AS PreferenceSettingRID,			
					ISNULL(pt.RowID ,0) AS PreferenceTranRID,
					pcn.HeaderPreferenceCName,		 			
					 pcn.CName    AS  ParentPreferenceName ,  
					pt.RecValue    PreferenceName,    
					 0  SeqNo ,
					   ps.PreferenceLevel+1   AS PreferenceLevel,
					ISNULL(CAST(pt.IsLike AS  VARCHAR(1)),'') AS IsLike,
					ISNULL(CAST(pt.IsOther AS  VARCHAR(1)),'') AS  IsOther,	
					ISNULL(tpssl.IsShow,'Y') AS IsShow,
					ISNULL(tpssl.IsReadOnly,'N') AS IsReadOnly,
					ISNULL(pt.Remark,'') Remark,			
					PS.PreferenceCd,
					  pt.PreferenceRID   AS ParentSettingRID,
					  ps.PreferenceCd   AS ParentCd,  
					--ctepit.IsOption,
					tpssl.IsOption IsOption,
					tpssl.IsMust
			 FROM #tmpDistinctPreferenceSceneSettingTree tpssl
			 INNER JOIN dbo.PreferenceSetting ps ON tpssl.PreferenceSettingRID=ps.RowID AND ps.PreferenceType='CUSTOM' AND PS.RecStatus='A'
			 left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=tpssl.PreferenceCd	
			 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd		
			 left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=ps.RowID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable   --AND  pt.IsOther='N'
			 WHERE   pt.IsOther='Y'
	--	ORDER BY ISNULL(tpssl.IsMust,'N') DESC,CASE WHEN   pt.IsOther ='Y' THEN   ps.PreferenceLevel+1 else  ps.PreferenceLevel  END, tpssl.PreferenceSettingRID ASC
	)

	SELECT cte.PreferenceSettingRID,
           cte.PreferenceTranRID,
           cte.HeaderPreferenceCName,
           cte.ParentPreferenceName,
           cte.PreferenceName,
           cte.SeqNo,
           cte.PreferenceLevel,
           cte.IsLike,
           cte.IsOther,
           cte.IsShow,
           cte.IsReadOnly,
           cte.Remark,
           cte.PreferenceCd,
           cte.ParentSettingRID,
           cte.ParentCd,
           cte.IsOption,
           cte.IsMust FROM cteResult cte
		    ORDER BY ISNULL(cte.IsMust,'N') DESC, cte.PreferenceLevel ,cte.PreferenceSettingRID ASC

		--	 AND (pcn2.RowID IS NOT NULL OR ps.PreferenceLevel=1)
		  -- AND  (cte.ParentIsOption='Y' OR (cte.ParentIsOption IS NOT NULL OR @pPrefereneceSettingRID=0) )
	--		 AND( pse.RowID IS NOT NULL OR (ISNULL(@pSysPage,'')=''))

			  /*
			 ;WITH ctPreferenceSettingTree AS
			(
						SELECT 1 AS level, ps.RowID AS PreferenceSettingRID,ps.PreferenceCd,ps.ParentCd,ps.IsOption  FROM dbo.PreferenceSetting ps 
						WHERE  ( ps.RowID=@pPrefereneceSettingRID OR ISNULL(@pPrefereneceSettingRID,0)=0 )
						UNION ALL 
						SELECT s.level+1,a.RowID AS PreferenceSettingRID,a.PreferenceCd,a.ParentCd,a.IsOption AS IsOption
						FROM PreferenceSetting a
						INNER JOIN ctPreferenceSettingTree s ON a.ParentCd = s.PreferenceCd 
			),ctePreferenceSceneSettingList AS(
				SELECT DISTINCT cte.PreferenceSettingRID AS PreferenceSettingRID, 
								cte.PreferenceCd,
								cte.ParentCd,
								cte.IsOption, 
								ps.IsOption AS ParentIsOption
				 FROM  ctPreferenceSettingTree 	cte
				 left JOIN dbo.PreferenceSceneDtl psd ON cte.PreferenceSettingRID=psd.PreferenceSettingRID  AND psd.RecStatus='A' 	
				 LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A'		
				 LEFT JOIN dbo.PreferenceSetting ps ON ps.PreferenceCd=cte.ParentCd
				  WHERE (pse.DeptCode=@pDeptCode AND pse.SysPage=@pSysPage) 
				  OR (ISNULL(@pSysPage,'')='' )
			),ctenPreferenceIsOptioTree AS
			(
						SELECT 1 AS level, ps.RowID AS PreferenceSettingRID,ps.PreferenceCd,ps.ParentCd,ps.IsOption  FROM dbo.PreferenceSetting ps 	
						WHERE ps.PreferenceLevel=1
						UNION ALL 
						SELECT s.level+1,a.RowID AS PreferenceSettingRID,a.PreferenceCd,a.ParentCd,CASE WHEN s.IsOption='Y' THEN S.IsOption ELSE a.IsOption END AS IsOption
						FROM PreferenceSetting a
						INNER JOIN ctenPreferenceIsOptioTree s ON a.ParentCd = s.PreferenceCd 
			),cteResult AS (SELECT  cte.PreferenceSettingRID AS PreferenceSettingRID,			
					ISNULL(pt.RowID ,0) AS PreferenceTranRID,
					pcn.HeaderPreferenceCName,		 			
					CASE WHEN   pt.IsOther ='Y' THEN pcn.CName else   ISNULL(pcn2.CName,'') END   AS  ParentPreferenceName ,  
					CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue else  ps.CName END   PreferenceName,    
					  CASE WHEN   pt.IsOther ='Y' THEN 0 else ps.SeqNo END SeqNo ,
					CASE WHEN   pt.IsOther ='Y' THEN   ps.PreferenceLevel+1 else  ps.PreferenceLevel  END  AS PreferenceLevel,
					pt.IsLike AS IsLike,
					pt.IsOther IsOther,	
					ISNULL(psd.IsShow,'Y') AS IsShow,
					ISNULL(psd.IsReadOnly,'N') AS IsReadOnly,
					ISNULL(pt.Remark,'') Remark,			
					PS.PreferenceCd,
					CASE WHEN   pt.IsOther ='Y' THEN  pt.PreferenceRID else   ISNULL(pcn2.RowID,0)  END  AS ParentSettingRID,
					CASE WHEN   pt.IsOther ='Y' THEN  ps.PreferenceCd else   ps.ParentCd  END  AS ParentCd,  
				--ctepit.IsOption,
					CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  ps.IsOption     END IsOption,
					  psd.IsMust,
					  ps.PreferenceType
			  FROM ctePreferenceSceneSettingList 	cte
			 -- INNER JOIN ctenPreferenceIsOptioTree ctepit ON ctepit.PreferenceSettingRID=cte.PreferenceSettingRID
			 left JOIN dbo.PreferenceSceneDtl psd ON cte.PreferenceSettingRID=psd.PreferenceSettingRID  AND psd.RecStatus='A' 	AND (ISNULL(@pSysPage,'')<>'')
			 LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID  AND pse.SysPage=@pSysPage AND  pse.DeptCode=@pDeptCode AND pse.RecStatus='A'
			 left JOIN dbo.PreferenceSetting PS ON cte.PreferenceSettingRID=ps.RowID AND PS.RecStatus='A' 
			 left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=cte.PreferenceCd	
			 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd		
			 left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=ps.RowID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable   AND (@pPrefereneceSettingRID!=0 OR pt.IsOther='N')
			 WHERE (cte.IsOption='N' OR  pt.IsOther='Y')   
			 AND (pcn2.RowID IS NOT NULL OR ps.PreferenceLevel=1) AND 
			 (cte.ParentIsOption='Y' OR cte.ParentIsOption IS NOT NULL OR @pPrefereneceSettingRID=0  OR  pt.IsOther='Y')
			 AND( pse.RowID IS NOT NULL OR (ISNULL(@pSysPage,'')=''))
			UNION ALL
			SELECT  cte.PreferenceSettingRID AS PreferenceSettingRID,			
					ISNULL(pt.RowID ,0) AS PreferenceTranRID,
					pcn.HeaderPreferenceCName,		 			
					CASE WHEN   pt.IsOther ='Y' THEN pcn.CName else   ISNULL(pcn2.CName,'') END   AS  ParentPreferenceName ,  
					CASE WHEN   pt.IsOther ='Y' THEN pt.RecValue else  ps.CName END   PreferenceName,    
					  CASE WHEN   pt.IsOther ='Y' THEN 0 else ps.SeqNo END SeqNo ,
					CASE WHEN   pt.IsOther ='Y' THEN   ps.PreferenceLevel+1 else  ps.PreferenceLevel  END  AS PreferenceLevel,
					pt.IsLike AS IsLike,
					pt.IsOther IsOther,	
					ISNULL(psd.IsShow,'Y') AS IsShow,
					ISNULL(psd.IsReadOnly,'N') AS IsReadOnly,
					ISNULL(pt.Remark,'') Remark,			
					PS.PreferenceCd,
					CASE WHEN   pt.IsOther ='Y' THEN  pt.PreferenceRID else   ISNULL(pcn2.RowID,0)  END  AS ParentSettingRID,
					CASE WHEN   pt.IsOther ='Y' THEN  ps.PreferenceCd else   ps.ParentCd  END  AS ParentCd,  				
					CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  ps.IsOption     END IsOption,
					  psd.IsMust,
					  ps.PreferenceType
			  FROM ctePreferenceSceneSettingList 	cte
			 -- INNER JOIN ctenPreferenceIsOptioTree ctepit ON ctepit.PreferenceSettingRID=cte.PreferenceSettingRID
			 left JOIN dbo.PreferenceSceneDtl psd ON cte.PreferenceSettingRID=psd.PreferenceSettingRID  AND psd.RecStatus='A' 	AND (ISNULL(@pSysPage,'')<>'')
			 LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID  AND pse.SysPage=@pSysPage AND  pse.DeptCode=@pDeptCode AND pse.RecStatus='A'
			 left JOIN dbo.PreferenceSetting PS ON cte.PreferenceSettingRID=ps.RowID AND PS.RecStatus='A' 
			 left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=cte.PreferenceCd	
			 LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd		
			 left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=ps.RowID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable  AND @pSysPage=pt.SysPage  AND pt.IsOther='Y'
			 WHERE   pt.IsOther='Y' AND @pPrefereneceSettingRID=0
			 AND (pcn2.RowID IS NOT NULL OR ps.PreferenceLevel=1)
			 AND  (cte.ParentIsOption='Y' OR (cte.ParentIsOption IS NOT NULL OR @pPrefereneceSettingRID=0) )
			 AND( pse.RowID IS NOT NULL OR (ISNULL(@pSysPage,'')=''))
			 UNION ALL
			 SELECT cte.PreferenceSettingRID AS PreferenceSettingRID,
				ISNULL(pt.RowID ,0) AS PreferenceTranRID,
				pcn.HeaderPreferenceCName,
				pcn2.CName AS ParentPreferenceName,
				ps.CName AS PreferenceName,
				CASE WHEN   pt.IsOther ='Y' THEN 0 ELSE ps.SeqNo END SeqNo,
				 ps.PreferenceLevel ,
				pt.IsLike AS IsLike,
				pt.IsOther IsOther,	
				ISNULL(psd.IsShow,'Y') AS IsShow,
				ISNULL(psd.IsReadOnly,'N') AS IsReadOnly,
				ISNULL(pt.Remark,'') Remark,			
				PS.PreferenceCd,
				CASE WHEN   pt.IsOther ='Y' THEN  pt.PreferenceRID else   ISNULL(pcn2.RowID,0)  END  AS ParentSettingRID,
				CASE WHEN   pt.IsOther ='Y' THEN  ps.PreferenceCd else   ps.ParentCd  END  AS ParentCd,  
				CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  ps.IsOption   END IsOption,
			--	ctepit.IsOption,
				psd.IsMust,		
				ps.PreferenceType
			FROM ctePreferenceSceneSettingList cte
		--	INNER JOIN ctenPreferenceIsOptioTree ctepit ON ctepit.PreferenceSettingRID=cte.PreferenceSettingRID
			left JOIN dbo.PreferenceSetting PS ON cte.PreferenceSettingRID=ps.RowID  AND PS.RecStatus='A'
			LEFT JOIN dbo.PreferenceSceneDtl psd ON cte.PreferenceSettingRID=psd.PreferenceSettingRID  AND psd.RecStatus='A' 	AND (ISNULL(@pSysPage,'')<>'')
			LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID  AND pse.SysPage=@pSysPage AND  pse.DeptCode=@pDeptCode AND pse.RecStatus='A'
			left JOIN #sPreferenceCombineName pcn ON pcn.PreferenceCd=cte.PreferenceCd		
			LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd	
			left JOIN dbo.PreferenceTran pt ON pt.PreferenceRID=cte.PreferenceSettingRID AND Pt.RecStatus='A' AND pt.RefRid=@pRefRID AND pt.RefTable=@pRefTable AND pt.IsOther='N'	
			WHERE cte.IsOption='Y'  
			AND (PS.PreferenceLevel>1 OR @pPrefereneceSettingRID=0)
			AND  (pcn2.RowID IS NOT NULL OR @pPrefereneceSettingRID=0)
			 AND( pse.RowID IS NOT NULL OR (ISNULL(@pSysPage,'')=''))

			),cteGroupByIsMust AS(	
				SELECT cte.ParentSettingRID, cte.IsMust
				FROM cteResult cte
				GROUP BY cte.ParentSettingRID, cte.IsMust
				HAVING cte.IsMust='Y'
			)	
			SELECT cte.PreferenceSettingRID,
				   cte.PreferenceTranRID,
				   cte.HeaderPreferenceCName,
				   ISNULL(cte.ParentPreferenceName,'') ParentPreferenceName, 
				   cte.PreferenceName,
				   cte.SeqNo,
				   cte.PreferenceLevel,
				   ISNULL(CAST(cte.IsLike AS  varchar(1)),'') IsLike,
				   ISNULL(CAST(cte.IsOther AS  varchar(1)),'') IsOther,  
				   cte.IsShow,
				   cte.IsReadOnly,
				   cte.Remark,
				   cte.PreferenceCd,
				   cte.ParentSettingRID,
				   cte.ParentCd,
				   cteTree.IsOption,
				   ISNULL(ctegbim.IsMust,'N')   IsMust
				--   cte.PreferenceType
				   FROM cteResult cte
				   INNER JOIN ctenPreferenceIsOptioTree cteTree ON cteTree.PreferenceSettingRID = cte.PreferenceSettingRID
				   LEFT JOIN cteGroupByIsMust ctegbim ON cte.ParentSettingRID=ctegbim.ParentSettingRID
				   WHERE CTE.PreferenceType='CUSTOM'
				   ORDER BY ISNULL(ctegbim.IsMust,'N') DESC, cte.PreferenceLevel ,cte.PreferenceSettingRID ASC
				   */
		 END
        

	 
			IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
				DROP TABLE #sPreferenceCombineName	

			IF OBJECT_ID('tempdb..#tmpDistinctPreferenceSceneSettingTree') IS NOT NULL 
				DROP TABLE #tmpDistinctPreferenceSceneSettingTree	

			IF OBJECT_ID('tempdb..#tmpPreferenceSceneSettingList') IS NOT NULL 
				DROP TABLE #tmpPreferenceSceneSettingList	


	END
GO
