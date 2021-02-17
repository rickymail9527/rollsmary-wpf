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
	   AgentCodeIn					VARCHAR(14),
	   TeamAgentCodeIn			    VARCHAR(14),
	   AgentType				    VARCHAR(15),
	   AgentCode_Display			NVARCHAR(30),
	   AgentCode                   NVARCHAR(20),
	   AgentCode_old               NVARCHAR(20),
	   AgentLevel                  INT,
	   AccountType                 VARCHAR(10),
	   CName                       NVARCHAR(50),
	   EName                       NVARCHAR(50),
	   PokerNickName               NVARCHAR(40),
	   Sex                         CHAR(1),
	   IDType                      VARCHAR(50),
	   IDNo                        VARCHAR(50),
	   BirthDate                   DATE,
	   CreateDate                  DATETIME2(7),
	   UpdDt                       DATETIME2(7),
	   DialCode                    VARCHAR(5),
	   Tel                         VARCHAR(20),
	   Location                    VARCHAR(50),
	   Lang1                       VARCHAR(15),
	   IsActivatePoker             CHAR(1),
	   Photo						VARCHAR(30)
    );
	
	--select * from @Result 
	--return;
	Declare @sCurYearMth varchar(6) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
								      RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)
	
    ;WITH cteTeamAgentIn AS(
		          SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn FROM RollsMary.dbo.mAgentLevel mal
	              INNER JOIN RollsMary.dbo.mAgent ma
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
			     AgentCodeIn,
			     TeamAgentCodeIn,
			     AgentType,
			     AgentCode_Display,
			     AgentCode,
			     AgentCode_old,
			     AgentLevel,
			     AccountType,
			     CName,
			     EName,
			     PokerNickName,
			     Sex,
			     IDType,
			     IDNo,
			     BirthDate,
			     CreateDate,
			     UpdDt,
			     DialCode,
			     Tel,
			     Location,
			     Lang1,
			     IsActivatePoker,
				 Photo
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
	    ,ISNULL( (SELECT item FROM RollsMary.dbo.fnSplit(ae.Tel,'-') WHERE RowId=1),'') AS wDialCode                    
	    ,ISNULL(( SELECT  item FROM RollsMary.dbo.fnSplitN(ae.Tel,'-') WHERE RowId=2),'') AS wTel                         
	    ,ISNULL(m.wLocation ,'') AS  wLocation
		,ISNULL(ma.wLang1,ae.PreferLang) AS    wLang1    
	    ,ISNULL(ae.IsActivatePoker,'N')  AS wIsActivatePoker          
	    ,'' AS wPhoto                
	FROM SUNERP.dbo.PokerAgent ae  
	LEFT JOIN RollsMary.dbo.mAgent ma  WITH (NOLOCK) ON ae.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN cteTeamAgentIn ctai WITH (NOLOCK) ON ma.wAgentCodeIn = ctai.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.eUsrSMSTel eust WITH (NOLOCK) ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wStatus <> 'T'
	LEFT JOIN RollsMary.dbo.mCompany m WITH (NOLOCK) ON m.wCompNo = ma.wCompNo
	WHERE 	(CASE WHEN ISNULL(ae.AgentCodeIn,'') = '' THEN ae.RowID ELSE ae.AgentCodeIn END) = @pAgentCodeIn	


	SELECT	AgentCodeIn,
            TeamAgentCodeIn,
            AgentType,
            AgentCode_Display,
            AgentCode,
            AgentCode_old,
            AgentLevel,
            AccountType,
            CName,
            EName,
            PokerNickName,
            Sex,
            IDType,
            IDNo,
            BirthDate,
            CreateDate,
            UpdDt,
            DialCode,
            Tel,
            Location,
            Lang1,
            IsActivatePoker,
			Photo from @Result
END

GO
