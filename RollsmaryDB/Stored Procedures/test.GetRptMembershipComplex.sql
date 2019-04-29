SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[GetRptMembershipComplex]
(	
	/*	
	  會籍部綜合報表
	*/	
	-- exec spq.GetRptMembershipComplex '1000010180', '201510', ''
	-- exec spq.GetRptMembershipComplex '', '201510', ''
	
	@pAgentCodeIn		varchar(14),
	@pYearMth			varchar(6),
	@pLineGrp			nvarchar(20)=''
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR dbml
	/*
	declare  @sRtnLst as Table (
		wAgentCodeIn				varchar(14),		
		wAgentCode					nvarchar(40), 
		wAgentCode_Old				nvarchar(40),
		wAgentCode_Display			nvarchar(60),		
		wCName						nvarchar(60),					
		wEName						nvarchar(80),
		wCreateDate					datetime2(7) not null,			
		wIsShareGrpDesc				nvarchar(10),		
		wAccountType				varchar(10), 
		wAccountTypeDesc			nvarchar(100),	
		wAgentType					varchar(15),
		wAgentTypeDesc				nvarchar(100),
		wMainCardNo					varchar(50),	
		wMacau_BFNonShare_HKD		numeric(18,4) default (0),
		wMacau_BFNonShare_CNY		numeric(18,4) default (0),
		wMacau_BFShare_HKD			numeric(18,4) default (0),
		wMacau_BFShare_CNY			numeric(18,4) default (0),
		wMacau_BFShare_MTHINT_HKD	numeric(18,4) default (0),
		wMacau_BFShare_MTHINT_CNY	numeric(18,4) default (0),
		wPhilip_BFShare_HKD			numeric(18,4) default (0),
		wPhilip_BFShare_CNY			numeric(18,4) default (0),
		wPhilip_BFShare_PHP			numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_HKD	numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_CNY	numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_PHP	numeric(18,4) default (0),
		wAust_BFShare_CNY			numeric(18,4) default (0),
		wAust_BFShare_AUD			numeric(18,4) default (0),
		wViet_BFShare_HKD			numeric(18,4) default (0),
		wViet_BFShare_CNY			numeric(18,4) default (0),
		wMacau_CurExpired_HKD		numeric(18,4) default (0),
		wMacau_CurExpired_CNY		numeric(18,4) default (0),
		wMacau_CurExpired_MthInt_HKD	numeric(18,4) default (0),	
		wMacau_CurExpired_MthInt_CNY	numeric(18,4) default (0),
		wPhilip_CurExpired_HKD			numeric(18,4) default (0),
		wPhilip_CurExpired_CNY			numeric(18,4) default (0),
		wPhilip_CurExpired_PHP			numeric(18,4) default (0),
		wPhilip_CurTeleExpired_HKD		numeric(18,4) default (0),
		wPhilip_CurTeleExpired_CNY		numeric(18,4) default (0),
		wAust_CurExpired_CNY			numeric(18,4) default (0),
		wAust_CurExpired_AUD			numeric(18,4) default (0),
		wViet_CurExpired_HKD			numeric(18,4) default (0),
		wViet_CurExpired_CNY			numeric(18,4) default (0),
		wMacau_PointToCash_HKD			numeric(18,4) default (0),
		wMacau_PointToCash_CNY			numeric(18,4) default (0),
		wPhilip_PointToCash_HKD			numeric(18,4) default (0),
		wPhilip_PointToCash_CNY			numeric(18,4) default (0),
		wPhilip_PointToCash_PHP			numeric(18,4) default (0),
		wViet_PointToCash_HKD			numeric(18,4) default (0),
		wViet_PointToCash_CNY			numeric(18,4) default (0),
		wMacau_MthIntExpired_HKD		numeric(18,4) default (0),
		wMacau_MthIntExpired_CNY		numeric(18,4) default (0),
		wPhilip_TeleExpired_HKD			numeric(18,4) default (0),
		wPhilip_TeleExpired_CNY			numeric(18,4) default (0),
		wAust_Expired_CNY				numeric(18,4) default (0),
		wAust_Expired_AUD				numeric(18,4) default (0)
	)		
	select * from @sRtnLst
	return 
	*/

	CREATE TABLE #sTranList (
		wAgentCodeIn	varchar(14),
		wMacau_BFNonShare_HKD	numeric(18,4) default (0),
		wMacau_BFNonShare_CNY	numeric(18,4) default (0),
		wMacau_BFShare_HKD		numeric(18,4) default (0),
		wMacau_BFShare_CNY		numeric(18,4) default (0),
		wMacau_BFShare_MTHINT_HKD	numeric(18,4) default (0),
		wMacau_BFShare_MTHINT_CNY	numeric(18,4) default (0),
		wPhilip_BFShare_HKD			numeric(18,4) default (0),
		wPhilip_BFShare_CNY			numeric(18,4) default (0),
		wPhilip_BFShare_PHP			numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_HKD	numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_CNY	numeric(18,4) default (0),
		wPhilip_BFShare_TELEB_PHP	numeric(18,4) default (0),
		wAust_BFShare_CNY			numeric(18,4) default (0),
		wAust_BFShare_AUD			numeric(18,4) default (0),
		wViet_BFShare_HKD			numeric(18,4) default (0),
		wViet_BFShare_CNY			numeric(18,4) default (0),
		wMacau_CurExpired_HKD		numeric(18,4) default (0),
		wMacau_CurExpired_CNY		numeric(18,4) default (0),
		wMacau_CurExpired_MthInt_HKD	numeric(18,4) default (0),	
		wMacau_CurExpired_MthInt_CNY	numeric(18,4) default (0),
		wPhilip_CurExpired_HKD			numeric(18,4) default (0),
		wPhilip_CurExpired_CNY			numeric(18,4) default (0),
		wPhilip_CurExpired_PHP			numeric(18,4) default (0),
		wPhilip_CurTeleExpired_HKD		numeric(18,4) default (0),
		wPhilip_CurTeleExpired_CNY		numeric(18,4) default (0),
		wAust_CurExpired_CNY			numeric(18,4) default (0),
		wAust_CurExpired_AUD			numeric(18,4) default (0),
		wViet_CurExpired_HKD			numeric(18,4) default (0),
		wViet_CurExpired_CNY			numeric(18,4) default (0),
		wMacau_PointToCash_HKD			numeric(18,4) default (0),
		wMacau_PointToCash_CNY			numeric(18,4) default (0),
		wPhilip_PointToCash_HKD			numeric(18,4) default (0),
		wPhilip_PointToCash_CNY			numeric(18,4) default (0),
		wPhilip_PointToCash_PHP			numeric(18,4) default (0),
		wViet_PointToCash_HKD			numeric(18,4) default (0),
		wViet_PointToCash_CNY			numeric(18,4) default (0),
		wMacau_MthIntExpired_HKD		numeric(18,4) default (0),
		wMacau_MthIntExpired_CNY		numeric(18,4) default (0),
		wPhilip_TeleExpired_HKD			numeric(18,4) default (0),
		wPhilip_TeleExpired_CNY			numeric(18,4) default (0),
		wAust_Expired_CNY				numeric(18,4) default (0),
		wAust_Expired_AUD				numeric(18,4) default (0)
	)		

	CREATE TABLE #sBFTranLst 
	(
		wAgentCodeIn			varchar(14),
		wMacau_NormalPoint_HKD	numeric(18,4) default (0),
		wMacau_NormalPoint_CNY	numeric(18,4) default (0),
		wMacau_MthIntPoint_HKD	numeric(18,4) default (0),
		wMacau_MthIntPoint_CNY	numeric(18,4) default (0),
		wPhilip_NormalPoint_HKD	numeric(18,4) default (0),	
		wPhilip_NormalPoint_CNY	numeric(18,4) default (0),
		wPhilip_NormalPoint_PHP	numeric(18,4) default (0),
		wPhilip_TelePoint_HKD	numeric(18,4) default (0),
		wPhilip_TelePoint_CNY	numeric(18,4) default (0),
		wAust_Point_CNY			numeric(18,4) default (0),
		wAust_Point_AUD			numeric(18,4) default (0),
		wViet_Point_HKD			numeric(18,4) default (0),
		wViet_Point_CNY			numeric(18,4) default (0)
	)
	CREATE TABLE #sPointToCash
	(
		wAgentCodeIn			varchar(14),	
		wMacau_PointToCash_HKD	numeric(18,4) default (0),	
		wMacau_PointToCash_CNY	numeric(18,4) default (0),	
		wPhilip_PointToCash_HKD	numeric(18,4) default (0),
		wPhilip_PointToCash_CNY	numeric(18,4) default (0),
		wPhilip_PointToCash_PHP	numeric(18,4) default (0),
		wViet_PointToCash_HKD	numeric(18,4) default (0),
		wViet_PointToCash_CNY	numeric(18,4) default (0)
	)

	CREATE TABLE #sPointExpired
	(
		wAgentCodeIn				varchar(14),  
		wMacau_MthIntExpired_HKD	numeric(18,4) default (0),
		wMacau_MthIntExpired_CNY	numeric(18,4) default (0),
		wPhilip_TeleExpired_HKD		numeric(18,4) default (0),
		wPhilip_TeleExpired_CNY		numeric(18,4) default (0),			
		wAust_Expired_CNY			numeric(18,4) default (0),
		wAust_Expired_AUD			numeric(18,4) default (0)
	)	
	CREATE TABLE #sAgentTypeLst
	(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	declare @sNextYearMth varchar(8)
	declare @sDateString varchar(8)
	declare @sCurYearMth varchar(6)
	declare @sCurYear varchar(4)
	declare @sCurMth varchar(2)

	set @sCurYearMth = convert(varchar(6), getdate(), 112)
	set @sCurYear =left(@sCurYearMth,4)
	set @sCurMth =right(@sCurYearMth, 2)
	set @sDateString=@pYearMth +'01'
	
	set @sNextYearMth =convert(varchar(6),  dateadd(month, 1, CONVERT(DATETIME, @sDateString) ) , 112)
	
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')

	insert into #sAgentTypeLst (wAgentCodeIn, wAgentCount,	wGamblersCount,	wAgentCapital,	wGamblersCapital,	wAgentType)
			exec spq.GetAgentTypeRatioV2 '', @sCurMth , @sCurYear, 0

	----------------------------------------------------------------------
	-- Trans List
	----------------------------------------------------------------------
	insert into #sTranList 
			(wAgentCodeIn, wMacau_BFNonShare_HKD,	wMacau_BFNonShare_CNY,	wMacau_BFShare_HKD,	wMacau_BFShare_CNY,	wMacau_BFShare_MTHINT_HKD,	wMacau_BFShare_MTHINT_CNY,
			 wPhilip_BFShare_HKD,	wPhilip_BFShare_CNY,	wPhilip_BFShare_PHP,	wPhilip_BFShare_TELEB_HKD,	wPhilip_BFShare_TELEB_CNY,	wPhilip_BFShare_TELEB_PHP,
			 wAust_BFShare_CNY,	wAust_BFShare_AUD,	wViet_BFShare_HKD,	wViet_BFShare_CNY,	
			 wMacau_CurExpired_HKD,	wMacau_CurExpired_CNY,	wMacau_CurExpired_MthInt_HKD,	wMacau_CurExpired_MthInt_CNY,	
			 wPhilip_CurExpired_HKD, wPhilip_CurExpired_CNY,	wPhilip_CurExpired_PHP,
			 wPhilip_CurTeleExpired_HKD,	wPhilip_CurTeleExpired_CNY,	wAust_CurExpired_CNY,	wAust_CurExpired_AUD,
			 wViet_CurExpired_HKD,	wViet_CurExpired_CNY,	wMacau_PointToCash_HKD, wMacau_PointToCash_CNY,	wPhilip_PointToCash_HKD,	
			 wPhilip_PointToCash_CNY,	wPhilip_PointToCash_PHP,	wViet_PointToCash_HKD,	wViet_PointToCash_CNY,	
			 wMacau_MthIntExpired_HKD,	wMacau_MthIntExpired_CNY,	
			 wPhilip_TeleExpired_HKD,	wPhilip_TeleExpired_CNY,	wAust_Expired_CNY,	wAust_Expired_AUD)		
		select 		
			estds.wAgentCodeIn,
			-- Macau  -------------------------------------------------------------------------------------------------------------------------------
						
			--永利累數(HKD) [B/F]
			sum((CASE WHEN  estds.wCurrCode='HKD' and estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT') and estds.wDrinkGrp = '1' and esttr.wLocationGrp = 'mac01'
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFNonShare_HKD,				
			--永利累數(CNY) [B/F]
			sum((CASE WHEN  estds.wCurrCode='CNY' and estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT') and estds.wDrinkGrp = '1' and esttr.wLocationGrp = 'mac01' 
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFNonShare_CNY,
			
			
			--通用館累數(HKD) [B/F]
			sum((CASE WHEN estds.wCurrCode='HKD' and estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'BF_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp = 'mac01' 
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFShare_HKD,		
			--通用館累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'BF_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp = 'mac01' 
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFShare_CNY,	

			
			--月息積分累數(HKD) [B/F]
			sum((CASE WHEN estds.wCurrCode='HKD' and estds.wProcessType in ('MTHINT_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp = 'mac01'
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFShare_MTHINT_HKD,		
			--月息積分累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('MTHINT_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp = 'mac01'
					  THEN estds.wPoint ELSE 0 END)) AS wMacau_BFShare_MTHINT_CNY,	
			
			-- Manila -------------------------------------------------------------------------------------------------------------------------------

			--通用館累數(HKD) [B/F]
			sum((CASE WHEN estds.wCurrCode='HKD' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02'
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_HKD,		
			--通用館累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02'
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_CNY,	
			--通用館累數(PHP) [B/F]
			sum((CASE WHEN estds.wCurrCode='PHP' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02'
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_PHP,	
			--電投累數(HKD) [B/F]
			sum((CASE WHEN estds.wCurrCode='HKD' and estds.wProcessType in ('BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02' 
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_TELEB_HKD,		
			--電投累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02'
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_TELEB_CNY,	
			--電投累數(PHP) [B/F]
			sum((CASE WHEN estds.wCurrCode='PHP' and estds.wProcessType in ('BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='philip02'
					  THEN estds.wPoint ELSE 0 END)) AS wPhilip_BFShare_TELEB_PHP,	
			-------------------------------------------------------------------------------------------------------------------------------
			

			-- Australia
			--澳洲累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='aust01'
					  THEN estds.wPoint ELSE 0 END)) AS wAust_BFShare_CNY,	
			--澳洲累數(AUD) [B/F]
			sum((CASE WHEN estds.wCurrCode='AUD' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='aust01'
					  THEN estds.wPoint ELSE 0 END)) AS wAust_BFShare_AUD,		

			-- Vietnam
			--越南累數(CNY) [B/F]
			sum((CASE WHEN estds.wCurrCode='HKD' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='viet01'
					  THEN estds.wPoint ELSE 0 END)) AS wViet_BFShare_HKD,	
			--越南累數(AUD) [B/F]
			sum((CASE WHEN estds.wCurrCode='CNY' and estds.wProcessType in ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'BF_TELB_POINT') and estds.wDrinkGrp = '0' and esttr.wLocationGrp ='viet01'
					  THEN estds.wPoint ELSE 0 END)) AS wViet_BFShare_CNY,
					  		
			--本月到期積分-------------------------------------------
			--澳門通用館 到期(HKD)
			0 as wMacau_CurExpired_HKD,
			--澳門通用館 到期(CNY)
			0 as wMacau_CurExpired_CNY,
			--澳門月息 到期(HKD)
			0 as wMacau_CurExpired_MthInt_HKD,
			--澳門月息 到期(CNY)
			0 as wMacau_CurExpired_MthInt_CNY,
			--馬尼拉通用館 到期(HKD)
			0 as wPhilip_CurExpired_HKD,
			--馬尼拉 通用館 到期(CNY)
			0 as wPhilip_CurExpired_CNY,
			--馬尼拉 通用館 到期(PHP)
			0 as wPhilip_CurExpired_PHP,
			--馬尼拉 電投  到期(HKD)
			0 as wPhilip_CurTeleExpired_HKD,
			--馬尼拉 電投  到期(CNY)
			0 as wPhilip_CurTeleExpired_CNY,
			--澳洲  到期(CNY)
			0 as wAust_CurExpired_CNY,
			--澳洲  到期(AUD)
			0 as wAust_CurExpired_AUD,
			--越南  到期(HKD)
			0 as wViet_CurExpired_HKD,
			--越南  到期(CNY)
			0 as wViet_CurExpired_CNY,

			--折現積分 --------------------------------------------------------				
			--澳門   折現積分(HKD)
			0 as wMacau_PointToCash_HKD,
			--澳門   折現積分(CNY)
			0 as wMacau_PointToCash_CNY,
			--馬尼拉 折現積分(HKD)
			0 as wPhilip_PointToCash_HKD,
			--馬尼拉 折現積分(CNY)
			0 as wPhilip_PointToCash_CNY,
			--馬尼拉 折現積分(PHP)
			0 as wPhilip_PointToCash_PHP,
			--越南   折現積分(HKD)
			0 as wViet_PointToCash_HKD,
			--越南   折現積分(CNY)
			0 as wViet_PointToCash_CNY,

			--殺分--------------------------------------------------------
			--澳門月息殺分(HKD)
			0 as wMacau_MthIntExpired_HKD,
			--澳門月息殺分(CNY)
			0 as wMacau_MthIntExpired_CNY,
			--馬尼拉電投殺分(HKD)
			0 as wPhilip_TeleExpired_HKD,
			--馬尼拉電投殺分(CNY)
			0 as wPhilip_TeleExpired_CNY,
			--澳洲殺分(CNY)
			0 as wAust_Expired_CNY,
			--澳洲殺分(AUD)
			0 as wAust_Expired_AUD
			
		FROM 
			dbo.eSettleTran esttr WITH (NOLOCK)		
		INNER JOIN 
			dbo.eSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo				
		WHERE 
			esttr.wYearMth = @pYearMth
			AND (esttr.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn='')		
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'BF_EXP', 'BF_EXP_CARD')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY 
			estds.wAgentCodeIn

	SELECT * FROM #sTranList AS stl;

	-- BF Settle
		;WITH cteBFPointSettle
		AS (
			SELECT ebts.wBFRID,
				SUM(ebts.wAmount) AS wTotSetAmt
			FROM dbo.eBFTranSettle ebts
			INNER JOIN dbo.eBFTran ebt
				ON ebt.RowID = ebts.wSettleRID
			INNER JOIN mSettlePeriod p
				ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
			WHERE ebt.wActionType = 'ADJ'
				AND ebt.wItemGrp = 'DRINK'
				AND p.wYear + p.wMonth <= @pYearMth
				AND ebts.wBFRID IN (
					SELECT ebt.RowID
					FROM dbo.eBFTran ebt
					INNER JOIN mSettlePeriod p
						ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
					INNER JOIN dbo.mSettlePeriod msp3
						ON msp3.wCompNo = ebt.wCompNo
							AND msp3.wCageCodeIn = ebt.wCageCodeIn
							AND msp3.wYear + msp3.wMonth = @pYearMth
					WHERE ebt.wItemGrp = 'DRINK'
						AND ebt.wActionType = ''
						AND ebt.wAgentCodeIn  in (Select wAgentCodeIn from #sTranList)
						AND ebt.wExpirePeriod = @sNextYearMth
						AND p.wYear + p.wMonth <= @pYearMth
						AND (
							ebt.wStatus = 'O'
							OR ebt.wLastSettleDate IS NULL
							OR (
								ebt.wStatus = 'C'
								AND ebt.wLastSettleDate > msp3.wEndDate
								)
							)
					)
			GROUP BY ebts.wBFRID
			)
		-- BF Point get
		insert into #sBFTranLst (wAgentCodeIn,	wMacau_NormalPoint_HKD,	wMacau_NormalPoint_CNY,	wMacau_MthIntPoint_HKD,	wMacau_MthIntPoint_CNY,	wPhilip_NormalPoint_HKD, wPhilip_NormalPoint_CNY,
								wPhilip_NormalPoint_PHP, wPhilip_TelePoint_HKD,	wPhilip_TelePoint_CNY, wAust_Point_CNY,	wAust_Point_AUD, wViet_Point_HKD, wViet_Point_CNY)
 		 SELECT ebt.wAgentCodeIn,			
			-- 澳門通用館(HKD)
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp=0 AND ISNULL(ebt.wPointType, 'NORMAL')='NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wMacau_NormalPoint_HKD,
			-- 澳門通用館(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp=0 AND ISNULL(ebt.wPointType, 'NORMAL')='NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wMacau_NormalPoint_CNY,
			-- 澳門月息(HKD)
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL')='MTHINT_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wMacau_MthIntPoint_HKD,
			-- 澳門月息(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL')='MTHINT_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wMacau_MthIntPoint_CNY,

			--馬尼拉通用館(HKD)
			SUM((CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL')='NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPhilip_NormalPoint_HKD,
			--馬尼拉通用館(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL')='NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPhilip_NormalPoint_CNY,
			--馬尼拉通用館(PHP)
			SUM((CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'PHP' AND ISNULL(ebt.wPointType, 'NORMAL')='NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPhilip_NormalPoint_PHP,

			--馬尼拉 電投(HKD)
			SUM((CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'HKD' AND ebt.wPointType='TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPhilip_TelePoint_HKD,
			--馬尼拉 電投(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'CNY' AND ebt.wPointType='TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPhilip_TelePoint_CNY,

			
			--澳洲(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_Point_CNY,
			--澳洲(AUD)
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_Point_AUD,

			--越南(HKD)
			SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'HKD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_Point_HKD,
			--越南(CNY)
			SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'CNY' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_Point_CNY				
		
		FROM dbo.eBFTran ebt with (nolock)
		INNER JOIN dbo.mCompany mc with (nolock)
				ON mc.wCompNo = ebt.wCompNo
		INNER JOIN dbo.mCage cg with (nolock)
				ON cg.wCageCodeIn = ebt.wCageCodeIn
		INNER JOIN dbo.mSettlePeriod msp with (nolock)
				ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
		INNER JOIN dbo.mSettlePeriod msp2 with (nolock)
			ON ebt.wPeriodCodeIn_Process = msp2.wPeriodCodeIn
		INNER JOIN dbo.mSettlePeriod msp3 with (nolock)
			ON msp3.wCompNo = ebt.wCompNo
				AND msp3.wCageCodeIn = ebt.wCageCodeIn
				AND msp3.wYear + msp3.wMonth = @pYearMth
		LEFT JOIN cteBFPointSettle csp
			ON csp.wBFRID = ebt.RowID
		WHERE ebt.wItemGrp = 'DRINK'
			AND ebt.wActionType = ''
			AND ebt.wAgentCodeIn in (Select wAgentCodeIn from #sTranList)
			AND ebt.wExpirePeriod = @sNextYearMth
			AND msp2.wYear + msp2.wMonth <= @pYearMth
			AND ebt.wExpirePeriod = @pYearMth
			AND (
				ebt.wStatus = 'O'
				OR ebt.wLastSettleDate IS NULL
				OR (
					ebt.wStatus = 'C'
					AND ebt.wLastSettleDate > msp3.wEndDate
					)
				)
		GROUP BY ebt.wAgentCodeIn
		
		
		--本月到期積分-------------------------------------------
		update t set			
			t.wMacau_CurExpired_HKD=b.wMacau_NormalPoint_HKD,			
			t.wMacau_CurExpired_CNY=b.wMacau_NormalPoint_CNY,			
			t.wMacau_CurExpired_MthInt_HKD=b.wMacau_MthIntPoint_HKD,			
			t.wMacau_CurExpired_MthInt_CNY=b.wMacau_MthIntPoint_CNY,			
			t.wPhilip_CurExpired_HKD=b.wPhilip_NormalPoint_HKD,			
			t.wPhilip_CurExpired_CNY=b.wPhilip_NormalPoint_CNY,			
			t.wPhilip_CurExpired_PHP=b.wPhilip_NormalPoint_PHP,			
			t.wPhilip_CurTeleExpired_HKD=b.wPhilip_TelePoint_HKD,			
			t.wPhilip_CurTeleExpired_CNY=b.wPhilip_TelePoint_CNY,			
			t.wAust_CurExpired_CNY=b.wAust_Point_CNY,			
			t.wAust_CurExpired_AUD=b.wAust_Point_AUD,			
			t.wViet_CurExpired_HKD=b.wViet_Point_HKD,			
			t.wViet_CurExpired_CNY=b.wViet_Point_CNY
		from 
			#sTranList t
		inner join 
			#sBFTranLst b on b.wAgentCodeIn=t.wAgentCodeIn


	-- Point to Cash
	insert into #sPointToCash (wAgentCodeIn,	wMacau_PointToCash_HKD,	wMacau_PointToCash_CNY,	wPhilip_PointToCash_HKD,	wPhilip_PointToCash_CNY,	wPhilip_PointToCash_PHP,	
								wViet_PointToCash_HKD,	wViet_PointToCash_CNY)
		select 
			estds.wAgentCodeIn,  
			sum((case when esttr.wLocationGrp in ('mac01') and estds.wCurrCode='HKD' then estds.wComm else 0 end)) as wMacau_PointToCash_HKD,
			sum((case when esttr.wLocationGrp in ('mac01') and estds.wCurrCode='CNY' then estds.wComm else 0 end)) as wMacau_PointToCash_CNY,		
			sum((case when esttr.wLocationGrp in ('philip02') and estds.wCurrCode='HKD' then estds.wComm else 0 end)) as wPhilip_PointToCash_HKD,
			sum((case when esttr.wLocationGrp in ('philip02') and estds.wCurrCode='CNY' then estds.wComm else 0 end)) as wPhilip_PointToCash_CNY,		
			sum((case when esttr.wLocationGrp in ('philip02') and estds.wCurrCode='PHP' then estds.wComm else 0 end)) as wPhilip_PointToCash_PHP,
			sum((case when esttr.wLocationGrp in ('viet01') and estds.wCurrCode='HKD' then estds.wComm else 0 end)) as wViet_PointToCash_HKD,
			sum((case when esttr.wLocationGrp in ('viet01') and estds.wCurrCode='CNY' then estds.wComm else 0 end)) as wViet_PointToCash_CNY
		FROM 
			dbo.eSettleTran esttr WITH (NOLOCK)		
		INNER JOIN 
			dbo.eSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo				
		WHERE 
			esttr.wYearMth = @pYearMth
			AND (esttr.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn='')		
			AND estds.wProcessType ='DrinkToCash' 
			AND estds.wTranType ='H_Paid'
		GROUP BY 
			estds.wAgentCodeIn

		--折現積分 --------------------------------------------------------	
		update t set			
			t.wMacau_PointToCash_HKD=p.wMacau_PointToCash_HKD,	
			t.wMacau_PointToCash_CNY=p.wMacau_PointToCash_CNY,	
			t.wPhilip_PointToCash_CNY=p.wPhilip_PointToCash_CNY,	
			t.wPhilip_PointToCash_PHP=p.wPhilip_PointToCash_PHP,	
			t.wViet_PointToCash_HKD=p.wViet_PointToCash_HKD,	
			t.wViet_PointToCash_CNY=p.wViet_PointToCash_CNY
		from 
			#sTranList t
		inner join 
			 #sPointToCash p on p.wAgentCodeIn=t.wAgentCodeIn
	
		--殺分--------------------------------------------------------
		insert into #sPointExpired (wAgentCodeIn,  wMacau_MthIntExpired_HKD, wMacau_MthIntExpired_CNY, wPhilip_TeleExpired_HKD,wPhilip_TeleExpired_CNY, wAust_Expired_CNY, wAust_Expired_AUD)
			select 
				estds.wAgentCodeIn,  
				sum((case when esttr.wLocationGrp in ('mac01') and estds.wCurrCode='HKD' and estds.wProcessType='MTHINT_POINT' then estds.wPoint else 0 end)) as wMacau_MthIntExpired_HKD,
				sum((case when esttr.wLocationGrp in ('mac01') and estds.wCurrCode='CNY' and estds.wProcessType='MTHINT_POINT' then estds.wPoint else 0 end)) as wMacau_MthIntExpired_CNY,
				sum((case when esttr.wLocationGrp in ('philip02') and estds.wCurrCode='HKD' and estds.wProcessType='BF_TELB_POINT' then estds.wPoint else 0 end)) as wPhilip_TeleExpired_HKD,
				sum((case when esttr.wLocationGrp in ('philip02') and estds.wCurrCode='CNY' and estds.wProcessType='BF_TELB_POINT' then estds.wPoint else 0 end)) as wPhilip_TeleExpired_CNY,			
				sum((case when esttr.wLocationGrp in ('aust01') and estds.wCurrCode='CNY' and estds.wProcessType='BF_TELB_POINT' then estds.wPoint else 0 end)) as wAust_Expired_CNY,
				sum((case when esttr.wLocationGrp in ('aust01') and estds.wCurrCode='AUD' and estds.wProcessType='BF_TELB_POINT' then estds.wPoint else 0 end)) as wAust_Expired_AUD
			FROM 
				dbo.eSettleTran esttr WITH (NOLOCK)		
			INNER JOIN 
				dbo.eSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
						AND estds.wAgentCodeIn = esttr.wAgentCodeIn
						AND estds.wSettleTranNo = esttr.wSettleTranNo				
			WHERE 
				esttr.wYearMth = @pYearMth
				AND (esttr.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn='')		
				AND estds.wProcessType ='DrinkToCash' 
				AND estds.wTranType ='H_PointExpire'
			GROUP BY 
				estds.wAgentCodeIn

		--殺分--------------------------------------------------------
		update t set
			t.wMacau_MthIntExpired_HKD=e.wMacau_MthIntExpired_HKD, 
			t.wMacau_MthIntExpired_CNY=e.wMacau_MthIntExpired_CNY,
			t.wPhilip_TeleExpired_HKD=e.wPhilip_TeleExpired_HKD,
			t.wPhilip_TeleExpired_CNY=e.wPhilip_TeleExpired_CNY, 
			t.wAust_Expired_CNY=e.wAust_Expired_CNY,
			t.wAust_Expired_AUD=e.wAust_Expired_AUD
		from 
			#sTranList t
		inner join 
			#sPointExpired e on e.wAgentCodeIn=t.wAgentCodeIn
	
	
	-- Return
	;with cteSubCard as (
		select wAgentCodeIn,
			max(case when isnull(wMainCardCodeIn,'')='' then wCardNo else '' end) as wMainCardNo			
		from 
			dbo.mAgentCard c with (nolock)
		where 
			c.wStatus='A'
		group by 
			c.wAgentCodeIn
	),
	cteAgentBal	AS (
		SELECT ab.wAgentCodeIn,
			wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
		FROM mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		INNER JOIN 
        	dbo.mCompany mc with (nolock) ON ab.wCompNo = mc.wCompNo
		INNER JOIN 
			dbo.mCage cg with (nolock) ON ab.wCageCodeIn = cg.wCageCodeIn
        INNER JOIN
        	(
				SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE (wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn='')
			) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		GROUP BY ab.wAgentCodeIn
	)
	Select 
		m.wAgentCodeIn, 
		m.wAgentCode, 
		m.wAgentCode_Old, 
		m.wAgentCode_Display,			--戶口
		m.wCName,						--姓名
		m.wEName,
		m.wCreateDate,	
		cast((case when isnull(bal.wCapitalAmt, 0)> 0  then N'是' else N'否' end) as nvarchar(10)) as wIsShareGrpDesc,		--股東 是/否
		m.wAccountType, 
		cast(l.wTitle as nvarchar(100)) as wAccountTypeDesc,	--身份
		agtype.wAgentType,
		cast(l2.wTitle as nvarchar(100)) as wAgentTypeDesc,	
		isnull(c.wMainCardNo, '') as  wMainCardNo,
		--Info
		wMacau_BFNonShare_HKD,
		wMacau_BFNonShare_CNY,
		wMacau_BFShare_HKD,
		wMacau_BFShare_CNY,
		wMacau_BFShare_MTHINT_HKD,
		wMacau_BFShare_MTHINT_CNY,
		wPhilip_BFShare_HKD,
		wPhilip_BFShare_CNY,
		wPhilip_BFShare_PHP,
		wPhilip_BFShare_TELEB_HKD,
		wPhilip_BFShare_TELEB_CNY,
		wPhilip_BFShare_TELEB_PHP,
		wAust_BFShare_CNY,
		wAust_BFShare_AUD,
		wViet_BFShare_HKD,
		wViet_BFShare_CNY,
		wMacau_CurExpired_HKD,
		wMacau_CurExpired_CNY,
		wMacau_CurExpired_MthInt_HKD,
		wMacau_CurExpired_MthInt_CNY,
		wPhilip_CurExpired_HKD,
		wPhilip_CurExpired_CNY,
		wPhilip_CurExpired_PHP,
		wPhilip_CurTeleExpired_HKD,
		wPhilip_CurTeleExpired_CNY,
		wAust_CurExpired_CNY,
		wAust_CurExpired_AUD,
		wViet_CurExpired_HKD,
		wViet_CurExpired_CNY,
		wMacau_PointToCash_HKD,
		wMacau_PointToCash_CNY,
		wPhilip_PointToCash_HKD,
		wPhilip_PointToCash_CNY,
		wPhilip_PointToCash_PHP,
		wViet_PointToCash_HKD,
		wViet_PointToCash_CNY,
		wMacau_MthIntExpired_HKD,
		wMacau_MthIntExpired_CNY,	
		wPhilip_TeleExpired_HKD,
		wPhilip_TeleExpired_CNY,
		wAust_Expired_CNY,
		wAust_Expired_AUD	
	from 
		#sTranList t
	inner join 
		dbo.mAgent m with (nolock) on m.wAgentCodeIn=t.wAgentCodeIn	
	left join 
		mLookUp l with (nolock) on l.wCode=m.wAccountType and l.wType='AGENT_ACCT_TYPE'
	left join 
		cteSubCard c on c.wAgentCodeIn =t.wAgentCodeIn
	left join
		#sAgentTypeLst agType on agType.wAgentCodeIn =t.wAgentCodeIn
	left join
		mLookUp l2 with (nolock) on l2.wCode=agType.wAgentType and l2.wType='AGENTTYPE'
	left join 
		cteAgentBal bal on bal.wAgentCodeIn=t.wAgentCodeIn
	where
		( @pLineGrp='' OR m.wLineGrp =@pLineGrp or m.wViewGrp = @pLineGrp) --20170515 R#30577 加上wLineGrp處理

	order by
		m.wSort1

	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
		DROP TABLE #sTranList
	IF OBJECT_ID('tempdb..#sBFTranLst') IS NOT NULL
		DROP TABLE #sBFTranLst	
	IF OBJECT_ID('tempdb..#sPointToCash') IS NOT NULL
		DROP TABLE #sPointToCash
	IF OBJECT_ID('tempdb..#sPointExpired') IS NOT NULL
		DROP TABLE #sPointExpired
	IF OBJECT_ID('tempdb..#sAgentTypeLst') IS NOT NULL
		DROP TABLE #sAgentTypeLst
		
END
GO
