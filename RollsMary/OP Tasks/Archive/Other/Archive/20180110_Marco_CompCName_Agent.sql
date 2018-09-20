-- ** sp update spa.SetAgentInsert, spa.SetAgent, spa.mAgentInsert

---------------------
/* Add agent 公司名稱 field to 
	ALTER TABLE dbo.mCompanyLineGrp ADD wCompCName_Agent NVARCHAR(40) DEFAULT ''
	----------
	SELECT wCompCName_Agent, * 
	-- update c Set wCompCName_Agent=''
	FROM dbo.mCompanyLineGrp c
	----------
	ALTER TABLE dbo.mCompanyLineGrp ALTER COLUMN wCompCName_Agent NVARCHAR(40) NOT NULL
*/

---------------------
-- update mCompanyLineGrp
SELECT c.wCompCName_Agent, c.wLineGrp, * 
	FROM dbo.mCompanyLineGrp c
	Where wLineGrp !='' --And wCompCName_Agent =''
	order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
	---
	/*
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'勵揚'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'F'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'晉盈'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'H'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'STAR18'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'I'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'建達'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'JD'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'東方'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'JO'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'偉利'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'N'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'頤和'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'P'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'卡利'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'Q'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'無名'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'R'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'永昌'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'S'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'周際'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'U'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'鉅星'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'V'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'偉利'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'舊01N'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'王儲'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'舊R'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		---
		SELECT c.wCompCName_Agent, c.wLineGrp, * 
			-- Update c Set wCompCName_Agent = N'永昌'
			FROM dbo.mCompanyLineGrp c
			Where wLineGrp =N'舊S1708'
			order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
	*/

-----------------------------------------------
/* Add agent 公司名稱 field to mAgent
	ALTER TABLE dbo.mAgent ADD wLineGrp_CompCName NVARCHAR(40) DEFAULT ''
	----------
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	

	SELECT wLineGrp_CompCName, * 
	-- update c Set wLineGrp_CompCName=''
	FROM dbo.mAgent c
*/

---------------------
-- update mAgent
	/*
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info	

		;With cteCompLinePeriod as (
			select c.wCompCName_Agent, c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth, c.wLineGrpCompCName, c.wLineGrpCompEName, c.wHaveCounter, 
					c.wSettleSetCopyTo, s1.wStartDate, isnull(s2.wEndDate, getdate()) as wEndDate
				from mCompanyLineGrp c
				left join mSettlePeriod s1 on c.wCompNo=s1.wCompNo And c.wCageCodeIn=s1.wCageCodeIn And c.wEffectYearMth=s1.wYear+s1.wMonth
				left join mSettlePeriod s2 on c.wCompNo=s2.wCompNo And c.wCageCodeIn=s2.wCageCodeIn And c.wExpireYearMth=s2.wYear+s2.wMonth
				Where c.wLineGrp !='' And wHaveCounter In (1, -1)
			--order by c.wLineGrp, c.wCompno, c.wCageCodeIn, c.wEffectYearMth, c.wExpireYearMth
		)
		select cp.wCompCName_Agent, a.wLineGrp, a.wCompNo, a.wCreateDate, a.*
			 --update a set wLineGrp_CompCName = cp.wCompCName_Agent
			from mAgent a
				inner join cteCompLinePeriod cp on cp.wCompNo=a.wCompNo And cp.wLineGrp=a.wLineGrp 
						and a.wCreateDate between cp.wStartDate and cp.wEndDate
			Where a.wType='AGENT'
			Order by a.wLineGrp, cp.wCompNo, cp.wCompCName_Agent
	
		----
		SELECT * FROM dbo.mAgent WHERE wLineGrp_CompCName!=''
	*/
	

-- update Auth
	/*
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info	

		SELECT au.wAgentCodeIn, au.wAgentCode_Display, a.*
			-- Update a Set wLineGrp_CompCName = au.wLineGrp_CompCName
			FROM dbo.mAgent a
			INNER JOIN dbo.mAgent au ON au.wType='AGENT' AND a.wUpLvlAgentCodeIn = au.wAgentCodeIn AND au.wLineGrp_CompCName !=''
			WHERE a.wType ='AUTH'
	*/