
CREATE PROCEDURE  [apiGet].[SUN_GetAgentPoint]
(	
	/*
	Uo Apps 2015, 
	1.10   Get Agent Point Summary (積分概況)
	*/

	-- exec  [apiGet].[SUN_GetAgentPoint] '4000029818', '201612'
	
	@pAgentCodeIn		varchar(14),
	@pYearMth			varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(   	
	--	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate type
	--	wCurrCode				VARCHAR(3),							-- 貨幣					
	--	wShareNetPoint			numeric(18,4) default(0),
	--	wSharePoint				numeric(18,4) default(0),
	--	wShareCurrentExp		numeric(18,4) default(0),
	--	wShareBFExp				numeric(18,4) default(0),
	--	wNonShareNetPoint		numeric(18,4) default(0),
	--	wNonSharePoint			numeric(18,4) default(0),
	--	wNonShareCurrentExp		numeric(18,4) default(0),
	--	wNonShareBFExp			numeric(18,4) default(0)
 --   );
	--select * from @sRtnLst
	--return


	CREATE TABLE #sTranList (
		wAgentCodeIn		VARCHAR(14),
		wCurrCode			VARCHAR(3),
		wSharePoint			NUMERIC(18, 4) DEFAULT(0),
		wNonSharePoint		NUMERIC(18, 4) DEFAULT(0),
		wShareBFExp  		NUMERIC(18, 4) DEFAULT(0),
		wNonShareBFExp		NUMERIC(18, 4) DEFAULT(0),
		wShareCurrentExp	NUMERIC(18, 4) DEFAULT(0),
		wNonShareCurrentExp NUMERIC(18, 4) DEFAULT(0),
		wNonShareNetPoint	NUMERIC(18, 4) DEFAULT(0),
		wShareNetPoint		NUMERIC(18, 4) DEFAULT(0)		
	)

	----------------------------------------------------------------------
	-- Trans List
	----------------------------------------------------------------------
	insert into #sTranList 
			(wAgentCodeIn, wCurrCode, wSharePoint, wNonSharePoint, wShareBFExp, wNonShareBFExp, wShareCurrentExp, wNonShareCurrentExp, wNonShareNetPoint, wShareNetPoint)		
		SELECT estds.wAgentCodeIn, estds.wCurrCode,
			--共用積分(共用)
			sum((CASE WHEN  estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT') and estds.wDrinkGrp = '0' 
					  THEN estds.wPoint ELSE 0 END)) AS wShare,		
			--永利積分
			sum((CASE WHEN  estds.wProcessType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') and estds.wDrinkGrp = '1' 
					  THEN estds.wPoint ELSE 0 END)) AS wNonShare,				
			--欠前消費(共用)	
			sum((CASE WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD' ) and estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
					  WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD' ) and estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					  ELSE 0 END)) AS wBFExp_Share,
			--欠前消費(永利)
			sum((CASE WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD' ) and estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
					  WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD' ) and estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					  ELSE 0 END)) AS wBFExp_NonShare,
			--本月消費(共用)
			sum((CASE WHEN estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP') and estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
					  WHEN estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' ) and estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					  ELSE 0 END)) AS wCurExp_Share,
			--本月消費(永利)
			sum((CASE WHEN estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' ) and estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
					  WHEN estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' ) and estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					  ELSE 0 END)) AS wCurExp_NonShare,
			0 as wNonShareNetPoint, 
			0 as wShareNetPoint							  				  		
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT',
									   'BF_EXP', 'BF_EXP_CARD' , 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP'
									   )
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			 estds.wCurrCode
	
	
	-- Update Net. Balance
	update s set
		s.wShareNetPoint =s.wSharePoint - s.wShareCurrentExp -s.wShareBFExp,
		s.wNonShareNetPoint =s.wNonSharePoint - s.wNonShareCurrentExp -s.wNonShareBFExp	
	from #sTranList s


	-- Return
	Select 
		'TT_CURRENCY' as wCurrCode_TT,
		wCurrCode, wShareNetPoint, wSharePoint,	wShareCurrentExp, wShareBFExp, wNonShareNetPoint, wNonSharePoint, wNonShareCurrentExp, wNonShareBFExp
	from 
		#sTranList
	order by
		wCurrCode

	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
		DROP TABLE #sTranList

END