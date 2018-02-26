CREATE PROCEDURE [dbo].[spqGetAgentInfo]
(
	-- exec spqGetAgentInfo '01/01/2014', '09/12/2099', '', '', 'N',''
	@pFCreateDate AS			datetime,
	@pTCreateDate AS			datetime,
	@pLineGrp AS				nvarchar(10),
	@pAgentCodeIn AS			VARCHAR(14),
	@pIncludeAll AS				varchar(1),			-- 'N' - status='A' only
	@pStoreNegative AS			varchar(1)	=''			--'' =Show All, 'Y' = Show Negative Account , 'N' = Show Not Negative Account

)
AS
BEGIN
	SET NOCOUNT ON
	
	
	--declare @sTmpShareLevelList table (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wAgentCName nvarchar(30),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20),
	--	wlevel nvarchar(20)
	--);
	
	Create table #sTmpShareLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wlevel nvarchar(20),
		wAgentLevel nvarchar(300),
		wAllLevelAgentCodeIn varchar(300)
		
	);
	----------------------------------------------------------------------------------------------------
	declare @sYearMth varchar(6), @sDefaultMainCompNo int
    -- Get AgentLevel List
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	---- Get 股東表
	Insert #sTmpShareLevelList
	 Select v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wCName, m.wSort1, m.wSort2, m.wSort3,v.wLevel,m.wAgentLevel,m.wAllLevelAgentCodeIn
			From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') v
			inner join mAgent m on m.wAgentCodeIn=v.wLvlAgentCodeIn 
			--left join mAgent mAg on mAg.wAgentCodeIn  = v.wAgentCodeIn and mAg.wAgentLevel = 3 
		Where v.wLevel=3 
		        
    -- SELECT * FROM #sTmpShareLevelList order by wAgentCode
	----------------------------------------------------------------------------------------------------
	--Select s.wAgentCode as wShareCode, s.wAgentCName as wShareName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m.wTel, m.wIDNo,s.wlevel 
	--	From mAgent m 
	--	inner join @sTmpShareLevelList s on s.wAgentCodeIn=m.wAgentCodeIn
	--	Where wStatus ='A' and wType='AGENT' And m.wAgentLevel >1 And m.wIsShareGrp!='Y'
	--		And wCreateDate >= @pFCreateDate and wCreateDate <= @pTCreateDate
	--	Order by s.wSort1, s.wSort2, s.wSort3, m.wSort1, m.wSort2, m.wSort3
	
	------------------------------------------------------------------------------------------------------------------------------------------
	-- Status ('H' - Terminate and Hidden, 'T'- Terminate, 'A' - Active)
	Select m.wAllLevelAgentCodeIn,s.wLvlAgentCodeIn,s.wlevel,
		isnull(Convert(nvarchar(20), ms.wAgentCode_Display),'') as wShareCode, s.wAgentCName as wShareName, 
		   m.wAgentCodeIn, isnull(Convert(nvarchar(20), m.wAgentCode_Display),'') as wAgentCode, m.wCName, 
		m.wTel, m.wIDNo,
	    c.wCName as companyName,m.wCompNo,(m.wAgentCode + '  ' + m.wCName) as UpLvAgentCName,m.wCName as wchineseName,
	    m.wEName,m.wNickName,m.wSex, m.wNationality,mc.wCName as countryName,m.wLang1, wAccountType = lu.wTitle, m.wProvince,
	    (case when m.wStatus = 'A' then N'有效'  else N'終止' end ) as AgStatus,m.wAddress,
	    m.wTelSMS ,m.wTelSMS_IOU,m.wTelSMS_Roll ,m.wTelSMS_Exp ,m.wRemark ,m.wGroupRemark,convert(varchar(10),m.wCreateDate,101) as CreateDate
	        ,convert(varchar(10),m.wBirthDate,101) as BirthDate,convert(varchar(10),m.wShareJoinDate,101) as ShareJoinDate, m.wAgentCode_Display,m.wStoreNegative,m.wStoreNegativeAmt,m.wIsDirectCreditAcc        
	From mAgent m 
	inner join #sTmpShareLevelList s on s.wAgentCodeIn=m.wAgentCodeIn
	inner join mAgent ms on ms.wAgentCodeIn=s.wLvlAgentCodeIn
	inner join mCompany c on c.wCompNo = m.wCompNo left join mCountry as mc on mc.wCountryCode = m.wNationality 
	LEFT JOIN
		mLookup lu ON m.wAccountType = lu.wCode AND lu.wType = 'AGENT_ACCT_TYPE' AND lu.wActive='Y'
	Where (m.wStatus ='A' or @pIncludeAll = 'Y') and m.wStatus != 'H' and m.wType='AGENT' And m.wAgentLevel >1   And m.wIsShareGrp!='Y' 
		And m.wCreateDate >= @pFCreateDate and m.wCreateDate <= @pTCreateDate and (s.wLvlAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
		--And m.wAgentCodeIn='1000032236'
		And (@pStoreNegative='' or m.wStoreNegative=@pStoreNegative)
	Order by s.wSort1, s.wSort2, s.wSort3, m.wSort1, m.wSort2, m.wSort3,m.wAgentCode
	
	IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL 
		DROP TABLE #sTmpShareLevelList

END