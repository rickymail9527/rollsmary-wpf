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
	   wIsActivatePoker             CHAR(1)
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
 
	SELECT 
		 ma.wAgentCodeIn
		,ctai.wLvlAgentCodeIn AS wTeamAgentCode
		,ma.wAgentType
		,ma.wAgentCode_Display
	    ,ma.wAgentCode                  
	    ,ma.wAgentCode_old               
	    ,ma.wAgentLevel                  
	    ,ma.wAccountType                 
	    ,ma.wCName                      
	    ,ma.wEName                      
	    ,ISNULL(ae.PokerNickName,'') AS wPokerNickName        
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
	    ,ISNULL(ae.IsActivatePoker,'N')  AS wIsActivatePoker          
	    ,'' AS wPhoto                
	FROM dbo.mAgent ma 
	LEFT JOIN cteTeamAgentIn ctai WITH (NOLOCK) ON ma.wAgentCodeIn = ctai.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.PokerAgent ae WITH (NOLOCK) ON ae.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN dbo.eUsrSMSTel eust WITH (NOLOCK) ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_TEL'
	LEFT JOIN mCompany m WITH (NOLOCK) ON m.wCompNo = ma.wCompNo
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	AND ma.wStatus ='A' 
END

GO
