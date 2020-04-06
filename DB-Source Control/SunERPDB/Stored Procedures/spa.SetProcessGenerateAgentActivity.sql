SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessGenerateAgentActivity]
/*
*/
(    
	@pProcessCode		VARCHAR(50),
	@pStartDate			DATE= '2019-03-27',
	@pEndDate			DATE ='2019-07-23' ,
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
		
				
		DECLARE     @pSkipExist CHAR(1)='N',
					@sNow DATETIME2(7) = dbo.fnUTC8Now(),
					@sAgentActivityJson NVARCHAR(MAX)
        			
		CREATE TABLE #tmpAgentActivity(
				RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
				RowID BIGINT,
				CrtTimestamp DATETIME2(7),
				AgentCodeIn VARCHAR(14),
				RefTable VARCHAR(50),
				RefRID BIGINT,
				RecSource VARCHAR(50),
				ActivityType VARCHAR(20),
				SubType VARCHAR(20),
				Title NVARCHAR(100),
				SubTitle NVARCHAR(200),
				Remark NVARCHAR(4000),
				StartDate DATE,
				EndDate DATE,
				StartTimestamp DATETIME2(7),
				EndTimestamp DATETIME2(7),
				UpdDt DATETIME2(7),
				RecStatus VARCHAR(20),
				ShowStatus VARCHAR(20),
				LastUpdDt DATETIME2(7),
				RecordState CHAR(1)
			)
			

		IF @pProcessCode='CONTACT_MD' 
		BEGIN
			;WITH cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='CONTACT_MD_AgentName' then 1
					 WHEN aad.TemplateName='CONTACT_MD_AgentType' then 2
					 WHEN aad.TemplateName='CONTACT_MD_FollowDt'  THEN 3
					 END as SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_MD_AgentName' then  N'戶口姓名: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_MD_AgentType' then  N'客人身份: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_MD_FollowDt'  THEN  N'接觸時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad		
				WHERE aad.TemplateName IN ('CONTACT_MD_AgentName','CONTACT_MD_AgentType','CONTACT_MD_FollowDt')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MD'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,		
				CASE WHEN aad.TemplateName='CONTACT_MD_AgentName' then  1
					 WHEN aad.TemplateName='CONTACT_MD_AgentType' then  2 
					 WHEN aad.TemplateName='CONTACT_MD_FollowDt'  THEN  3
					 WHEN aad.TemplateName='CONTACT_MD_AuthIdentity'  THEN  4
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_MD_AgentName' then  N'客人身份: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_MD_AgentType' then  N'本場接觸身份: ' + aad.RecString   
					 WHEN aad.TemplateName='CONTACT_MD_FollowDt'  THEN  N'接觸時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_MD_AuthIdentity'  THEN  N'在場客人: ' + aad.RecString   
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				WHERE aad.TemplateName IN ('CONTACT_MD_AgentName','CONTACT_MD_AgentType','CONTACT_MD_FollowDt','CONTACT_MD_AuthIdentity')		
			),
			cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MD'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)			
			SELECT aa.RowID,
                   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   aa.Title,
                   ctest.SubTitle,
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState
			FROM SUNERP_Warehouse.dbo.AgentActivity aa			
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
		    WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MD' 
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		ELSE IF @pProcessCode='CONTACT_VIP'
		BEGIN

			;WITH cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='CONTACT_VIP_InTouchType' then 1
				     WHEN aad.TemplateName='CONTACT_VIP_AuthIdentity' then 2
					 WHEN aad.TemplateName='CONTACT_VIP_RecordDatetime' THEN 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_VIP_InTouchType' then  N'接觸途徑: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_VIP_AuthIdentity' then  N'戶口身份: ' + aad.RecString 			
					 WHEN aad.TemplateName='CONTACT_VIP_RecordDatetime' then  N'接觸時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 				
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad			
				WHERE aad.TemplateName IN ('CONTACT_VIP_InTouchType','CONTACT_VIP_AuthIdentity','CONTACT_VIP_RecordDatetime')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='VIP'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,		
				CASE WHEN aad.TemplateName='CONTACT_VIP_AuthIdentity' then  1
					 WHEN aad.TemplateName='CONTACT_VIP_InTouchType' then  2 
					 WHEN aad.TemplateName='CONTACT_VIP_ServiceCategory'  THEN  3
					 WHEN aad.TemplateName='CONTACT_VIP_ServiceSubCategory'  THEN  4
					 WHEN aad.TemplateName='CONTACT_VIP_CompName'  THEN  5
					 WHEN aad.TemplateName='CONTACT_VIP_IsCrossboarder'  THEN  6
					 WHEN aad.TemplateName='CONTACT_VIP_Remark'  THEN  7
					 WHEN aad.TemplateName='CONTACT_VIP_UserNameList'  THEN  8
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_VIP_AuthIdentity' then  N'戶口身份: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_VIP_InTouchType' then  N'接觸途徑: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_VIP_ServiceCategory'  THEN  N'服務類型1: ' +aad.RecString
					 WHEN aad.TemplateName='CONTACT_VIP_ServiceSubCategory'  THEN  N'服務類型2: ' +aad.RecString
					 WHEN aad.TemplateName='CONTACT_VIP_CompName'  THEN  N'場館: ' + aad.RecString+ N' 接觸時間: ' + FORMAT(aadRecordDatetime.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_VIP_IsCrossboarder'  THEN N'跨境: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_VIP_Remark'  THEN N'詳情: ' + aad.RecString			
					 WHEN aad.TemplateName='CONTACT_VIP_UserNameList'  THEN	N'參與員工: ' + aad.RecString 
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadRecordDatetime ON aad.AgentActivityRID=aadRecordDatetime.AgentActivityRID AND aadRecordDatetime.TemplateName='CONTACT_VIP_RecordDatetime'			
				WHERE aad.TemplateName IN ('CONTACT_VIP_AuthIdentity',
										   'CONTACT_VIP_InTouchType',
										   'CONTACT_VIP_ServiceCategory',
										   'CONTACT_VIP_ServiceSubCategory',
										   'CONTACT_VIP_CompName',
										   'CONTACT_VIP_IsCrossboarder',
										   'CONTACT_VIP_Remark',
										   'CONTACT_VIP_UserNameList')					
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='vip'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID,
                   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   aa.Title,
                   ctest.SubTitle,
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState			  
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
		    WHERE aa.ActivityType='CONTACT' AND  aa.SubType='vip'		
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		ELSE IF @pProcessCode='CONTACT_PIT'
		BEGIN
        
		WITH cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='CONTACT_PIT_AgentName' then 1
				     WHEN aad.TemplateName='CONTACT_PIT_AgentType' then 2
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDateTime' THEN 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_PIT_AgentName' then  N'戶口姓名: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_PIT_AgentType' then  N'戶口身份: ' + aad.RecString 			
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDateTime' then  N'接觸時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 				
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('CONTACT_PIT_AgentName','CONTACT_PIT_AgentType','CONTACT_PIT_ContactDateTime')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='PIT'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,		
				CASE WHEN aad.TemplateName='CONTACT_PIT_AgentName' then  1
					 WHEN aad.TemplateName='CONTACT_PIT_AgentType' then  2 
					 WHEN aad.TemplateName='CONTACT_PIT_CompName'  THEN  3
					 WHEN aad.TemplateName='CONTACT_PIT_StartDateTime'  THEN  4
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDateTime'  THEN  5
					 WHEN aad.TemplateName='CONTACT_PIT_ContactItem'  THEN  6
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDetail'  THEN  7
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_PIT_AgentName' then  N'戶口姓名: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_PIT_AgentType' then  N'戶口身份: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_PIT_CompName'  THEN  N'場館: ' +aad.RecString
					 WHEN aad.TemplateName='CONTACT_PIT_StartDateTime'  THEN  N'開場時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDateTime'  THEN  N'接觸時間: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_PIT_ContactItem'  THEN N'接觸類型: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_PIT_ContactDetail'  THEN N'接觸內容: ' + aad.RecString		
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('CONTACT_PIT_AgentName',
										   'CONTACT_PIT_AgentType',
										   'CONTACT_PIT_CompName',
										   'CONTACT_PIT_StartDateTime',
										   'CONTACT_PIT_ContactDateTime',
										   'CONTACT_PIT_ContactItem',
										   'CONTACT_PIT_ContactDetail')					
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='PIT'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID,
                   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   aa.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState			
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='CONTACT' AND  aa.SubType='PIT'	
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='CONTACT_CREDIT' 
		BEGIN
		
		WITH cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='CONTACT_CREDIT_AgentName' then 1
				     WHEN aad.TemplateName='CONTACT_CREDIT_ContactDateTime' then 2
					 WHEN aad.TemplateName='CONTACT_CREDIT_Follower' THEN 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_CREDIT_AgentName' then  N'戶口名稱: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_CREDIT_ContactDateTime' then  N'聯絡日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd') 		 		
					 WHEN aad.TemplateName='CONTACT_CREDIT_Follower' then  N'跟進人: ' + aad.RecString 	
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('CONTACT_CREDIT_AgentName','CONTACT_CREDIT_ContactDateTime','CONTACT_CREDIT_Follower')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='CREDIT'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,		
				CASE WHEN aad.TemplateName='CONTACT_CREDIT_AgentName' then  1
					 WHEN aad.TemplateName='CONTACT_CREDIT_ContactDateTime' then  2 
					 WHEN aad.TemplateName='CONTACT_CREDIT_Solution'  THEN  3
					 WHEN aad.TemplateName='CONTACT_CREDIT_Response'  THEN  4
					 WHEN aad.TemplateName='CONTACT_CREDIT_Remark'  THEN  5
					 WHEN aad.TemplateName='CONTACT_CREDIT_LitigateStartDate'  THEN  6
					 WHEN aad.TemplateName='CONTACT_CREDIT_LitigateRemark'  THEN  7
					 WHEN aad.TemplateName='CONTACT_CREDIT_AssetDate'  THEN  8
					 WHEN aad.TemplateName='CONTACT_CREDIT_AssetRemark'  THEN  9
					 WHEN aad.TemplateName='CONTACT_CREDIT_NextFollowDate'  THEN  10
					 WHEN aad.TemplateName='CONTACT_CREDIT_Follower'  THEN  11					 
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_CREDIT_AgentName' then  N'戶口名稱: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_ContactDateTime' then  N'聯絡日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='CONTACT_CREDIT_Solution'  THEN  N'方案: ' +aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_Response'  THEN  N'回應: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_Remark'  THEN  N'備註: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_LitigateStartDate'  THEN  N'開始訴訟日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='CONTACT_CREDIT_LitigateRemark'  THEN  N'訴訟情況: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_AssetDate'  THEN  N'資產處置日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='CONTACT_CREDIT_AssetRemark'  THEN  N'資產情況: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_CREDIT_NextFollowDate'  THEN N'下次需跟進日期: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='CONTACT_CREDIT_Follower'  THEN  N'跟進人: ' +  aad.RecString
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('CONTACT_CREDIT_AgentName',
										   'CONTACT_CREDIT_ContactDateTime',
										   'CONTACT_CREDIT_Solution',
										   'CONTACT_CREDIT_Response',
										   'CONTACT_CREDIT_Remark',
										   'CONTACT_CREDIT_LitigateStartDate',
										   'CONTACT_CREDIT_LitigateRemark',
										   'CONTACT_CREDIT_AssetDate',
										   'CONTACT_CREDIT_AssetRemark',
										   'CONTACT_CREDIT_NextFollowDate',
										   'CONTACT_CREDIT_Follower')					
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='CREDIT'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   aa.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE  aa.ActivityType='CONTACT' AND  aa.SubType='CREDIT'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='GAMING_PIT' 
		BEGIN

		WITH cteTitle AS(
				SELECT aad.AgentActivityRID,				
				CASE WHEN aad.TemplateName='GAMING_BACCARAT_CompName' then  aad.RecString + ' | ' + aadCheckStatus.RecString END AS Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				LEFT JOIN  SUNERP_Warehouse.dbo.AgentActivityDtl  aadCheckStatus ON aad.AgentActivityRID=aadCheckStatus.AgentActivityRID AND aadCheckStatus.TemplateName='GAMING_BACCARAT_CheckStatus'			
				WHERE aad.TemplateName IN ('GAMING_BACCARAT_CompName')		
			),			
			cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='GAMING_BACCARAT_AgentType' then 1
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='GAMING_BACCARAT_AgentType' then  N'本場身份: ' + aad.RecString 					
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('GAMING_BACCARAT_AgentType')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='GAMING' AND  aa.SubType='GAMING'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
			SELECT aad.AgentActivityRID,		
				CASE WHEN aad.TemplateName='GAMING_BACCARAT_AgentNickName' then  1
					 WHEN aad.TemplateName='GAMING_BACCARAT_AgentType' then  2 
					 WHEN aad.TemplateName='GAMING_BACCARAT_SysAgentType'  THEN  3
					 WHEN aad.TemplateName='GAMING_BACCARAT_AccountType'  THEN  4
					 WHEN aad.TemplateName='GAMING_BACCARAT_CustName'  THEN  5
					 WHEN aad.TemplateName='GAMING_BACCARAT_CapitalStr'  THEN  6
					 WHEN aad.TemplateName='GAMING_BACCARAT_LeaveStr'  THEN  7
					 WHEN aad.TemplateName='GAMING_BACCARAT_WinLossAmt'  THEN  8
					 WHEN aad.TemplateName='GAMING_BACCARAT_RollingAmt'  THEN  9
					 WHEN aad.TemplateName='GAMING_BACCARAT_StartDateTime'  THEN  10
					 WHEN aad.TemplateName='GAMING_BACCARAT_EndDateTime'  THEN  11
					 WHEN aad.TemplateName='GAMING_BACCARAT_UpdByID'  THEN  12
					 WHEN aad.TemplateName='GAMING_BACCARAT_Follower'  THEN  13
					 END SeqNo,
				CASE WHEN aad.TemplateName='GAMING_BACCARAT_AgentNickName' then  N'暱稱: ' +  aad.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_AgentType' then  N'本場身份: '+  aad.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_SysAgentType'  THEN  N'系統身份: ' +aad.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_AccountType'  THEN  N'級別: ' + aad.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_CustName'  THEN  N'客人名稱: ' +  aad.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_CapitalStr'  THEN  N'本金: ' + aad.RecString+ ' '+aadCurrCode.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_LeaveStr'  THEN  N'離台數: ' +  aad.RecString+ ' '+aadCurrCode.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_RollingAmt'  THEN  N'上下數: ' + (CASE WHEN aad.RecNumeric>0 THEN N'客上 ' + FORMAT(ROUND(aad.RecNumeric,2,1),'0.##') 
																								   WHEN aad.RecNumeric>0 THEN N'客下 ' + FORMAT(ROUND(aad.RecNumeric* -1,2,1),'0.##') 	
																								   ELSE N'和 0' END)	+  N'萬 ' + aadCurrCode.RecString																						
					 WHEN aad.TemplateName='GAMING_BACCARAT_WinLossAmt'  THEN  N'轉碼數: ' +  FORMAT(aad.RecNumeric,'0.##') + N'萬 ' + aadCurrCode.RecString
					 WHEN aad.TemplateName='GAMING_BACCARAT_StartDateTime'  THEN N'開始時間: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='GAMING_BACCARAT_EndDateTime'  THEN  N'離台時間: '+  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='GAMING_BACCARAT_UpdByID'  THEN  N'經手人: ' + aad.RecString
					  WHEN aad.TemplateName='GAMING_BACCARAT_Follower'  THEN  N'跟進紅別\人員: ' + aad.RecString

					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadCurrCode ON aad.AgentActivityRID=aadCurrCode.AgentActivityRID AND aadCurrCode.TemplateName='GAMING_BACCARAT_CurrCode'			
				WHERE aad.TemplateName IN ('GAMING_BACCARAT_AgentNickName',
										   'GAMING_BACCARAT_AgentType',
										   'GAMING_BACCARAT_SysAgentType',
										   'GAMING_BACCARAT_AccountType',
										   'GAMING_BACCARAT_CustName',
										   'GAMING_BACCARAT_CapitalStr',
										   'GAMING_BACCARAT_LeaveStr',
										   'GAMING_BACCARAT_RollingAmt',
										   'GAMING_BACCARAT_WinLossAmt',
										   'GAMING_BACCARAT_StartDateTime',
										   'GAMING_BACCARAT_EndDateTime',
										   'GAMING_BACCARAT_UpdByID',
										   'GAMING_BACCARAT_Follower')					
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='GAMING' AND  aa.SubType='GAMING'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON ctet.AgentActivityRID=aa.RowID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID		
			WHERE  aa.ActivityType='GAMING' AND  aa.SubType='GAMING'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
			
		END
		IF @pProcessCode='GAMING_POKER' 
		BEGIN
		
		WITH cteTitle AS(
				SELECT aad.AgentActivityRID,				
				CASE WHEN aad.TemplateName='GAMING_POKER_CompName' then  aad.RecString + ' | ' + aadCheckStatus.RecString END AS Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				LEFT JOIN  SUNERP_Warehouse.dbo.AgentActivityDtl  aadCheckStatus ON aad.AgentActivityRID=aadCheckStatus.AgentActivityRID AND aadCheckStatus.TemplateName='GAMING_POKER_CheckStatus'			
				WHERE aad.TemplateName IN ('GAMING_POKER_CompName')		
			), 
			cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='GAMING_POKER_AgentType' then 1
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='GAMING_POKER_AgentType' then  N'本場身份: ' + aad.RecString 					
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('GAMING_POKER_AgentType')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='GAMING' AND  aa.SubType='POKER'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='GAMING_POKER_CustName' then  1
					 WHEN aad.TemplateName='GAMING_POKER_AgentType' then  2 
					 WHEN aad.TemplateName='GAMING_POKER_AccountType'  THEN  3
					 WHEN aad.TemplateName='GAMING_POKER_CapitalStr'  THEN  4
					 WHEN aad.TemplateName='GAMING_POKER_WinLossAmt'  THEN  5
					 WHEN aad.TemplateName='GAMING_POKER_LeaveStr'  THEN  6
					 WHEN aad.TemplateName='GAMING_POKER_StartDateTime'  THEN  7
					 WHEN aad.TemplateName='GAMING_POKER_EndDateTime'  THEN  8
					 END SeqNo,
				CASE WHEN aad.TemplateName='GAMING_POKER_CustName' then  N'客人名稱: ' +  aad.RecString
					 WHEN aad.TemplateName='GAMING_POKER_AgentType' then  N'本場身份: ' + aad.RecString
					 WHEN aad.TemplateName='GAMING_POKER_AccountType'  THEN  N'系統級別: ' +aad.RecString
					 WHEN aad.TemplateName='GAMING_POKER_CapitalStr'  THEN  N'本金: ' + aad.RecString+' '+ aadCurrCode.RecString
					 WHEN aad.TemplateName='GAMING_POKER_WinLossAmt'  THEN  N'上下數: '  + (CASE WHEN aad.RecNumeric>0 THEN N'客上 ' + FORMAT(ROUND(aad.RecNumeric,2,1),'0.##') 
																								   WHEN aad.RecNumeric>0 THEN N'客下 ' + FORMAT(ROUND(aad.RecNumeric* -1,2,1),'0.##') 	
																								   ELSE N'和 0' END)	+  N'萬 ' + aadCurrCode.RecString	
					 WHEN aad.TemplateName='GAMING_POKER_LeaveStr'  THEN  N'離台數: ' + aad.RecString
					 WHEN aad.TemplateName='GAMING_POKER_StartDateTime'  THEN  N'開場時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='GAMING_POKER_EndDateTime'  THEN  N'離台時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')					
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadCurrCode ON aad.AgentActivityRID=aadCurrCode.AgentActivityRID AND aadCurrCode.TemplateName='GAMING_POKER_CurrCode'			
				WHERE aad.TemplateName IN ('GAMING_POKER_CustName',
										   'GAMING_POKER_AgentType',
										   'GAMING_POKER_AccountType',
										   'GAMING_POKER_CapitalStr',
										   'GAMING_POKER_WinLossAmt',
										   'GAMING_POKER_LeaveStr',
										   'GAMING_POKER_StartDateTime',
										   'GAMING_POKER_EndDateTime')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='GAMING' AND  aa.SubType='Poker'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='GAMING' AND  aa.SubType='Poker'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='COMPLAINT_COMPLAINT' 
		BEGIN
		
			;WITH cteTitle AS(
				SELECT aad.AgentActivityRID,				
				CASE WHEN aad.TemplateName='COMPLAINT_COMPLAINT_ComplainLocation' then    N'投訴| ' + aad.RecString END AS Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad					
				WHERE aad.TemplateName IN ('COMPLAINT_COMPLAINT_ComplainLocation')		
			),  
			cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='COMPLAINT_COMPLAINT_wIntroduction' then 1
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_Type' then 2
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_RefNo' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_COMPLAINT_wIntroduction' then  N'簡介: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_Type' then  N'類型: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_RefNo' then  N'跟進編號: ' + aad.RecString
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('COMPLAINT_COMPLAINT_wIntroduction',
				                           'COMPLAINT_COMPLAINT_Type',
										   'COMPLAINT_COMPLAINT_RefNo')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='COMPLAINT'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='COMPLAINT_COMPLAINT_Content' then  1
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_ComplainDeptCd' then  2 
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_ComplainByName'  THEN  3
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_CrtDt'  THEN  4
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_DealDt'  THEN  5
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_FollowContent'  THEN  6
					 END SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_COMPLAINT_Content' then  N'內容: ' +  aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_ComplainDeptCd' then  N'投訴部門: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_ComplainByName'  THEN  N'投訴員工: ' +aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_CrtDt'  THEN  N'建立日期: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_DealDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='COMPLAINT_COMPLAINT_FollowContent'  THEN   aad.RecString		
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				WHERE aad.TemplateName IN ('COMPLAINT_COMPLAINT_Content',
										   'COMPLAINT_COMPLAINT_ComplainDeptCd',
										   'COMPLAINT_COMPLAINT_ComplainByName',
										   'COMPLAINT_COMPLAINT_CrtDt',
										   'COMPLAINT_COMPLAINT_DealDt',
										   'COMPLAINT_COMPLAINT_FollowContent')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='COMPLAINT'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='COMPLAINT'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='COMPLAINT_ADVICE' 
		BEGIN
		
		;WITH cteTtitle AS (
			SELECT aad.AgentActivityRID,
				   N'意見｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='COMPLAINT_ADVICE_ReceivedDeptCd'
		),		
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='COMPLAINT_ADVICE_Aim' then 1
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_SubType' then 2
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_RefNo' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_ADVICE_Aim' then  N'主旨: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_SubType' then  N'類型: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_RefNo' then  N'跟進編號: ' + aad.RecString
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('COMPLAINT_ADVICE_Aim',
				                           'COMPLAINT_ADVICE_SubType',
										   'COMPLAINT_ADVICE_RefNo')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='ADVICE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='COMPLAINT_ADVICE_Content' then  1
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_ReceivedDeptCd' then  2 
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_ReceivedByCName'  THEN  3
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_CrtDt'  THEN  4
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_DealDt'  THEN  5
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_FollowContent'  THEN  6
					 END SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_ADVICE_Content' then  N'內容: ' +  aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_ReceivedDeptCd' then  N'收集部門: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_ReceivedByCName'  THEN  N'收集員工: ' +aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_CrtDt'  THEN  N'建立日期: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_DealDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='COMPLAINT_ADVICE_FollowContent'  THEN   aad.RecString		
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('COMPLAINT_ADVICE_Content',
										   'COMPLAINT_ADVICE_ReceivedDeptCd',
										   'COMPLAINT_ADVICE_ReceivedByCName',
										   'COMPLAINT_ADVICE_CrtDt',
										   'COMPLAINT_ADVICE_DealDt',
										   'COMPLAINT_ADVICE_FollowContent')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='ADVICE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTtitle ctet ON ctet.AgentActivityRID=aa.RowID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='ADVICE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
		END
		IF @pProcessCode='COMPLAINT_REQUEST' 
		BEGIN
		
		;WITH cteTtitle AS (
			SELECT aad.AgentActivityRID,
				   N'需求｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='COMPLAINT_REQUEST_ReceivedDeptCd'
		),	
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='COMPLAINT_REQUEST_Aim' then 1
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_SubType' then 2
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_RefNo' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_REQUEST_Aim' then  N'主旨: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_SubType' then  N'類型: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_RefNo' then  N'跟進編號: ' + aad.RecString
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName IN ('COMPLAINT_REQUEST_Aim',
				                           'COMPLAINT_REQUEST_SubType',
										   'COMPLAINT_REQUEST_RefNo')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='REQUEST'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='COMPLAINT_REQUEST_Content' then  1
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_ReceivedDeptCd' then  2 
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_ReceivedByCName'  THEN  3
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_CrtDt'  THEN  4
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_DealDt'  THEN  5
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_FollowContent'  THEN  6
					 END SeqNo,
				CASE WHEN aad.TemplateName='COMPLAINT_REQUEST_Content' then  N'內容: ' +  aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_ReceivedDeptCd' then  N'收集部門: ' + aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_ReceivedByCName'  THEN  N'收集員工: ' +aad.RecString
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_CrtDt'  THEN  N'建立日期: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_DealDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='COMPLAINT_REQUEST_FollowContent'  THEN   aad.RecString		
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('COMPLAINT_REQUEST_Content',
										   'COMPLAINT_REQUEST_ReceivedDeptCd',
										   'COMPLAINT_REQUEST_ReceivedByCName',
										   'COMPLAINT_REQUEST_CrtDt',
										   'COMPLAINT_REQUEST_DealDt',
										   'COMPLAINT_REQUEST_FollowContent')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='REQUEST'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTtitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='COMPLAIN' AND  aa.SubType='REQUEST'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_HOTEL'
		BEGIN


		;WITH cteTitle AS (
				SELECT aad.AgentActivityRID,
				   N'酒店｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_HOTEL_HotelName'
		),
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_HOTEL_dateRemark' then 1
					 WHEN aad.TemplateName='BOOKING_HOTEL_HotelRoomName' then 2
					 WHEN aad.TemplateName='BOOKING_HOTEL_CustomerRemark' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_HOTEL_dateRemark' then  N'時間: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_HotelRoomName' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_CustomerRemark' then  N'客人: ' + aad.RecString + N' 數量: '+ aadQuantity.RecString --CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_HOTEL_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_HOTEL_dateRemark',
				                           'BOOKING_HOTEL_HotelRoomName',
										   'BOOKING_HOTEL_CustomerRemark')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HOTEL'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_HOTEL_RequestNo' then  1
					 WHEN aad.TemplateName='BOOKING_HOTEL_PaymentMethod' then  2 
					 WHEN aad.TemplateName='BOOKING_HOTEL_TotalAmount'  THEN  3
					 WHEN aad.TemplateName='BOOKING_HOTEL_Remark'  THEN  4
					 WHEN aad.TemplateName='BOOKING_HOTEL_ReqUserRidByCName'  THEN  5
					 WHEN aad.TemplateName='BOOKING_HOTEL_StaffFollwedRidByCName'  THEN  6
					 WHEN aad.TemplateName='BOOKING_HOTEL_CrtDt'  THEN  7
					 WHEN aad.TemplateName='BOOKING_HOTEL_finishDate'  THEN  8
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_HOTEL_RequestNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_PaymentMethod' then  N'付款方式: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_TotalAmount'  THEN  N'總價錢: ' + FORMAT(aad.RecNumeric,'0.##')
					 WHEN aad.TemplateName='BOOKING_HOTEL_Remark'  THEN  N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_ReqUserRidByCName'  THEN  N'要求同事: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_StaffFollwedRidByCName'  THEN    N'跟進同事: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HOTEL_CrtDt'  THEN  N'建立日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   
					 WHEN aad.TemplateName='BOOKING_HOTEL_finishDate'  THEN  N'完成日期: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_HOTEL_RequestNo',
										   'BOOKING_HOTEL_PaymentMethod',
										   'BOOKING_HOTEL_TotalAmount',
										   'BOOKING_HOTEL_Remark',
										   'BOOKING_HOTEL_ReqUserRidByCName',
										   'BOOKING_HOTEL_StaffFollwedRidByCName',
										   'BOOKING_HOTEL_CrtDt',
										   'BOOKING_HOTEL_finishDate')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HOTEL'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HOTEL'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_TICKET' 
		BEGIN
		
		;WITH cteTitle AS (
				SELECT aad.AgentActivityRID,
				   N'門票｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_TICKET_RequestedServiceCounter'
		), cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_TICKET_ShowDateTime' then 1
					 WHEN aad.TemplateName='BOOKING_TICKET_ShowName' then 2
					 WHEN aad.TemplateName='BOOKING_TICKET_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_ShowDateTime' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_TICKET_ShowName' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_TICKET_TotalQuantity'		
				WHERE aad.TemplateName IN ('BOOKING_TICKET_ShowDateTime',
				                           'BOOKING_TICKET_ShowName',
										   'BOOKING_TICKET_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TICKET'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_TICKET_PaymentMethod' then  2 
					 WHEN aad.TemplateName='BOOKING_TICKET_TotalAmt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_TICKET_Remark'  THEN  4
					 WHEN aad.TemplateName='BOOKING_TICKET_CreatedByName'  THEN  5
					 WHEN aad.TemplateName='BOOKING_TICKET_CrtDt'  THEN  6
					 WHEN aad.TemplateName='BOOKING_TICKET_ExpDt'  THEN  7
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_PaymentMethod' then  N'付款方式: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_TotalAmt'  THEN  N'總價錢: ' + FORMAT(aad.RecNumeric,'0.##')
					 WHEN aad.TemplateName='BOOKING_TICKET_Remark'  THEN  N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_CreatedByName'  THEN  N'跟進同事: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_CrtDt'  THEN    N'建立日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='BOOKING_TICKET_ExpDt'  THEN  N'建立日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   					 
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_TICKET_RefNo',
										   'BOOKING_TICKET_PaymentMethod',
										   'BOOKING_TICKET_TotalAmt',
										   'BOOKING_TICKET_Remark',
										   'BOOKING_TICKET_CreatedByName',
										   'BOOKING_TICKET_CrtDt',
										   'BOOKING_TICKET_ExpDt')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TICKET'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
				(
					RowID,
					CrtTimestamp,
					AgentCodeIn,
					RefTable,
					RefRID,
					RecSource,
					ActivityType,
					SubType,
					Title,
					SubTitle,
					Remark,
					StartDate,
					EndDate,
					StartTimestamp,
					EndTimestamp,
					UpdDt,
					RecStatus,
					ShowStatus,
					LastUpdDt,
					RecordState
				)	
				SELECT aa.RowID AS AgentActivityRID,
					   aa.CrtTimestamp,
					   aa.AgentCodeIn,
					   aa.RefTable,
					   aa.RefRID,
					   aa.RecSource,
					   aa.ActivityType,
					   aa.SubType,
					   ctet.Title,                   
					   ctest.SubTitle, 
					   cter.Remark,
					   aa.StartDate,
					   aa.EndDate,
					   aa.StartTimestamp,
					   aa.EndTimestamp,
					   aa.UpdDt,
					   aa.RecStatus,
					   aa.ShowStatus,
					   @sNow AS LastUpdDt,
					   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TICKET'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
		END		
		IF @pProcessCode='BOOKING_RESTAURANT' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'餐廳｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_RESTAURANT_RestaurantName'
		),		
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_RESTAURANT_BookingDt' then 1
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_RestaurantName' then 2
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_RESTAURANT_BookingDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_RestaurantName' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_RESTAURANT_NoOfPpl'		
				WHERE aad.TemplateName IN ('BOOKING_RESTAURANT_BookingDt',
				                           'BOOKING_RESTAURANT_RestaurantName',
										   'BOOKING_RESTAURANT_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='RESTAURANT'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_RESTAURANT_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_Remark' then  2 
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_CreatedByName'  THEN  3
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_CrtDt'  THEN  4
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_ExpDt'  THEN  5
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_RESTAURANT_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_Remark'  THEN  N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_CreatedByName'  THEN  N'跟進同事: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_CrtDt'  THEN    N'建立日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='BOOKING_RESTAURANT_ExpDt'  THEN  N'建立日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   					 
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_RESTAURANT_RefNo',
										   'BOOKING_RESTAURANT_Remark',
										   'BOOKING_RESTAURANT_CreatedByName',
										   'BOOKING_RESTAURANT_CrtDt',
										   'BOOKING_RESTAURANT_ExpDt')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='RESTAURANT'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='RESTAURANT'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_HELICOPTER' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'直升機｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_HELICOPTER_StartLocation'
		),		
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_HELICOPTER_DepartDt' then 1
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_RouteTitle' then 2
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_HELICOPTER_DepartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_RouteTitle' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_HELICOPTER_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_HELICOPTER_DepartDt',
				                           'BOOKING_HELICOPTER_RouteTitle',
										   'BOOKING_HELICOPTER_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HELICOPTER'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_HELICOPTER_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_PaymentMethod' then  2 
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_TotalAmt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_Remark'  THEN  4
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_CreatedByName'  THEN  5
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_CrtDt'  THEN  6
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_ExpDt'  THEN  7
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_HELICOPTER_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_PaymentMethod'  THEN  N'付款方式: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_TotalAmt'  THEN  N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_Remark'  THEN    N'備註: ' + +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_CreatedByName'  THEN  N'跟進同事: '  +  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_CrtDt'  THEN    N'建立日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='BOOKING_HELICOPTER_ExpDt'  THEN  N'完成日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_HELICOPTER_RefNo',
										   'BOOKING_HELICOPTER_PaymentMethod',
										   'BOOKING_HELICOPTER_TotalAmt',
										   'BOOKING_HELICOPTER_Remark',
										   'BOOKING_HELICOPTER_CreatedByName',
										   'BOOKING_HELICOPTER_CrtDt',
										   'BOOKING_HELICOPTER_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HELICOPTER'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='HELICOPTER'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_PLANE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'機票｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_PLANE_StartLocation'
		),	
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_PLANE_TakeOffDt' then 1
					 WHEN aad.TemplateName='BOOKING_PLANE_DepartureAirportName' then 2
					 WHEN aad.TemplateName='BOOKING_PLANE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PLANE_TakeOffDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_PLANE_DepartureAirportName' then  N'出發地: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_PLANE_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_PLANE_TakeOffDt',
				                           'BOOKING_PLANE_DepartureAirportName',
										   'BOOKING_PLANE_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PLANE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_PLANE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_PLANE_ArrivalAirportName' then  2 
					 WHEN aad.TemplateName='BOOKING_PLANE_ArrivalDt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_PLANE_PaymentMethod'  THEN  4
					 WHEN aad.TemplateName='BOOKING_PLANE_TotalAmt'  THEN  5
					 WHEN aad.TemplateName='BOOKING_PLANE_Remark'  THEN  6
					 WHEN aad.TemplateName='BOOKING_PLANE_CreatedByName'  THEN  7
					 WHEN aad.TemplateName='BOOKING_PLANE_CrtDt'  THEN  8
					 WHEN aad.TemplateName='BOOKING_PLANE_ExpDt'  THEN  9
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PLANE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_ArrivalAirportName'  THEN  N'目的地: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_ArrivalDt' then  N'抵達時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_PLANE_PaymentMethod'  THEN  N'付款方式: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_TotalAmt'  THEN  N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_PLANE_Remark'  THEN    N'備註: ' + +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_CreatedByName'  THEN  N'跟進同事: '  +  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PLANE_CrtDt'  THEN    N'建立日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='BOOKING_PLANE_ExpDt'  THEN  N'完成日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_PLANE_RefNo',
										   'BOOKING_PLANE_ArrivalAirportName',
										   'BOOKING_PLANE_ArrivalDt',
										   'BOOKING_PLANE_PaymentMethod',
										   'BOOKING_PLANE_TotalAmt',
										   'BOOKING_PLANE_Remark',
										   'BOOKING_PLANE_CreatedByName',
										   'BOOKING_PLANE_CrtDt',
										   'BOOKING_PLANE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PLANE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PLANE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_FERRY' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'船票｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_FERRY_StartLocation'
		),	
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_FERRY_DepartDt' then 1
					 WHEN aad.TemplateName='BOOKING_FERRY_RouteTitle' then 2
					 WHEN aad.TemplateName='BOOKING_FERRY_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_FERRY_DepartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_FERRY_RouteTitle' then  N'出發地: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_FERRY_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_FERRY_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_FERRY_DepartDt',
				                           'BOOKING_FERRY_RouteTitle',
										   'BOOKING_FERRY_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='FERRY'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_FERRY_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_FERRY_PaymentMethod' then  2 
					 WHEN aad.TemplateName='BOOKING_FERRY_TotalAmt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_FERRY_Remark'  THEN  4
					 WHEN aad.TemplateName='BOOKING_FERRY_CreatedByName'  THEN  5
					 WHEN aad.TemplateName='BOOKING_FERRY_CrtDt'  THEN  6
					 WHEN aad.TemplateName='BOOKING_FERRY_ExpDt'  THEN  7
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_FERRY_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_FERRY_PaymentMethod'  THEN  N'付款方式: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_FERRY_TotalAmt' then  N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_FERRY_Remark'  THEN  N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_FERRY_CreatedByName'  THEN  N'跟進同事: '  +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_FERRY_CrtDt'  THEN    N'建立日期: ' +FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_FERRY_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_FERRY_RefNo',
										   'BOOKING_FERRY_PaymentMethod',
										   'BOOKING_FERRY_TotalAmt',
										   'BOOKING_FERRY_Remark',
										   'BOOKING_FERRY_CreatedByName',
										   'BOOKING_FERRY_CrtDt',
										   'BOOKING_FERRY_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='FERRY'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE  aa.ActivityType='BOOKING' AND  aa.SubType='FERRY'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_PRIVATEPLANE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'私人飛機｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_PRIVATEPLANE_StartLocation'
		),	
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_TakeOffDt' then 1
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_DepartureAirportName' then 2
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_TakeOffDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_DepartureAirportName' then  N'出發地: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_PRIVATEPLANE_ConfirmPassengerNo'		
				WHERE aad.TemplateName IN ('BOOKING_PRIVATEPLANE_TakeOffDt',
				                           'BOOKING_PRIVATEPLANE_DepartureAirportName',
										   'BOOKING_PRIVATEPLANE_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PRIVATEPLANE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ArrivalAirportName' then  2 
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ArrivalDt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_PaymentMethod'  THEN  4
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_TotalAmt'  THEN  5
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_Remark'  THEN  6
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_CreatedByName'  THEN  7
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_CrtDt'  THEN  8
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ExpDt'  THEN  9
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ArrivalAirportName'  THEN  N'目的地: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ArrivalDt' then  N'抵達時間: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm' )
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_PaymentMethod'  THEN  N'付款方式: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_TotalAmt'  THEN  N'總價錢: '  +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_Remark'  THEN    N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_CreatedByName'  THEN  N'跟進同事: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_CrtDt'  THEN    N'建立日期: ' +FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_PRIVATEPLANE_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_PRIVATEPLANE_RefNo',
										   'BOOKING_PRIVATEPLANE_ArrivalAirportName',
										   'BOOKING_PRIVATEPLANE_ArrivalDt',
										   'BOOKING_PRIVATEPLANE_PaymentMethod',
										   'BOOKING_PRIVATEPLANE_TotalAmt',
										   'BOOKING_PRIVATEPLANE_Remark',
										   'BOOKING_PRIVATEPLANE_CreatedByName',
										   'BOOKING_PRIVATEPLANE_CrtDt',
										   'BOOKING_PRIVATEPLANE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PRIVATEPLANE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE  aa.ActivityType='BOOKING' AND  aa.SubType='PRIVATEPLANE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_LEADINGSERVICE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'警察開路｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_LEADINGSERVICE_Region'
		),	 
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_StartDt' then 1
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_StartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_Coordinator' then  N'客人: ' + aad.RecString + N' 警察數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_LEADINGSERVICE_NoofPolice'		
				WHERE aad.TemplateName IN ('BOOKING_LEADINGSERVICE_StartDt',
										   'BOOKING_LEADINGSERVICE_Coordinator')	
			UNION all 
			SELECT DISTINCT aad.AgentActivityRID,	
					2 AS  SeqNo,
				  REPLACE((N'內容: 警察開路'+'\n'), '\n', CHAR(10)) AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='LEADINGSERVICE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_User' then  2 
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_PaymentMethod'  THEN  3
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_TotalAmt'  THEN  4
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_Remark'  THEN  5
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_CreatedByName'  THEN  6
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_CrtDt'  THEN  7
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_ExpDt'  THEN  8
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_User'  THEN  N'領取人: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_PaymentMethod'  THEN  N'付款方式: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_TotalAmt'  THEN  N'總價錢: '  +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_Remark'  THEN    N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_CreatedByName'  THEN  N'跟進同事: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_CrtDt'  THEN    N'建立日期: ' +FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_LEADINGSERVICE_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_LEADINGSERVICE_RefNo',
										   'BOOKING_LEADINGSERVICE_User',
										   'BOOKING_LEADINGSERVICE_PaymentMethod',
										   'BOOKING_LEADINGSERVICE_TotalAmt',
										   'BOOKING_LEADINGSERVICE_Remark',
										   'BOOKING_LEADINGSERVICE_CreatedByName',
										   'BOOKING_LEADINGSERVICE_CrtDt',
										   'BOOKING_LEADINGSERVICE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='LEADINGSERVICE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE  aa.ActivityType='BOOKING' AND aa.SubType='LEADINGSERVICE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
			
		END
		IF @pProcessCode='BOOKING_CHECKINSERVICE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'流動登機｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_CHECKINSERVICE_StartLocation'
		),	 
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_DepartDt' then 1
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_DepartAirport' then 2
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_DepartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_DepartAirport' then  N'出發機場: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_CHECKINSERVICE_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_CHECKINSERVICE_DepartDt',
										   'BOOKING_CHECKINSERVICE_DepartAirport',
										   'BOOKING_CHECKINSERVICE_Coordinator')				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='CHECKINSERVICE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_FlightNo' then  2 
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_User'  THEN  3
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ArrivalAirport'  THEN  4
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ArrivalDt'  THEN  5
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_PaymentMethod'  THEN  6
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_TotalAmt'  THEN  7
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_Remark'  THEN  8
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_CreatedByName'  THEN  9
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_CrtDt'  THEN  10
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ExpDt'  THEN  11
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_FlightNo'  THEN  N'航班: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_User'  THEN  N'領取人: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ArrivalAirport'  THEN  N'目的地: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ArrivalDt'  THEN    N'抵達時間: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')   	
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_PaymentMethod'  THEN  N'付款方式: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_TotalAmt'  THEN    N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_Remark'  THEN  N'備註: '  + aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_CreatedByName'  THEN  N'跟進同事: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_CrtDt'  THEN  N'建立日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_CHECKINSERVICE_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_CHECKINSERVICE_RefNo',
										   'BOOKING_CHECKINSERVICE_FlightNo',
										   'BOOKING_CHECKINSERVICE_User',
										   'BOOKING_CHECKINSERVICE_ArrivalAirport',
										   'BOOKING_CHECKINSERVICE_ArrivalDt',
										   'BOOKING_CHECKINSERVICE_PaymentMethod',
										   'BOOKING_CHECKINSERVICE_TotalAmt',
										   'BOOKING_CHECKINSERVICE_Remark',
										   'BOOKING_CHECKINSERVICE_CreatedByName',
										   'BOOKING_CHECKINSERVICE_CrtDt',
										   'BOOKING_CHECKINSERVICE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='CHECKINSERVICE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='CHECKINSERVICE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
			

		END
		IF @pProcessCode='BOOKING_PICKUPSERVICE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'機場貴賓服務｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_PICKUPSERVICE_StartLocation'
		),	 
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_DepartDt' then 1
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_DepartAirport' then 2
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_DepartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_DepartAirport' then  N'出發地: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_PICKUPSERVICE_Quantity'		
				WHERE aad.TemplateName IN ('BOOKING_PICKUPSERVICE_DepartDt',
										   'BOOKING_PICKUPSERVICE_DepartAirport',
										   'BOOKING_PICKUPSERVICE_Coordinator')				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PICKUPSERVICE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ArrivalAirport' then  2 
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ArrivalDt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_PaymentMethod'  THEN  4
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_TotalAmt'  THEN  5
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_Remark'  THEN  6
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_CreatedByName'  THEN  7
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_CrtDt'  THEN  8
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ExpDt'  THEN  9
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ArrivalAirport'  THEN  N'目的地: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ArrivalDt'  THEN    N'抵達時間: ' +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')   	
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_PaymentMethod'  THEN  N'付款方式: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_TotalAmt'  THEN    N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_Remark'  THEN  N'備註: '  + aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_CreatedByName'  THEN  N'跟進同事: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_CrtDt'  THEN  N'建立日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_PICKUPSERVICE_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_PICKUPSERVICE_RefNo',
										   'BOOKING_PICKUPSERVICE_ArrivalAirport',
										   'BOOKING_PICKUPSERVICE_ArrivalDt',
										   'BOOKING_PICKUPSERVICE_PaymentMethod',
										   'BOOKING_PICKUPSERVICE_TotalAmt',
										   'BOOKING_PICKUPSERVICE_Remark',
										   'BOOKING_PICKUPSERVICE_CreatedByName',
										   'BOOKING_PICKUPSERVICE_CrtDt',
										   'BOOKING_PICKUPSERVICE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PICKUPSERVICE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='PICKUPSERVICE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='BOOKING_TOURGUIDE' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'導遊｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='BOOKING_TOURGUIDE_Region'
		),
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_TOURGUIDE_StartDt' then 1
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Lang' then 2
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TOURGUIDE_StartDt' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Lang' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Coordinator' then  N'客人: ' + aad.RecString + N' 時數: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_TOURGUIDE_Period'		
				WHERE aad.TemplateName IN ('BOOKING_TOURGUIDE_StartDt',
										   'BOOKING_TOURGUIDE_Lang',
										   'BOOKING_TOURGUIDE_Coordinator')				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TOURGUIDE'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_TOURGUIDE_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_User' then  2 
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_PaymentMethod'  THEN  3
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_TotalAmt'  THEN  4
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Remark'  THEN  5
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_CreatedByName'  THEN  6
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_CrtDt'  THEN  7
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_ExpDt'  THEN  8
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TOURGUIDE_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_User'  THEN    N'領取人: ' +   aad.RecString	
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_PaymentMethod'  THEN  N'付款方式: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_TotalAmt'  THEN    N'總價錢: ' +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_Remark'  THEN  N'備註: '  + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_CreatedByName'  THEN  N'跟進同事: '  +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_CrtDt'  THEN  N'建立日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 WHEN aad.TemplateName='BOOKING_TOURGUIDE_ExpDt'  THEN  N'完成日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   	
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'BOOKING_TOURGUIDE_RefNo',
										   'BOOKING_TOURGUIDE_User',
										   'BOOKING_TOURGUIDE_PaymentMethod',
										   'BOOKING_TOURGUIDE_TotalAmt',
										   'BOOKING_TOURGUIDE_Remark',
										   'BOOKING_TOURGUIDE_CreatedByName',
										   'BOOKING_TOURGUIDE_CrtDt',
										   'BOOKING_TOURGUIDE_ExpDt'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TOURGUIDE'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TOURGUIDE'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='CONTACT_MEETUP' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'約會/接觸｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='CONTACT_MEETUP_DeptName'
		),	 
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='CONTACT_MEETUP_StartDT' then 1
					 WHEN aad.TemplateName='CONTACT_MEETUP_ContactTypeName' then 2
					 WHEN aad.TemplateName='CONTACT_MEETUP_ParticipantName' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_MEETUP_StartDT' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_MEETUP_ContactTypeName' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_ParticipantName' then  N'客人: ' + aad.RecString 
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('CONTACT_MEETUP_StartDT',
										   'CONTACT_MEETUP_ContactTypeName',
										   'CONTACT_MEETUP_ParticipantName')				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MEETUP'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='CONTACT_MEETUP_RefNo' then  1
					 WHEN aad.TemplateName='CONTACT_MEETUP_ContactTypeName' then  2 
					 WHEN aad.TemplateName='CONTACT_MEETUP_Location'  THEN  3
					 WHEN aad.TemplateName='CONTACT_MEETUP_DeptName'  THEN  4
					 WHEN aad.TemplateName='CONTACT_MEETUP_Category'  THEN  5
					 WHEN aad.TemplateName='CONTACT_MEETUP_Reason'  THEN  6
					 WHEN aad.TemplateName='CONTACT_MEETUP_Purpose'  THEN  7
					 WHEN aad.TemplateName='CONTACT_MEETUP_StartDT'  THEN  8
					 WHEN aad.TemplateName='CONTACT_MEETUP_EndDT'  THEN  9
					 WHEN aad.TemplateName='CONTACT_MEETUP_wApproverName'  THEN  10
					 WHEN aad.TemplateName='CONTACT_MEETUP_REGION'  THEN  11
					 WHEN aad.TemplateName='CONTACT_MEETUP_ExpAmount'  THEN  12
					 WHEN aad.TemplateName='CONTACT_MEETUP_Remark'  THEN  13
					 WHEN aad.TemplateName='CONTACT_MEETUP_AssistantDt'  THEN  14
					 WHEN aad.TemplateName='CONTACT_MEETUP_ApproverDt'  THEN  15
					 WHEN aad.TemplateName='CONTACT_MEETUP_StaffName'  THEN  16
					 WHEN aad.TemplateName='CONTACT_MEETUP_ParticipantName'  THEN  17
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_MEETUP_RefNo' then  N'編號: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_ContactTypeName'  THEN    N'主題: ' +   aad.RecString	
					 WHEN aad.TemplateName='CONTACT_MEETUP_Location'  THEN  N'地點: '  +aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_DeptName'  THEN    N'部門: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_MEETUP_Category'  THEN  N'類別: '  + aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_Reason'  THEN  N'應酬原因: '  +aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_Purpose'  THEN  N'效益: '  + aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_StartDT'  THEN  N'開始時間: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_MEETUP_EndDT'  THEN    N'結束時間: ' +   FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_MEETUP_wApproverName'  THEN  N'批准經理: '  +aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_REGION'  THEN    N'地區: ' +aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_ExpAmount'  THEN  N'花費金額: '  +FORMAT(aad.RecNumeric,'0.##')   
					 WHEN aad.TemplateName='CONTACT_MEETUP_Remark'  THEN  N'備註: '  +aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_AssistantDt'  THEN  N'助理交報告日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')   	
					 WHEN aad.TemplateName='CONTACT_MEETUP_ApproverDt'  THEN  N'經理交報告日期: '  + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					  WHEN aad.TemplateName='CONTACT_MEETUP_StaffName'  THEN  N'參與員工: '  + aad.RecString
					 WHEN aad.TemplateName='CONTACT_MEETUP_ParticipantName'  THEN  N'參與者: '  +aad.RecString
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'CONTACT_MEETUP_RefNo',
										   'CONTACT_MEETUP_ContactTypeName',
										   'CONTACT_MEETUP_Location',
										   'CONTACT_MEETUP_DeptName',
										   'CONTACT_MEETUP_Category',
										   'CONTACT_MEETUP_Reason',
										   'CONTACT_MEETUP_Purpose',
										   'CONTACT_MEETUP_StartDT',
										   'CONTACT_MEETUP_EndDT',
										   'CONTACT_MEETUP_wApproverName',
										   'CONTACT_MEETUP_REGION',
										   'CONTACT_MEETUP_ExpAmount',
										   'CONTACT_MEETUP_Remark',
										   'CONTACT_MEETUP_AssistantDt',
										   'CONTACT_MEETUP_ApproverDt',
										   'CONTACT_MEETUP_StaffName',
										   'CONTACT_MEETUP_ParticipantName'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MEETUP'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			WHERE aa.ActivityType='CONTACT' AND  aa.SubType='MEETUP'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate

		END
		IF @pProcessCode='CONTACT_OTHER' 
		BEGIN
		
		;WITH cteTitle AS (
			SELECT aad.AgentActivityRID,
				   N'接觸｜'+aad.RecString AS Title
			FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad							
				WHERE aad.TemplateName ='CONTACT_OTHER_DeptCName'
		),	 
		cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='CONTACT_OTHER_AgentName' then 1
					 WHEN aad.TemplateName='CONTACT_OTHER_RecDate' then 2
					 WHEN aad.TemplateName='CONTACT_OTHER_FollowerList' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_OTHER_AgentName' then  N'戶口名稱: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_OTHER_RecDate' then  N'聯絡日期: ' +FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_OTHER_FollowerList' then  N'跟進人: ' + aad.RecString 
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('CONTACT_OTHER_AgentName',
										   'CONTACT_OTHER_RecDate',
										   'CONTACT_OTHER_FollowerList')				
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='OTHER'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='CONTACT_OTHER_AgentName' then  1
					 WHEN aad.TemplateName='CONTACT_OTHER_RecDate' then  2 
					 WHEN aad.TemplateName='CONTACT_OTHER_FollowerList'  THEN  3
					 WHEN aad.TemplateName='CONTACT_OTHER_LocationName'  THEN  4
					 WHEN aad.TemplateName='CONTACT_OTHER_UserCName'  THEN  5
					 WHEN aad.TemplateName='CONTACT_OTHER_DeptCName'  THEN  6
				
					 END SeqNo,
				CASE WHEN aad.TemplateName='CONTACT_OTHER_AgentName' then  N'戶口名稱: ' +  aad.RecString
					 WHEN aad.TemplateName='CONTACT_OTHER_RecDate'  THEN    N'主題: ' +   FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm') 
					 WHEN aad.TemplateName='CONTACT_OTHER_FollowerList'  THEN  N'跟進人: '  +aad.RecString
					 WHEN aad.TemplateName='CONTACT_OTHER_LocationName'  THEN    N'地點: ' + aad.RecString 
					 WHEN aad.TemplateName='CONTACT_OTHER_UserCName'  THEN  N'接觸員工名: '  + aad.RecString
					 WHEN aad.TemplateName='CONTACT_OTHER_DeptCName'  THEN  N'接觸部門: '  +aad.RecString
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN (
										   'CONTACT_OTHER_AgentName',
										   'CONTACT_OTHER_RecDate',
										   'CONTACT_OTHER_FollowerList',
										   'CONTACT_OTHER_LocationName',
										   'CONTACT_OTHER_UserCName',
										   'CONTACT_OTHER_DeptCName'
										   )
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='CONTACT' AND  aa.SubType='OTHER'
				GROUP BY ctestd.AgentActivityRID
			)
			INSERT INTO #tmpAgentActivity
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RefTable,
			    RefRID,
			    RecSource,
			    ActivityType,
			    SubType,
			    Title,
			    SubTitle,
			    Remark,
			    StartDate,
			    EndDate,
			    StartTimestamp,
			    EndTimestamp,
			    UpdDt,
			    RecStatus,
			    ShowStatus,
			    LastUpdDt,
			    RecordState
			)	
			SELECT aa.RowID AS AgentActivityRID,
				   aa.CrtTimestamp,
                   aa.AgentCodeIn,
                   aa.RefTable,
                   aa.RefRID,
                   aa.RecSource,
                   aa.ActivityType,
                   aa.SubType,
                   ctet.Title,                   
				   ctest.SubTitle, 
				   cter.Remark,
                   aa.StartDate,
                   aa.EndDate,
                   aa.StartTimestamp,
                   aa.EndTimestamp,
                   aa.UpdDt,
                   aa.RecStatus,
                   aa.ShowStatus,
                   @sNow AS LastUpdDt,
				   'U' AS RecordState	
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteTitle ctet ON aa.RowID=ctet.AgentActivityRID
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID		
			WHERE aa.ActivityType='CONTACT' AND  aa.SubType='OTHER'
			AND aa.StartDate>= @pStartDate AND aa.EndDate<@pEndDate
		END
		/*
		IF @pProcessCode='BOOKING_TICKET' 
		BEGIN
		
		;WITH cteSubTitleDtl AS(
				SELECT aad.AgentActivityRID,	
				CASE WHEN aad.TemplateName='BOOKING_TICKET_ShowDateTime' then 1
					 WHEN aad.TemplateName='BOOKING_TICKET_ShowName' then 2
					 WHEN aad.TemplateName='BOOKING_TICKET_Coordinator' then 3
					 END AS SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_ShowDateTime' then  N'時間: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd HH:mm')  
					 WHEN aad.TemplateName='BOOKING_TICKET_ShowName' then  N'內容: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_Coordinator' then  N'客人: ' + aad.RecString + N' 數量: '+ CAST (FLOOR(aadQuantity.RecNumeric)  AS NVARCHAR(10))
					 END Title
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad				
				LEFT JOIN SUNERP_Warehouse.dbo.AgentActivityDtl  aadQuantity ON aad.AgentActivityRID=aadQuantity.AgentActivityRID AND aadQuantity.TemplateName='BOOKING_TICKET_TotalQuantity'		
				WHERE aad.TemplateName IN ('BOOKING_TICKET_ShowDateTime',
				                           'BOOKING_TICKET_ShowName',
										   'BOOKING_TICKET_Coordinator')		
			),
			cteSubTitle AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS SubTitle		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteSubTitleDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TICKET'
				GROUP BY ctestd.AgentActivityRID
			),
			cteRemarkDtl AS (
				SELECT aad.AgentActivityRID,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_RefNo' then  1
					 WHEN aad.TemplateName='BOOKING_TICKET_PaymentMethod' then  2 
					 WHEN aad.TemplateName='BOOKING_TICKET_TotalAmt'  THEN  3
					 WHEN aad.TemplateName='BOOKING_TICKET_Remark'  THEN  4
					 WHEN aad.TemplateName='BOOKING_TICKET_CreatedByName'  THEN  5
					 WHEN aad.TemplateName='BOOKING_TICKET_CrtDt'  THEN  6
					 WHEN aad.TemplateName='BOOKING_TICKET_ExpDt'  THEN  7
					 END SeqNo,
				CASE WHEN aad.TemplateName='BOOKING_TICKET_RefNo' then  N'跟進編號: ' +  aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_PaymentMethod' then  N'付款方式: ' + aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_TotalAmt'  THEN  N'總價錢: ' + FORMAT(aad.RecNumeric,'0.##')
					 WHEN aad.TemplateName='BOOKING_TICKET_Remark'  THEN  N'備註: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_CreatedByName'  THEN  N'跟進同事: ' +aad.RecString
					 WHEN aad.TemplateName='BOOKING_TICKET_CrtDt'  THEN    N'建立日期: ' + FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')  
					 WHEN aad.TemplateName='BOOKING_TICKET_ExpDt'  THEN  N'建立日期: '  +  FORMAT(aad.RecTimestamp, 'yyyy-MM-dd')   					 
					 END Title			
				FROM  SUNERP_Warehouse.dbo.AgentActivityDtl  aad	
				WHERE aad.TemplateName IN ('BOOKING_TICKET_RefNo',
										   'BOOKING_TICKET_PaymentMethod',
										   'BOOKING_TICKET_TotalAmt',
										   'BOOKING_TICKET_Remark',
										   'BOOKING_TICKET_CreatedByName',
										   'BOOKING_TICKET_CrtDt',
										   'BOOKING_TICKET_ExpDt')
			),
		  cteRemark AS (
				SELECT ctestd.AgentActivityRID ,STRING_AGG(ctestd.Title,CHAR(10)) WITHIN GROUP (ORDER by SeqNo) AS Remark		
				FROM  SUNERP_Warehouse.dbo.AgentActivity aa
				INNER JOIN cteRemarkDtl  ctestd ON aa.RowID=ctestd.AgentActivityRID
				WHERE aa.ActivityType='BOOKING' AND  aa.SubType='TICKET'
				GROUP BY ctestd.AgentActivityRID
			)
			SELECT aa.RowID AS AgentActivityRID,ctest.SubTitle ,cter.Remark 
			FROM SUNERP_Warehouse.dbo.AgentActivity aa
			INNER JOIN cteRemark cter ON aa.RowID=cter.AgentActivityRID
			INNER JOIN cteSubTitle ctest ON aa.RowID=ctest.AgentActivityRID
			
		END


			SELECT * FROM SUNERP_Warehouse.dbo.AgentActivity  
		WHERE RowID='10225'
		ORDER BY LastUpdDt DESC


		SELECT * FROM SUNERP_Warehouse.dbo.AgentActivityDtl 
		WHERE AgentActivityRID='10225' 


	    DECLARE @pErrCode INT,
		        @pErrMsg NVARCHAR(200);
		EXEC spa.SetProcessAgentActivityDtl @pRefRowID = 10000000001000,               -- bigint
		                                    @pProcessCode = 'COMPLAINT_ADVICE',           -- varchar(50)
		                                    @pErrCode = @pErrCode OUTPUT, -- int
		                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


							
		
		
		*/

	
	SET @sAgentActivityJson = (
				SELECT 
					RowID,
				    CrtTimestamp,
				    AgentCodeIn,
				    RefTable,
				    RefRID,
				    RecSource,
				    ActivityType,
				    SubType,
				    Title,
				    REPLACE(ISNULL(SubTitle,''), '\n', CHAR(10)) AS SubTitle,
				    REPLACE(ISNULL(Remark,''), '\n', CHAR(10)) AS Remark,
				    StartDate,
				    EndDate,
				    StartTimestamp,
				    EndTimestamp,
				    UpdDt,
				    RecStatus,
				    ShowStatus,
					LastUpdDt,
				    RecordState
				FROM #tmpAgentActivity AS taa
				FOR JSON PATH
				)

		
			EXEC SUNERP_Warehouse.spa.SetAgentActivity @pBaseJson = N'',             -- nvarchar(max)
			                                           @pJson = @sAgentActivityJson,                 -- nvarchar(max)
			                                           @pMainCompNo = 99,             -- int
			                                           @pIsReturnRID = 'N',           -- char(1)
			                                           @pErrCode = @pErrCode OUTPUT, -- int
			                                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
END
GO
