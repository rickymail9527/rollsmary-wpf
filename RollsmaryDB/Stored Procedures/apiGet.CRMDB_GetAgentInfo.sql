SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentInfo]
(	
	-- CRM Dashboard
	-- 1. Get Agent Info
	-- exec apiGet.CRMDB_GetAgentInfo '1000010180'
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	
	-- dhml
	
	--declare @sRtnLst as TABLE
	--(
	--	wAgentCodeDisplay		NVARCHAR(60) NOT NULL,				-- Agent Code Display
	--	wAgentCode				NVARCHAR(40) NOT NULL,				-- AgentCode
	--	wAgentCode_Old			NVARCHAR(40) NOT NULL,				-- AgentCode Old
	--	wAgentCName				NVARCHAR(80) NOT NULL,				-- Agent中文名稱
	--	wAgentNickName			NVARCHAR(80) NOT NULL,				-- Nick Name
	--	wCreateDate				DATE NOT NULL,						-- 開戶日期
	--	wBirthDate				DATE ,								-- 出生日期
	--	wSpokenLang				VARCHAR(50) NOT NULL,				-- 語言
	--	wUpLvlAgentCodeDisplay	NVARCHAR(60) NOT NULL,				-- Upper Agent Code Display
	--	wAccountIdentity		NVARCHAR(50) NOT NULL,				-- 戶口身份		
	--	wAccountType			VARCHAR(10) NOT NULL,				-- 戶口級別, 1 - 7 see below
	--	wAccountTypePlayerRatio	decimal(18,4) NOT NULL default(0),	-- 戶口玩家比率
	--	wAccountTypeAgentRatio	decimal(18,4) NOT NULL default(0),	-- 戶口代理比率		
	--	wAccountRepMDGroup		NVARCHAR(40) NOT NULL,				-- 跟進組別(市場部)
	--	wAccountRepMDAssistant	NVARCHAR(40) NOT NULL,				-- 跟進助理(市場部)
	--	wAccountRepMDTel		VARCHAR(200) NOT NULL,				-- 跟進電話(市場部)
	--	wAccountRepBDGroup		NVARCHAR(40) NOT NULL,				-- 跟進組別(業務部)
	--	wAccountRepBDAssistant	NVARCHAR(40) NOT NULL,				-- 跟進助理(業務部)
	--	wAccountRepBDTel		VARCHAR(200) NOT NULL,				-- 跟進電話(業務部)		
	--	wIsHighDeposit			VARCHAR(1) NOT NULL,				-- 大額 Y/N
	--	wIsMthInterest			VARCHAR(1) NOT NULL,				-- 月息 Y/N		
	--	wIsBlacklisted			VARCHAR(1) NOT NULL,				-- 黑名單 Y/N
	--	wIsIOUTerminate			VARCHAR(1) NOT NULL,				-- 停M Y/N
	--	wIsMDStar				VARCHAR(1) NOT NULL,				-- 星級戶口 Y/N
	--	wAgentType				VARCHAR(15) NOT NULL				-- AGENT (代理) /PLAYER (玩家)
	--);
	
	
	--select * from @sRtnLst
	--return	
	
	


	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2)
	SET @sYearMth = convert(varchar(6), getdate(), 112)
	Set @sYear =substring(@sYearMth, 1, 4)
	set @sMonth=substring(@sYearMth,5,2)

	-- For Agent customer type ratio -----------------------------------------------------------------------------------------------
    DECLARE
    	@sAgentCount	Int,
		@sGamblerCount	Int,
		@sAgentRatio	numeric(18,4),
		@sGamblerRatio	numeric(18,4),
		@sAgentType		varchar(15)

	DECLARE @sTableRatio TABLE (
	    wAgentCodeIn		varchar(14),
		wAgentCount			int,
		wGamblersCount		int,
		wAgentCapital		numeric(18, 4),
		wGamblersCapital	numeric(18, 4),	 
		wAgentType			varchar(15)
	)


    INSERT INTO @sTableRatio 	
		exec [spq].[GetAgentTypeRatioV2] @sAgentCodeIn, @sMonth ,@sYear , 0
	
	

    Select Top 1 
		@sAgentCount=isnull(wAgentCount,0),
		@sGamblerCount=isnull(wGamblersCount,0),
		@sAgentType=wAgentType
	from 
		@sTableRatio 

	if @sAgentCount+@sGamblerCount>0
	begin
		set @sAgentRatio=isnull(round(@sAgentCount *100/(@sAgentCount+@sGamblerCount),0, 0),0)
		set @sGamblerRatio =isnull(100 - @sAgentRatio,0)
	end
	else
	begin
		set @sAgentRatio=0
		set @sGamblerRatio =0
	end

	;With cteStore AS
	(
		SELECT TOP 1 
			wAgentCodeIn, 
			wGrpTotAmt_Cash 
		FROM 
			dbo.eChipTran with (nolock) 
		WHERE 
			wAgentCodeIn = @sAgentCodeIn AND wType = 'B' ORDER By wCurDateTime
	),
	cteCreditTran AS
	(
		Select	
			wAgentCodeIn, 
			max(wCapitalAmt) as wCapitalAmt,
			max(wCreditAmt) as wCreditAmt, 				 				
			max(wForeignCapitalAmt) as wForeignCapitalAmt,
			max(wMthInterestAmt) as wMthInterestAmt, 
			max((case when wURemark='PAUSE' then 'PAUSE' else '' end)) as wURemark
		from 
			dbo.eCreditTran cr  with (nolock)
		where 
			cr.wAgentCodeIn = @sAgentCodeIn AND cr.wStatus = 'O'
		group by 
			cr.wAgentCodeIn
	),
	cteAssistance AS
	(
		Select 
			wAgentCodeIn, 
			wMainResponseStaff, 
			wBdGroup, wMarketResponseStaff, wOverseaResponseStaff
		from 
			dbo.mAgentAssistance ass  with (nolock)
		where  
			ass.wAgentCodeIn = @sAgentCodeIn
	),
	cteAgentBal	AS (
		SELECT ab.wAgentCodeIn,
			wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
		FROM 
			dbo.mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		INNER JOIN 
        	dbo.mCompany mc with (nolock) ON ab.wCompNo = mc.wCompNo
        where			
			ab.wAgentCodeIn =@sAgentCodeIn
		group by
			ab.wAgentCodeIn
	)	
	SELECT 		
		wAgentCodeDisplay=a.wAgentCode_Display
		,a.wAgentCode	
		,a.wAgentCode_Old	
		,wAgentCName = a.wCName
		,wAgentNickName=a.wNickName 
		,a.wCreateDate
		,a.wBirthDate
		,wSpokenLang =isnull(l.wTitle,'')
		,wUpLvlAgentCodeDisplay = isnull(uplvl.wAgentCode_Display,'')
		,wAccountIdentity =
			(case when isnull(bal.wCapitalAmt, 0)>0 then
				N'股東'
			  when a.wIsShareGrp='Y' and a.wShareLevel=2 then
				N'二線股東'	  
			  when a.wIsDirectCreditAcc='Y' then 
				N'直接授信'
			  when isnull(a.wLvl2CreditContractNo, '')<>'' then
				N'二級授信 '  
			  else
				N'現金戶口' 
			end)
			/*-- 股東:股本>0
			(CASE WHEN cr.wCapitalAmt > 0 and a.wShareLevel=1 THEN 
						N'股東'
				  WHEN cr.wCapitalAmt > 0 and a.wShareLevel=2 THEN 
						N'二級股東'
				  WHEN a.wIsDirectCreditAcc = 'Y' THEN
						N'直接受信'
				  WHEN cr.wCreditAmt > 0  THEN
						N'二級信貸'
				  ELSE	
						N'現金戶口'
			 END)	
			 */
		,a.wAccountType
		,wAccountTypePlayerRatio = @sGamblerRatio
		,wAccountTypeAgentRatio = @sAgentRatio
		,wAccountRepMDGroup	=cast('' as  NVARCHAR(40))		-- 跟進組別(市場部)
		,wAccountRepMDAssistant=cast('' as  NVARCHAR(40))	-- 跟進助理(市場部)
		,wAccountRepMDTel	=cast('' as  VARCHAR(200))		-- 跟進電話(市場部)
		,wAccountRepBDGroup	=cast('' as  NVARCHAR(40))		-- 跟進組別(業務部)
		,wAccountRepBDAssistant	=cast('' as  NVARCHAR(40))	-- 跟進助理(業務部)
		,wAccountRepBDTel=	cast('' as  VARCHAR(200))		-- 跟進電話(業務部)
		-- 大額: 集團結存 + 月息 >=  1000萬
		,wIsHighDeposit  = CASE WHEN ISNULL(cc.wGrpTotAmt_Cash, 0) + ISNULL(cr.wCapitalAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END
		-- 月息: 月息>0
		,wIsMthInterest = CASE WHEN ISNULL(cr.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
		, wIsBlacklisted =cast('N' as varchar(1))
		--停M:URemark = 'PAUSE'
		,wIsIOUTerminate= CASE WHEN cr.wURemark = 'PAUSE' THEN 'Y' ELSE 'N' END	
		,wIsMDStar = cast('N' as varchar(1))
	
		--,wAgentType =@sAgentType
		-- Lego Date:2017-04-13  (Follow mAgent Table)
		,wAgentType =isnull(a.wAgentType, '')
	FROM 
		dbo.mAgent a with (nolock)
	LEFT JOIN 
		dbo.mAgent uplvl with (nolock) on uplvl.wAgentCodeIn=a.wUpLvlAgentCodeIn
	LEFT JOIN 
		cteCreditTran cr ON cr.wAgentCodeIn = a.wAgentCodeIn and cr.wAgentCodeIn = @sAgentCodeIn 
	LEFT JOIN 
		cteStore cc	ON cc.wAgentCodeIn = a.wAgentCodeIn and cc.wAgentCodeIn = @sAgentCodeIn
	LEFT JOIN 
		cteAssistance ass ON ass.wAgentCodeIn = a.wAgentCodeIn and ass.wAgentCodeIn = @sAgentCodeIn
	LEFT JOIN 
		dbo.mLookup l on l.wCode =a.wLang1 and l.wType ='ACCT_SPOKEN'
	LEFT JOIN 
		cteAgentBal bal on bal.wAgentCodeIn = a.wAgentCodeIn
	WHERE 
		a.wAgentCodeIn = @sAgentCodeIn
		
END

GO
