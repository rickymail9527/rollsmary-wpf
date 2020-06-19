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
	@pRefRID BIGINT='1000050266',
	@pRefTable   VARCHAR(50)='mAgent'   
)
AS
BEGIN
		CREATE TABLE #sPreferenceCombineName(
			RowID BIGINT,
			PreferenceCd VARCHAR(50),
			HeaderPreferenceCName NVARCHAR(100 ),
			CName NVARCHAR(2000),
			EName VARCHAR(2000)
		)
			
			
	;WITH cteCombineName AS (	   
			SELECT ps.RowID ,ps.PreferenceCd,ps.CName AS HeaderPreferenceCName,ps.EName AS EName,ps.CName AS CName FROM dbo.PreferenceSetting ps
			WHERE ps.PreferenceLevel = 1 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID, ps.PreferenceCd,ps2.CName AS HeaderPreferenceCName,(ps2.EName+' > '+ps.EName) AS EName,(ps2.CName+' > '+ps.CName) AS CName FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
			WHERE ps.PreferenceLevel = 2 AND ps.RecStatus='A'
			UNION ALL
			SELECT ps.RowID, ps.PreferenceCd,ps3.CName AS HeaderPreferenceCName,(ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
			WHERE ps.PreferenceLevel = 3 AND ps.RecStatus='A'
			UNION ALL 
			SELECT ps.RowID, ps.PreferenceCd,ps4.CName AS HeaderPreferenceCName,(ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd AND ps4.RecStatus='A'
			WHERE ps.PreferenceLevel = 4 	AND ps.RecStatus='A'
		)
		INSERT INTO #sPreferenceCombineName
		(
			RowID,
			PreferenceCd,
			HeaderPreferenceCName,
			CName,
			EName
		)
		SELECT 
		ccn.RowID,
		ccn.PreferenceCd,
		ccn.HeaderPreferenceCName,
		ccn.CName,
		ccn.EName
		FROM cteCombineName ccn

			   
	IF @pPrefereneceSettingRID!=0 OR @pSysPage<>'' BEGIN

		
		;WITH ctPreferenceSceneSettingTree AS
							(
										SELECT 1 AS level, 
												ps.RowID AS PreferenceSettingRID,
												ps.PreferenceCd,
												ps.ParentCd,
												ps.IsOption ,
												CASE WHEN ISNULL(psd.RowID,0)!=0 OR ISNULL(pse.SysPage,'')=@pSysPage  THEN 'Y' ELSE  'N' END AS IsExist ,
												CASE WHEN ISNULL(psd.RowID,0)!=0 OR ISNULL(pse.SysPage,'')=@pSysPage  THEN  psd.IsReadOnly ELSE  'N' END AS IsReadOnly 
										FROM dbo.PreferenceSetting ps
										LEFT JOIN dbo.PreferenceSceneDtl psd ON psd.PreferenceSettingRID=ps.RowID AND psd.RecStatus='A'  AND @pSysPage<>'' --AND ISNULL(@pPrefereneceSettingRID,0)<>0
										LEFT JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID AND pse.RecStatus='A' AND (ISNULL(pse.DeptCode,'')=@pDeptCode AND ISNULL(pse.SysPage,'')=@pSysPage)
									WHERE  ps.RecStatus='A'  AND
												(pse.RowID IS NOT NULL OR  ISNULL(pse.SysPage,'')=@pSysPage) 							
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
			),cteDistinctPreferenceSceneSettingTree AS (
				SELECT DISTINCT CTE.PreferenceSettingRID,CTE.PreferenceCd,CTE.ParentCd,cte.IsExist,cte.IsReadOnly FROM ctPreferenceSceneSettingTree CTE
						
			  ),ctenPreferenceIsOptioTree AS	(
						SELECT 1 AS level, ps.RowID AS PreferenceSettingRID,ps.PreferenceCd,ps.ParentCd,ps.IsOption  FROM dbo.PreferenceSetting ps 	
						WHERE ps.PreferenceLevel=1
						UNION ALL 
						SELECT s.level+1,a.RowID AS PreferenceSettingRID,a.PreferenceCd,a.ParentCd,CASE WHEN s.IsOption='Y' THEN S.IsOption ELSE a.IsOption END AS IsOption
						FROM PreferenceSetting a
						INNER JOIN ctenPreferenceIsOptioTree s ON a.ParentCd = s.PreferenceCd 
				),ctePreferenceSettingTree AS (
										SELECT 
										
											   cte.PreferenceSettingRID,
											   cte.PreferenceCd,
											   cte.ParentCd,
											  -- cte.IsOption,
											   cte.IsExist ,
											   cte.IsReadOnly
										FROM cteDistinctPreferenceSceneSettingTree cte
										WHERE CTE.PreferenceSettingRID =@pPrefereneceSettingRID OR ISNULL(@pPrefereneceSettingRID,0)=0
										UNION ALL 
										SELECT 
											   a.RowID AS PreferenceSettingRID,
											   a.PreferenceCd,
											   a.ParentCd,
											--   CASE WHEN s.IsOption='Y' THEN s.IsOption ELSE a.IsOption   END AS IsOption ,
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
												CASE WHEN 
														s.IsReadOnly='Y'
												THEN
														s.IsReadOnly
												ELSE 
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
										INNER JOIN ctePreferenceSettingTree s ON a.ParentCd = s.PreferenceCd 
										WHERE a.RecStatus='A'
	
					),cteExistSceneSetting AS (
							SELECT 
							  
								   cte.PreferenceSettingRID,
								   cte.PreferenceCd,
								   cte.ParentCd,                             
								   cte.IsExist 
								   IsShow,
								   cte.IsReadOnly,
								   IsMust
							FROM CtePreferenceSettingTree cte
							INNER JOIN dbo.PreferenceSceneDtl psd ON cte.PreferenceSettingRID=psd.PreferenceSettingRID  AND psd.RecStatus='A' 	AND (ISNULL(@pSysPage,'')<>'')
							INNER JOIN dbo.PreferenceScene pse ON pse.RowID=psd.PreferenceSceneRID  AND pse.RecStatus='A'							
							WHERE cte.IsExist='Y' AND pse.SysPage=@pSysPage AND  pse.DeptCode=@pDeptCode
							)
					,cteDisplayLst AS (
						SELECT   DISTINCT
								   cte.PreferenceSettingRID,
								   cte.PreferenceCd,
								   cte.ParentCd,
								   cte.IsExist ,
								   ISNULL(IsShow,'Y') IsShow,
								   ISNULL(cte.IsReadOnly,'N') IsReadOnly,
								   ISNULL(IsMusT,'N')	IsMusT			 
							FROM CtePreferenceSettingTree cte
							LEFT JOIN cteExistSceneSetting cteess ON cteess.PreferenceSettingRID=cte.PreferenceSettingRID						
				  ),cteResult AS (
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
					CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  ctepit.IsOption     END IsOption,
					cte.IsMust,
					ps.PreferenceType
			 FROM cteDisplayLst 	cte
			 INNER JOIN ctenPreferenceIsOptioTree ctepit ON ctepit.PreferenceSettingRID=cte.PreferenceSettingRID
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
				CASE WHEN   pt.IsOther ='Y' THEN 'N' ELSE  ctepit.IsOption   END IsOption,
			--	ctepit.IsOption,
				cte.IsMust,
				ps.PreferenceType
			FROM cteDisplayLst cte
			INNER JOIN ctenPreferenceIsOptioTree ctepit ON ctepit.PreferenceSettingRID=cte.PreferenceSettingRID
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
           cteTree.IsOption,		
		   ISNULL(ctegbim.IsMust,'N')   IsMust
		 --  cte.PreferenceType
		   FROM cteResult cte
		   INNER JOIN ctenPreferenceIsOptioTree cteTree ON cteTree.PreferenceSettingRID = cte.PreferenceSettingRID
		   LEFT JOIN cteGroupByIsMust ctegbim ON cte.ParentSettingRID=ctegbim.ParentSettingRID
		    WHERE CTE.PreferenceType='CUSTOM'
		   ORDER BY ISNULL(ctegbim.IsMust,'N') DESC, cte.PreferenceLevel ,cte.PreferenceSettingRID ASC	 

	END
		
	 IF @pPrefereneceSettingRID=0 AND @pSysPage='' BEGIN
								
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

		END
        

	 
	IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
		DROP TABLE #sPreferenceCombineName		   

END
GO
