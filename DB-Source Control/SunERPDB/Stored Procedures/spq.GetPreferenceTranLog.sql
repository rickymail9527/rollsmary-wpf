SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPreferenceTranLog]
(		
                @pSysPage  VARCHAR(50)='',
				@pKeyWord NVARCHAR(50)=N'',	
				@pStartDT DATETIME2(7),
				@pEndDT DATETIME2(7)
)
AS 

    BEGIN	  
	

			CREATE TABLE #sPreferenceCombineName(
						RowID BIGINT,
						PreferenceCd VARCHAR(50),
						HeaderPreferenceCName NVARCHAR(100),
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
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
			WHERE ps.PreferenceLevel = 3 AND ps.RecStatus='A'
			UNION ALL 
			SELECT ps.RowID, ps.PreferenceCd,ps4.CName AS HeaderPreferenceCName,(ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
			INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd AND ps4.RecStatus='A'
			WHERE ps.PreferenceLevel = 4 AND ps.RecStatus='A'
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

			



;WITH ctePreferenceSceneDtl AS(
		SELECT psd.RowID,
			   psd.PreferenceSceneRID,
			   psd.PreferenceSettingRID,
			   psd.ShowType,
			   psd.PageNo,
			   psd.PageType,
			   psd.IsShow,
			   psd.IsReadOnly,
			   psd.IsMust,
			   psd.IsSingle,
			   psd.RecSeq,
			   psd.RecStatus,
			   psd.UpdBy,
			   psd.UpdDT,
			   psd.CrtBy,
			   psd.CrtTimestamp,
			   ps.SysPage,
			   PS.DeptCode
		FROM dbo.PreferenceSceneDtl psd
		INNER JOIN dbo.PreferenceScene ps ON ps.RowID=psd.PreferenceSceneRID
	),
	ctePreferenceTranGUIDGroup AS (		
		SELECT UUID,SysPage,DeptCode,UpdBy,UpdDT,RefTable,RefRid 
		FROM PreferenceTran 
		WHERE PreferenceType='CUSTOM'
		GROUP BY UUID,SysPage,DeptCode,UpdBy,UpdDT,RefTable,RefRid	
	),cteLastestGUIDePreferenceSetting AS (
	SELECT  ROW_NUMBER() OVER (PARTITION BY pt.UUID,pt.SysPage,psd.PreferenceSettingRID ORDER BY psd.UpdDT DESC) AS RowNum,		
			pt.UUID,
			psd.PreferenceSettingRID,
			psd.RowID AS PreferenceSceneDtlRID,	
			psd.PreferenceSceneRID,
			psd.RecStatus,
			psd.UpdDT AS PreferenceSceneDtlUpdDT,
			psd.IsMust,
			pt.UpdBy,
			pt.UpdDT,
			pt.SysPage,
			pt.RefTable,
			pt.RefRid
	FROM ctePreferenceTranGUIDGroup pt
	LEFT JOIN ctePreferenceSceneDtl psd ON  pt.SysPage=psd.SysPage AND pt.UpdDT> psd.UpdDT AND pt.DeptCode=psd.DeptCode
	WHERE pt.SysPage!=''
), ctePreferenceeOrderResult AS(
		SELECT ROW_NUMBER()OVER(PARTITION BY  pt.RefRid,pt.RefTable,parent.RowID  ORDER BY pt.UpdDT asc) RowNum,UUID,RefRid,RefTable,parent.RowID AS parentSettingRID,pt.UpdDT
		FROM dbo.PreferenceTran pt
		LEFT JOIN dbo.PreferenceSetting PS ON PS.RowID=pt.PreferenceRID
		LEFT JOIN  dbo.PreferenceSetting parent ON PS.ParentCd=parent.PreferenceCd
		WHERE parent.RowID IS NOT NULL AND pt.PreferenceType='CUSTOM'
),cteGrpPreferenceOrderResult AS (
	SELECT  ROW_NUMBER()OVER(PARTITION BY  cte.RefRid,cte.RefTable  ORDER BY cte.UpdDT desc) RowNum,
                                                                                                             cte.UUID,
                                                                                                             cte.RefRid,
                                                                                                             cte.RefTable,
                                                                                                             cte.parentSettingRID,
                                                                                                             cte.UpdDT
																											 FROM ctePreferenceeOrderResult cte WHERE cte.RowNum=1 	
    ),ctePreferenceTran AS (
		 SELECT 
                cte.UUID,
                cte.RefRid,
                cte.RefTable,
                cte.parentSettingRID,
                cte.UpdDT FROM cteGrpPreferenceOrderResult  cte
		UNION ALL
       SELECT 
                cte.UUID,
                cte2.RefRid,
                cte2.RefTable,
                cte2.parentSettingRID,
                cte.UpdDT FROM cteGrpPreferenceOrderResult  cte
				INNER JOIN cteGrpPreferenceOrderResult cte2 ON cte.RefRid=cte2.RefRid AND cte.RefTable=cte2.RefTable AND cte2.RowNum>cte.RowNum
       )
	,cteResult AS(
	SELECT 
		0 AS PreferenceTranRID,
	   cte.UUID,
	   CASE WHEN  cte.RefTable='mAgent' THEN  ma.wAgentCode ELSE mcustra.wAgentCode END AgentCode ,
	   CASE WHEN  cte.RefTable='mAgent' THEN  ma.wAgentCodeIn ELSE mcustra.wAgentCodeIn END AgentCodeIn ,
	   CASE WHEN  cte.RefTable='mAgent' THEN  ma.wAgentCode_Old ELSE mcustra.wAgentCode_Old END AgentCode_Old ,			
	   CASE WHEN  cte.RefTable='mAgent' THEN  ma.wCName ELSE cust.CustName END CName ,
	   CASE WHEN  cte.RefTable='mAgent' THEN ISNULL(ma.wAuthIdentity,'') ELSE ISNULL(mcustra.wAuthIdentity,'') END AuthIdentity ,
	   cte.UpdBy,
	   '' AS UpdByName	,
		cte.UpdDT,	
        pcn.PreferenceCd,
   		pcn.CName AS  PreferenceEditPath,
	   	'' IsLike,
		'' IsOther,
		cte.SysPage,
		'' AS Remark
	FROM cteLastestGUIDePreferenceSetting cte
	left JOIN ctePreferenceTran pt ON PT.UUID=CTE.UUID AND pt.parentSettingRID=cte.PreferenceSettingRID	
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.RowID=CTE.RefRid  AND cte.RefTable='mAgent'
	LEFT JOIN SUNERP.dbo.Customer cust ON cust.RowID=CTE.RefRid AND cte.RefTable='Customer'
	LEFT JOIN  dbo.CustomerRelate mcr ON mcr.CustomerRID=cust.RowID
	LEFT JOIN RollsMary.dbo.mAgent mcustra ON mcustra.wAgentCodeIn=mcr.AgentCodeIn
	INNER JOIN #sPreferenceCombineName pcn ON pcn.RowID=cte.PreferenceSettingRID
	WHERE cte.RowNum=1  AND PT.UUID IS NULL   AND cte.IsMust ='Y'
UNION ALL
SELECT pt.RowID AS PreferenceTranRID,
		pt.UUID,
 		CASE WHEN  pt.RefTable='mAgent' THEN  ma.wAgentCode ELSE mcustra.wAgentCode END AgentCode ,
	    CASE WHEN  pt.RefTable='mAgent' THEN  ma.wAgentCodeIn ELSE mcustra.wAgentCodeIn END AgentCodeIn ,
	    CASE WHEN  pt.RefTable='mAgent' THEN  ma.wAgentCode_Old ELSE mcustra.wAgentCode_Old END AgentCode_Old ,			
	    CASE WHEN  pt.RefTable='mAgent' THEN  ma.wCName ELSE cust.CustName END CName ,
		CASE WHEN  pt.RefTable='mAgent' THEN ISNULL(ma.wAuthIdentity,'') ELSE ISNULL(mcustra.wAuthIdentity,'') END AuthIdentity ,
		pt.UpdBy,
		ISNULL(mu.wName,'') AS UpdByName,
		pt.UpdDT,	
        pcn.PreferenceCd,
   	    CASE WHEN pt.IsOther='Y' THEN   pcn.CName  +'>'+pt.RecValue  ELSE 	pcn2.CName  +'>'+ps.CName  END PreferenceEditPath,
	   	pt.IsLike,
		pt.IsOther,
		pt.SysPage,
		pt.Remark
FROM dbo.PreferenceTran pt
LEFT JOIN RollsMary.dbo.mAgent ma ON ma.RowID=pt.RefRid  AND pt.RefTable='mAgent'
LEFT JOIN SUNERP.dbo.Customer cust ON cust.RowID=pt.RefRid AND pt.RefTable='Customer'
LEFT JOIN  dbo.CustomerRelate mcr ON mcr.CustomerRID=cust.RowID
LEFT JOIN RollsMary.dbo.mAgent mcustra ON mcustra.wAgentCodeIn=mcr.AgentCodeIn
LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pt.UpdBy
INNER JOIN #sPreferenceCombineName pcn ON pcn.RowID=pt.PreferenceRID
INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=pt.PreferenceRID
LEFT JOIN #sPreferenceCombineName pcn2 ON pcn2.PreferenceCd=ps.ParentCd
),cteGuidUpdatedBy AS(
	SELECT DISTINCT UUID,
		ISNULL(pt.UpdBy,0) AS UpdBy ,
		ISNULL(mu.wName,'') AS UpdByName,
		pt.UpdDT	 FROM dbo.PreferenceTran pt
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pt.UpdBy
)
SELECT cte.PreferenceTranRID,
	   ROW_NUMBER()OVER (PARTITION BY cte.UUID ORDER BY cte.PreferenceTranRID DESC) SeqNo,       
       cte.UUID RecGuid,
       ISNULL(cte.AgentCode,'') AgentCode,
       ISNULL(cte.AgentCodeIn,'') AgentCodeIn,
       ISNULL( cte.AgentCode_Old,'') AgentCode_Old,
       ISNULL( cte.CName,'') CName,
       cte.AuthIdentity,
       ISNULL(ctegub.UpdBy,0) AS UpdBy,
       ISNULL(ctegub.UpdByName,'') AS UpdByName,
       ISNULL(ctegub.UpdDT,'') UpdDT ,
       cte.PreferenceCd,
       CASE WHEN cte.PreferenceTranRID=0 THEN N'必填選項 : '+  ISNULL(cte.PreferenceEditPath,'') ELSE ISNULL(cte.PreferenceEditPath,'') end PreferenceEditPath,
       cte.IsLike,
	   CASE WHEN cte.IsLike='' THEN '' else  CASE WHEN cte.IsLike='Y'  THEN 'N' ELSE 'Y' END  END  DisLike,
       cte.IsOther,
	   cte.SysPage,
	   ISNULL(lui.Title,'') AS SysPageName,
	   ISNULL(cte.Remark,'') Remark
	   FROM cteResult  cte  
	   LEFT JOIN cteGuidUpdatedBy ctegub ON ctegub.UUID=cte.UUID AND cte.UUID!=''
	   LEFT JOIN dbo.LookUpItem lui ON lui.RecCode=cte.SysPage AND lui.RecType='Preference_SysPage'
	   WHERE  (cte.UpdDT>=@pStartDT OR ISNULL(@pStartDT,'')='') AND 
			   (cte.UpdDT<=@pEndDT OR ISNULL(@pEndDT,'')='') AND 
			  ( cte.PreferenceEditPath LIKE '%'+@pKeyWord+'%') AND 
			  ( cte.SysPage=@pSysPage OR ISNULL(@pSysPage,'')='') AND
              cte.UUID!=''
	   ORDER BY cte.UpdDT DESC ,cte.PreferenceTranRID desc


	IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
		DROP TABLE #sPreferenceCombineName		
    END;

GO
