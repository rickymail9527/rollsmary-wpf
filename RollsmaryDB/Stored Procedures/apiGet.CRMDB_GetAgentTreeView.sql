SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentTreeView]
(	
	-- CRM Dashboard
	-- 3. GetAgentTreeView
	-- exec apiGet.CRMDB_GetAgentTreeView '1000010180'
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(
		wLevel					INT NOT NULL,						-- 層級
		wAgentCodeIn			VARCHAR(14) NOT NULL,				-- 戶口
		wAgentCodeDisplay		NVARCHAR(60) NOT NULL,				-- 戶口編號(顯示)
		wAgentName				NVARCHAR(60) NOT NULL,				-- 戶口名稱				
		wAccountIdentity		NVARCHAR(50) NOT NULL,				-- 戶口身份	
		wAccountLevel			VARCHAR(10)  NOT NULL,				-- 戶口級別
		wAgentTiers				VARCHAR(10)  NOT NULL,				-- 尊華會級別
		wAccountTypePlayerRatio decimal(18,4) NOT NULL default(0),	-- 戶口玩家比率
		wAccountTypeAgentRatio	decimal(18,4) NOT NULL default(0)	-- 戶口代理比率		
	);
	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
    -- SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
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
		@sGamblerRatio	numeric(18,4)

	create table #sTableRatio (
	    wAgentCodeIn		varchar(14),
		wAgentCount			int,
		wGamblersCount		int,
		wAgentCapital		numeric(18, 4),
		wGamblersCapital	numeric(18, 4),	 
		wYearMonth			varchar(6)
	)
	
	Create Table #sAgentInfo (
		RowID				INT identity(1,1) primary key,				
	    wAgentCodeIn		varchar(14),	
		wPlayerCount		int,		
		wPlayerRatio		numeric(18, 4),
		wAgentCount			int,
		wAgentRatio			numeric(18, 4)		
	)

	insert into #sAgentInfo (wAgentCodeIn, wPlayerCount, wPlayerRatio, wAgentCount, wAgentRatio)
		select  
			m.wAgentCodeIn,
			0, 0, 0, 0
		from 
			dbo.mAgentLevel lvl with (nolock)
		inner join 
			dbo.mAgent m with (nolock) on m.wAgentCodeIn=lvl.wLvlAgentCodeIn 
		where 
			lvl.wAgentCodeIn =@pAgentCodeIn and lvl.wAgentLevel >=2
			and m.wType='AGENT' 
			and isnull(lvl.wExpireYearMth,'') =''
			and (lvl.wEffectYearMth <= @sYearMth and (lvl.wExpireYearMth='' or lvl.wExpireYearMth>=  @sYearMth))


	declare @sIndex bigint
	declare @sCount bigint
	declare @sTmpAgentCodeIn varchar(14)
	Select 
		wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID),						
		RowID,
		wAgentCodeIn
	INTO 
		#sList
	FROM
		#sAgentInfo

	Select
		@sIndex = 1, 
		@sCount = COUNT(*) 
	from 
		#sList

	WHILE @sIndex <= @sCount
	BEGIN			
		Select 
			@sTmpAgentCodeIn=wAgentCodeIn
		FROM 
			#sList 
		WHERE 
			wRowNum = @sIndex
	
		INSERT INTO #sTableRatio 	
			--exec [spq].[GetAgentTypeRatio] @sTmpAgentCodeIn, @sMonth ,@sYear , 1
			exec [spq].[GetAgentTypeRatio] @sTmpAgentCodeIn	-- get current yearmth
		
		SET @sIndex = @sIndex + 1
	END

	update a set
		wAgentCount= r.wAgentCount,
		wPlayerCount= r.wGamblersCount
	--Select 
	from 
		#sAgentInfo a
	inner join 
		#sTableRatio r on r.wAgentCodeIn=a.wAgentCodeIn

	
	update a set 
		wAgentRatio=isnull(round(wAgentCount *100/(@sAgentCount+@sGamblerCount),0, 0),0)
	from 
		#sAgentInfo a
	where 
		wAgentCount<>0 or wPlayerCount<>0


	update a set 
		 wPlayerRatio =isnull(100 - wPlayerRatio,0)
	from 
		#sAgentInfo a
	where 
		wAgentCount<>0 or wPlayerCount<>0


	/*;with cteCreditTran as (
		Select cr.wAgentCodeIn,
			max(wCapitalAmt) as wCapitalAmt,
			max(wCreditAmt) as wCreditAmt				
		from 
			dbo.eCreditTran cr
		inner join 
			#sAgentInfo a on a.wAgentCodeIn=cr.wAgentCodeIn
		where
			cr.wStatus = 'O'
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
			ab.wAgentCodeIn in (Select wAgentCodeIn from #sAgentInfo)
		group by
			ab.wAgentCodeIn
	)	
	SELECT 		
		wLevel=a.wAgentLevel
		,wAgentCodeIn=a.wAgentCodeIn
		,wAgentCodeDisplay=a.wAgentCode_Display		
		,wAgentName =a.wCName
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
			 END)*/
		,wAccountLevel = '1'	  --  cast('' as varchar(10))
		,wAgentTiers = a.wAccountType
		,wAccountTypePlayerRatio = isnull(ag.wPlayerRatio,0)
		,wAccountTypeAgentRatio = isnull(ag.wAgentRatio, 0)		
	FROM 
		#sAgentInfo ag
	inner join 
		dbo.mAgent a with (nolock) on ag.wAgentCodeIn=a.wAgentCodeIn
	LEFT JOIN 
		cteAgentBal bal ON bal.wAgentCodeIn = a.wAgentCodeIn
		--cteCreditTran cr ON cr.wAgentCodeIn = a.wAgentCodeIn
	order by
		a.wAgentLevel

	IF OBJECT_ID('tempdb..#sAgentInfo') IS NOT NULL
		DROP TABLE #sAgentInfo
	IF OBJECT_ID('tempdb..#sTableRatio') IS NOT NULL
		DROP TABLE #sTableRatio 
	IF OBJECT_ID('tempdb..#sList') IS NOT NULL
		DROP TABLE #sList
	
END
GO
