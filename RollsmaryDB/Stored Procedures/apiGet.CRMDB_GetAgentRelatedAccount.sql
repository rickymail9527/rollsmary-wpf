SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentRelatedAccount]
(	
	-- CRM Dashboard
	-- 2. Get Agent Related Account
	-- exec apiGet.CRMDB_GetAgentRelatedAccount '4000029818'
	
	@pAgentCodeIn	VARCHAR(14)				-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(
		wAccountRole			NVARCHAR(100) NOT NULL,				-- 戶口角色
		wAgentCodeDisplay		NVARCHAR(60) NOT NULL,				-- 戶口編號(顯示)
		wAccountIdentity		NVARCHAR(50) NOT NULL,				-- 戶口身份		
		wAccountLevel			VARCHAR(10)  NOT NULL,				-- 戶口級別
		wAccountTypePlayerRatio	decimal(18,4) NOT NULL default(0),	-- 戶口玩家比率
		wAccountTypeAgentRatio	decimal(18,4) NOT NULL default(0),	-- 戶口代理比率
		wAgentType				VARCHAR(15)	NOT NULL			
	);
	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- For Agent customer type ratio -----------------------------------------------------------------------------------------------
    DECLARE
    	@sAgentCount	Int,
		@sGamblerCount	Int,
		@sAgentRatio	numeric(18,4),
		@sGamblerRatio	numeric(18,4)

	DECLARE @sTableRatio TABLE (
	    wAgentCodeIn		varchar(14),
		wAgentCount			int,
		wGamblersCount		int,
		wAgentCapital		numeric(18, 4),
		wGamblersCapital	numeric(18, 4),	 
		wAgentType			varchar(15)		
	)

	DECLARE @sAgentRelation_Display TABLE (
	    wAgentCodeIn		varchar(14),
		wAgentCode			nvarchar(40),
		wAgentCode_Display	nvarchar(60),
		wRelation			varchar(30)
	)

	DECLARE @sAgentRatioList TABLE (
	    wAgentCodeIn		varchar(14),
		wAgentCount			int,
		wGamblerCount		int,
		wAgentRatio			numeric(18,4) default(0),
		wGamblerRatio		numeric(18,4) default(0),
		wAgentType			varchar(15),
		wRelation			varchar(30)
	)


	INSERT INTO @sAgentRelation_Display
		exec spq.GetAgentRelation_Display @sAgentCodeIn, 'N'
	
	if (select count(*) from @sAgentRelation_Display)=0
	begin		
		select * from @sRtnLst 
		return 
	end
	
	-- Loop by agent list
	declare @cuAgentCodeIn varchar(14)

	DECLARE cuTran CURSOR local static read_only		
	FOR 
		SELECT 
			wAgentCodeIn 
		FROM 
			@sAgentRelation_Display		
	OPEN cuTran
	FETCH NEXT FROM cuTran INTO @cuAgentCodeIn
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		 INSERT INTO @sTableRatio 	
			exec [spq].[GetAgentTypeRatioV2] @cuAgentCodeIn	
		
		update @sTableRatio set wAgentCodeIn =@cuAgentCodeIn where wAgentCodeIn is null
		FETCH NEXT FROM cuTran INTO  @cuAgentCodeIn
	END
	CLOSE cuTran
	DEALLOCATE cuTran
	
	insert into @sAgentRatioList (wAgentCodeIn, wAgentCount, wGamblerCount, wAgentRatio, wGamblerRatio, wAgentType, wRelation)
		select 
			r.wAgentCodeIn, wAgentCount, wGamblersCount, 0 , 0, wAgentType, rel.wRelation
		from 
			@sTableRatio r
		inner join
			@sAgentRelation_Display rel on rel.wAgentCodeIn=r.wAgentCodeIn

	update @sAgentRatioList set wAgentRatio= isnull(round(wAgentCount *100/(wAgentCount+wGamblerCount), 0, 0),0) where wAgentCount+wGamblerCount>0

	update @sAgentRatioList set wGamblerRatio= isnull(100 - wAgentRatio,0) where wAgentCount+wGamblerCount>0


	/*;with cteCreditTran as (
		Select cr.wAgentCodeIn,
			max(wCapitalAmt) as wCapitalAmt,
			max(wCreditAmt) as wCreditAmt				
		from 
			dbo.eCreditTran cr with (nolock)
		where
			cr.wAgentCodeIn in (Select wAgentCodeIn from @sAgentRatioList)
			and cr.wStatus = 'O'
		group by
			cr.wAgentCodeIn			
	)*/
	;with cteAgentBal	AS (
		SELECT ab.wAgentCodeIn,
			wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
		FROM 
			dbo.mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		INNER JOIN 
        	dbo.mCompany mc with (nolock) ON ab.wCompNo = mc.wCompNo
        where			
			ab.wAgentCodeIn in (Select wAgentCodeIn from @sAgentRatioList)
		group by
			ab.wAgentCodeIn
	)	
	SELECT 		
		wAccountRole =isnull(l.wTitle,'')
		,wAgentCodeDisplay=a.wAgentCode_Display				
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
		,wAccountLevel = a.wAccountType		  --  cast('' as varchar(10))
		,wAccountTypePlayerRatio =r.wGamblerRatio
		,wAccountTypeAgentRatio = r.wAgentRatio
		,wAgentType =r.wAgentType
	FROM 
		dbo.mAgent a with (nolock)
	inner join 
		@sAgentRatioList r on r.wAgentCodeIn=a.wAgentCodeIn
	LEFT JOIN 
		dbo.mLookUp l with (nolock) on l.wCode=r.wRelation and l.wType='AGENT_RELATE'
	LEFT JOIN 
		cteAgentBal bal ON bal.wAgentCodeIn = a.wAgentCodeIn
	
END
GO
