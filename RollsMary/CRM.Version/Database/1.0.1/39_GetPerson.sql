ALTER PROCEDURE [spq].[GetPerson]  -- 1000018907,null,null,'A'
    (    
		@pwAgentCodeIn  varchar (14),    
		@pwCName  NVARCHAR (50),    
		@pwRole  NCHAR (10),    
		@pwStatus  char(1),    
		@pPageSize INT = 999,    
		@pPageNum INT = 1,    
		@pwLangCd Varchar(10) ='en-GB',    
		@pwIsCompanyAgentCode BIT = 0,
		@pwAgentCode Varchar(15) = ''
    )    
AS    
    BEGIN    
 -- SET NOCOUNT ON added to prevent extra result sets from    
 -- interfering with SELECT statements.    
        SET NOCOUNT ON;    
     
    -- Insert statements for procedure here    
     WITH tResult AS (      
  SELECT      
  ROW_NUMBER() OVER ( ORDER BY mp.RowID )  AS wSeqNo,    
   mp.RowID,    
  (SELECT count(*) From dbo.mPersonTravelDoc Where wPersonRID = mp.RowID) as wQuantityOfTravelDoc,    
   wIDNo=STUFF(      
   ( SELECT ', ' + CAST(wIDNo AS VARCHAR(MAX))    
    FROM dbo.mPersonTravelDoc Where wPersonRID = mp.RowID    
    FOR XML PATH('')      
   ),1,1,''    
  ),    
      mp.wAgentCodeIn,    
      -- CASE WHEN @pwLangCd = 'en-gb' THEN cstmr.wEName ELSE cstmr.wCName END AS wTitle,  
      cstmr.wAgentCode_Display AS wTitle,
      mp.wCName,    
      mp.wEName,    
      mp.wNickname,    
      mp.wRole,    
      lpps.wTitle AS wRoleName,    
      mp.wSpeakLangCd,    
      mp.wWritenLangCd,    
      mp.wGender,    
      mp.wBirthdate,    
      mp.wNationality,    
      mp.wProvince,    
      mp.wAddress,    
      mp.wTelBusiness,    
      mp.wTelHome,    
      mp.wTelOther,    
      mp.wStatus,    
   lps.wTitle AS wStatusName,    
      mp.wCrtDt,    
      mp.wCrtBy,    
      mp.wUpdDt,    
      mp.wUpdBy    
   ,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName    
   ,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName    
        FROM [CRM].[dbo].mPerson mp    
  --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID    
  inner join  [RollsMary].[dbo].[mUsr] usr on   usr.RowID=mp.wUpdBy     
  inner join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=mp.wCrtBy    
  INNER join dbo.mLookUp lps on lps.wCode = mp.wStatus AND lps.wLangCd= @pwLangCd And lps.wType = 'COMMON_STATUS'     
  INNER join dbo.mLookUp lpps on lpps.wCode = mp.wRole AND lpps.wLangCd= @pwLangCd And lpps.wType = 'PERSON_ROLE'                               
   inner join RollsMary.dbo.mAgent cstmr on (cstmr.wAgentCodeIn =mp.wAgentCodeIn OR (@pwIsCompanyAgentCode = 1 AND cstmr.wAgentCode_Old = 'ZZ2936') )  
   
         
    WHERE       
  ( @pwAgentCodeIn = ''    
            OR @pwAgentCodeIn IS NULL    
            OR @pwAgentCodeIn in  (Select wAgentCodeIn From RollsMary.dbo.mAgent Where  wAgentCode_Old = cstmr.wAgentCode_Old)
			OR cstmr.wAgentCode_Old = 'ZZ2936'    
        )    
  AND ( @pwCName = ''    
            OR @pwCName IS NULL    
            OR @pwCName = mp.wCName    
        )    
  AND ( @pwRole = ''    
            OR @pwRole IS NULL    
            OR @pwRole = mp.wRole    
        )    
  AND ( @pwStatus = ''    
            OR @pwStatus IS NULL    
            OR @pwStatus = mp.wStatus    
        )
  AND ( @pwAgentCode = ''
		OR @pwAgentCode IS NULL
		OR @pwAgentCode = cstmr.wAgentCode
	  )
		),tCount AS (    
  SELECT wRecordCount = COUNT(*) FROM tResult    
 )    
SELECT tResult.*, wRecordCount
  FROM tResult,tCount    
    ORDER BY wUpdDt Desc
    OFFSET @pPageSize * (@pPageNum - 1) ROWS    
    FETCH NEXT @pPageSize ROWS ONLY;    
    END;      
