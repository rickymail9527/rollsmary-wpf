SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[POKER_GetAgentProfile]
(
	/*
		SUN POKER GetAgentProfile

		exec [apiGet].[SUNPOKER_GetAgentProfile] '1000010180'
	*/

	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
	declare @Result TABLE  (
	   wAgentCodeIn					VARCHAR(14),
	   wTeamAgentCodeIn			    VARCHAR(14),
	   wAgentType				    VARCHAR(15),
	   wAgentCode_Display			NVARCHAR(30),
	   wAgentCode                   NVARCHAR(20),
	   wAgentCode_old               NVARCHAR(20),
	   wAgentLevel                  INT,
	   wAccountType                 VARCHAR(10),
	   wCName                       NVARCHAR(50),
	   wEName                       NVARCHAR(50),
	   wPokerNickName               NVARCHAR(40),
	   wSex                         CHAR(1),
	   wIDType                      VARCHAR(50),
	   wIDNo                        VARCHAR(50),
	   wBirthDate                   DATE,
	   wCreateDate                  DATETIME2(7),
	   wUpdDt                       DATETIME2(7),
	   wDialCode                    VARCHAR(5),
	   wTel                         VARCHAR(20),
	   wLocation                    VARCHAR(50),
	   wLang1                       VARCHAR(15),
	   wIsActivatePoker             CHAR(1),
	   wPhoto						VARCHAR(30)
    );
	
	--select * from @Result 
	--return;
	Declare @sCurYearMth varchar(6) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
								      RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)

	;WITH cteTeamAgentIn AS(
		          SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn FROM dbo.mAgentLevel mal
	              INNER JOIN dbo.mAgent ma
	              ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	              WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = ''
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
				  AND mal.wAgentLevel=3
			 )
	INSERT INTO @Result
	(
	    wAgentCodeIn,
	    wTeamAgentCodeIn,
	    wAgentType,
	    wAgentCode_Display,
	    wAgentCode,
	    wAgentCode_old,
	    wAgentLevel,
	    wAccountType,
	    wCName,
	    wEName,
	    wPokerNickName,
	    wSex,
	    wIDType,
	    wIDNo,
	    wBirthDate,
	    wCreateDate,
	    wUpdDt,
	    wDialCode,
	    wTel,
	    wLocation,
	    wLang1,
	    wIsActivatePoker,
	    wPhoto
	)
	SELECT 
		 ma.wAgentCodeIn
		--,ctai.wLvlAgentCodeIn AS wTeamAgentCode
		,'' AS wTeamAgentCode
		,ma.wAgentType
		,ma.wAgentCode_Display
	    ,ma.wAgentCode                  
	    ,ma.wAgentCode_old               
	    ,ma.wAgentLevel                  
	    ,ma.wAccountType                 
	    ,ma.wCName                      
	    ,ma.wEName                      
	    ,pa.PokerNickName AS wPokerNickName   
	    ,ma.wSex                         
	    ,ma.wIDType                     
	    ,ma.wIDNo                        
	    ,ma.wBirthDate                   
	    ,ma.wCreateDate
		,ma.wUpdDt                
	    ,eust.wDialCode                    
	    ,eust.wTel                         
	    ,m.wLocation  
		,ma.wLang1                  
	    ,pa.IsActivatePoker AS wIsActivatePoker            
	    ,'' AS wPhoto                
	FROM dbo.mAgent ma 
	LEFT JOIN cteTeamAgentIn ctai WITH (NOLOCK) ON ma.wAgentCodeIn = ctai.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.PokerAgent AS pa WITH (NOLOCK) ON pa.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN dbo.eUsrSMSTel eust WITH (NOLOCK) ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wStatus <> 'T'
	LEFT JOIN mCompany m WITH (NOLOCK) ON m.wCompNo = ma.wCompNo
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	AND ma.wStatus ='A' 
	
    ;WITH cteTeamAgentIn AS(
		          SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn FROM dbo.mAgentLevel mal
	              INNER JOIN dbo.mAgent ma
	              ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	              WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = ''
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
				  AND mal.wAgentLevel=3
			 )
			 INSERT INTO @Result
			 (
			     wAgentCodeIn,
			     wTeamAgentCodeIn,
			     wAgentType,
			     wAgentCode_Display,
			     wAgentCode,
			     wAgentCode_old,
			     wAgentLevel,
			     wAccountType,
			     wCName,
			     wEName,
			     wPokerNickName,
			     wSex,
			     wIDType,
			     wIDNo,
			     wBirthDate,
			     wCreateDate,
			     wUpdDt,
			     wDialCode,
			     wTel,
			     wLocation,
			     wLang1,
			     wIsActivatePoker,
				 wPhoto
			 )		
	SELECT TOP 1 
		CASE WHEN ISNULL(ae.AgentCodeIn,'')='' THEN CAST(ae.RowID AS VARCHAR(14)) ELSE ae.AgentCodeIn END AS wAgentCodeIn
		,ISNULL(ctai.wLvlAgentCodeIn,'') AS wTeamAgentCode
		,ISNULL(ma.wAgentType,'') AS wAgentType
		,ISNULL(ma.wAgentCode_Display,'') AS wAgentCode_Display
	    ,ISNULL(ma.wAgentCode,'')   AS    wAgentCode 
	    ,ISNULL(ma.wAgentCode_old,'') AS   wAgentCode_old
	    ,ISNULL(ma.wAgentLevel,4) AS   wAgentLevel      
	    ,ISNULL(ma.wAccountType,'')  AS     wAccountType    
	    ,ISNULL(ma.wCName,'')  AS    wCName
	    ,ISNULL(ma.wEName,'') AS    wEName
	    ,ISNULL(ae.PokerNickName,'') AS wPokerNickName        
	    ,ISNULL(ma.wSex   ,'') AS                wSex       
	    ,ISNULL(ma.wIDType,'') AS wIDType           
	    ,ISNULL(ma.wIDNo,'') as  wIDNo            
	    ,ae.BirthDate AS wBirthDate                   
	    ,ISNULL(ma.wCreateDate,'') AS wCreateDate
		,ae.UpdDT AS wUpdDt                
	    ,ISNULL( (SELECT item FROM dbo.fnSplit(ae.Tel,'-') WHERE RowId=1),'') AS wDialCode                    
	    ,ISNULL(( SELECT  item FROM dbo.fnSplitN(ae.Tel,'-') WHERE RowId=2),'') AS wTel                         
	    ,ISNULL(m.wLocation ,'') AS  wLocation
		,ISNULL(ma.wLang1,ae.PreferLang) AS    wLang1    
	    ,ISNULL(ae.IsActivatePoker,'N')  AS wIsActivatePoker          
	    ,'' AS wPhoto                
	FROM SUNERP.dbo.PokerAgent ae  
	LEFT JOIN dbo.mAgent ma  WITH (NOLOCK) ON ae.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN cteTeamAgentIn ctai WITH (NOLOCK) ON ma.wAgentCodeIn = ctai.wAgentCodeIn
	LEFT JOIN dbo.eUsrSMSTel eust WITH (NOLOCK) ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wStatus <> 'T'
	LEFT JOIN mCompany m WITH (NOLOCK) ON m.wCompNo = ma.wCompNo
	WHERE 	(CASE WHEN ISNULL(ae.AgentCodeIn,'') = '' THEN ae.RowID ELSE ae.AgentCodeIn END) = @pAgentCodeIn	

	SELECT	wAgentCodeIn,
            wTeamAgentCodeIn,
            wAgentType,
            wAgentCode_Display,
            wAgentCode,
            wAgentCode_old,
            wAgentLevel,
            wAccountType,
            wCName,
            wEName,
            wPokerNickName,
            wSex,
            wIDType,
            wIDNo,
            wBirthDate,
            wCreateDate,
            wUpdDt,
            wDialCode,
            wTel,
            wLocation,
            wLang1,
            wIsActivatePoker from @Result
END

GO
