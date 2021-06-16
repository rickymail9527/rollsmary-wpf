SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[CRM_GetExpDrink] (
	/*
		exec [apiGet].[CRM_GetExpDrink] '1000010180', '201510', 'macau'
		exec [apiGet].[CRM_GetExpDrink] '4000029818', ''
	*/
	@pAgentCodeIn VARCHAR(14) = '1000010180',
	@pYearMth VARCHAR(6),
	@pLocation VARCHAR(50) = 'macau'
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- Get Current Date of Shift----------------------------------------------------------------------------------------------------
	DECLARE @sCutOffDate DATETIME
	DECLARE @sYearMth VARCHAR(6)
	--DECLARE @sLocationGrp VARCHAR(15) = ''
	
	-- dbml
	/*
	declare @sRtnLst Table
	(
		wCurrCode varchar(3),
		wDrinkShare numeric(18,4),
		wDrinkNonShare numeric(18,4),
		wBonusPoints numeric(18,4)
	)
	Select * from @sRtnLst
	return
	*/

	IF @pYearMth != ''
	BEGIN	
		SET @sYearMth = @pYearMth
	END
	ELSE BEGIN
		--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
		SET @sCutOffDate = CONVERT(DATE, Getdate())

		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + Right('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)),2)
		--SELECT @sYearMth
		-- ###### testing purpose
		IF @@SERVERNAME = 'V2-DB01' 
		BEGIN
			SET @sYearMth = '201406'
		END
		ELSE IF @@SERVERNAME='DATACD-RLXDBUAT'
			SET @sYearMth = '201511'
	END
	
	CREATE TABLE #sFoodDrinkLst		 
	(
		RowID				bigint,
		wAgentCodeIn		varchar(14),
		wShareGrp			nvarchar(18),
		wAgentCode			nvarchar(20),
		wAgentCName			nvarchar(30),
		wSettleTranNo		varchar(14),
		wSortID				varchar(10),
		wType				varchar(20),
		wLocationGrp		varchar(15),
		wLocationGrpName	nvarchar(50),
		wHKD				numeric(22,4),
		wHKD_NonShare		numeric(22,4),
		wCNY				numeric(22,4),
		wPHP				numeric(22,4),
		wAUD				numeric(22,4),
		wKRW				numeric(22,4),
		wDnHKD				numeric(22,4),
		wDnCNY				numeric(22,4),
		wDnPHP				numeric(22,4),
		wDnAUD				numeric(22,4),
		wDnKRW				numeric(22,4)
	)
	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	)
	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

	insert into #sFoodDrinkLst (RowID,	wAgentCodeIn,	wShareGrp,	wAgentCode, wAgentCName,
								wSettleTranNo,	wSortID, wType,	wLocationGrp,	wLocationGrpName,
								wHKD,	wHKD_NonShare,	wCNY, wPHP,	wAUD, wKRW,	wDnHKD,	wDnCNY,
								wDnPHP,	wDnAUD,	wDnKRW)
		exec spq.GetFoodDrinkBalSummary @sYearMth, @pAgentCodeIn, ''

	;With cteDrink AS
	(
		Select 'HKD' as wCurrCode, wHKD as wDrinkShare, wHKD_NonShare as wDrinkNonShare	from #sFoodDrinkLst where wType='Total'
		union all
		Select 'CNY' as wCurrCode, wCNY as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Total' 
		union all
		Select 'PHP' as wCurrCode, wPHP as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Total' 
		union all
		Select 'AUD' as wCurrCode, wAUD as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Total'
		union all
		Select 'KRW' as wCurrCode, wKRW as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Total'
		
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Bonus Points
	cteBonusPoint AS
	(
		Select 'HKD' as wCurrCode, wHKD as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Bonus'
		union all 
		Select 'HKD' as wCurrCode, 0 as wDrinkShare,	wHKD_NonShare as wDrinkNonShare from #sFoodDrinkLst where wType='Bonus'
		union all
		Select 'CNY' as wCurrCode, wCNY as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Bonus'
		union all
		Select 'PHP' as wCurrCode, wPHP as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Bonus' 
		union all
		Select 'AUD' as wCurrCode, wAUD as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Bonus'
		union all
		Select 'KRW' as wCurrCode, wKRW as wDrinkShare, 0 as wDrinkNonShare	from #sFoodDrinkLst where wType='Bonus'
	)	
	SELECT 
			rn.wCurrCode,
			ISNULL(wDrinkShare,0) AS wDrinkShare,
			ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			ISNULL(wBonusPoint, 0) AS wBonusPoints
	FROM
		(
			SELECT  cl.wCurrCode, 			
					d.wDrinkShare, d.wDrinkNonShare, 
					(bp.wDrinkShare+bp.wDrinkNonShare) as wBonusPoint
			FROM 
				@sCurrLst cl 
				LEFT JOIN cteDrink AS d ON cl.wCurrCode = d.wCurrCode
				LEFT JOIN cteBonusPoint AS bp ON cl.wCurrCode = bp.wCurrCode
		) rn
	where (rn.wDrinkShare<>0 or rn.wDrinkNonShare<>0 or rn.wBonusPoint<>0)
	
	IF OBJECT_ID('tempdb..#sFoodDrinkLst') IS NOT NULL
		DROP TABLE #sFoodDrinkLst

	/*
	--------------------------------------------------------------------------------------------------------------
	--Bonus Points
	Declare @sBonusPoints NUMERIC (18,4) = 0
	DECLARE @sLocationGrp VARCHAR(15) = ''
	
	SELECT @sLocationGrp = wLocationGrp FROM mCompany WHERE wLocation = @pLocation

	SELECT @sBonusPoints = SUM(wPoints)
	FROM vwBonusPoints WHERE wAgentCodeIn = @pAgentCodeIn and wYearMth = @sYearMth and (@sLocationGrp = '' or @sLocationGrp = 'mac01')

	SELECT 
		eacdd.wCurr AS wCurrCode,
		eacdd.wFxRateCurrToLocal,
		eacdd.wFxRateDivideCurrToLocal,
		sum(eacdd.wDrinkShareOrg) AS wDrinkShareOrg,
		sum(eacdd.wDrinkShare) AS wDrinkShare,
		sum(eacdd.wDrinkNonShareOrg) AS wDrinkNonShareOrg,
		sum(eacdd.wDrinkNonShare) AS wDrinkNonShare,
		sum(eacdd.wCommOrg) AS wCommOrg,
		sum(eacdd.wComm) AS wComm,
		CASE WHEN eacdd.wCurr = 'HKD' THEN @sBonusPoints ELSE 0 END AS wBonusPoints
		--CASE WHEN ROW_NUMBER() OVER (
		--		ORDER BY eacdd.wCurr
		--		) = 1 THEN @sBonusPoints ELSE 0 END AS wBonusPoint
	FROM dbo.eAgentCommDrinkDtl eacdd
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = eacdd.wCompNo
	WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		AND eacdd.wYearMth = @sYearMth
		AND mc.wLocation = @pLocation
	GROUP BY eacdd.wCurr,
		eacdd.wFxRateCurrToLocal,
		eacdd.wFxRateDivideCurrToLocal
	*/
	/*
	DECLARE
    	@sAgentCodeIn varchar(14)
	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	)
	CREATE TABLE #sDrinkList 
    (	
		RowID int,
		wExpAmount NUMERIC(18,4) default 0,	
		wCardExpAmountInt NUMERIC(18,4) default 0,	
		wCardExpAmountExt NUMERIC(18,4) default 0,	
		wBFExpAmount	 NUMERIC(18,4) default 0,
		wBFDrinkAmount	 NUMERIC(18,4) default 0,
		wDrinkShareAmount	NUMERIC(18,4) default 0,
		wDrinkNonShareAmount NUMERIC(18,4) default 0,	
		wCommAmount	 NUMERIC(18,4) default 0,
		wBonusPoints NUMERIC(18,4) default 0,
		wCurrCode varchar(3),
		wCurrFDShareAmt NUMERIC(18,4) default 0,
		wNextFDShareAmt NUMERIC(18,4) default 0,
		wCurrFDNonShareAmt NUMERIC(18,4) default 0,
		wNextFDNonShareAmt NUMERIC(18,4) default 0				
    );
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')
	
	SET @sAgentCodeIn = @pAgentCodeIn
	
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	declare @sLocationGrp varchar(15), @sCurrCode varchar(3)
	DECLARE cur1 CURSOR LOCAL FOR
		SELECT wLocationGrp , wCurrCode   
		FROM mCompany WITH (nolock) 
		WHERE wStatus='A' 
		GROUP BY wLocationGrp , wCurrCode 
	OPEN cur1
	FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		insert into #sDrinkList (RowID,	wExpAmount,	wCardExpAmountInt,	wCardExpAmountExt,	wBFExpAmount, wBFDrinkAmount,	
									wDrinkShareAmount,	wDrinkNonShareAmount,	wCommAmount, wBonusPoints)
				exec dbo.spqGetFoodDrinkBalByDrinkGrp @sAgentCodeIn, 0, @sYearMth, @sLocationGrp

			update s  set s.wCurrCode=@sCurrCode 
				from #sDrinkList s where isnull(wCurrCode,'') =''
		FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	END
	CLOSE cur1
	DEALLOCATE cur1	
		-- Share Point

	update e set 
			 wCurrFDShareAmt = wBFDrinkAmount,
			 wNextFDShareAmt = wBFDrinkAmount + wDrinkShareAmount,
			 wBonusPoints = (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)>0

	update e set 
				wCurrFDShareAmt = wBFDrinkAmount - wExpAmount - wCardExpAmountInt - wCardExpAmountExt + wBonusPoints,
				wNextFDShareAmt = wBFDrinkAmount + wDrinkShareAmount - wExpAmount - wCardExpAmountInt - wCardExpAmountExt + wBonusPoints
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)<=0

	update e set 
				wBonusPoints = 0
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)<=0

	-- Non-Share Point
	update e set 
				wCurrFDNonShareAmt = wBFDrinkAmount,
				wNextFDNonShareAmt = wBFDrinkAmount + wDrinkNonShareAmount
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)>0

	update e set
				wCurrFDNonShareAmt = wBFDrinkAmount - wExpAmount + wBonusPoints,
				wNextFDNonShareAmt = wBFDrinkAmount + wDrinkNonShareAmount - wExpAmount + wBonusPoints
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)<=0

	update e set
				 wBonusPoints = 0
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)<=0

	update e set
			wCommAmount= wCommAmount - wBFExpAmount
    from #sDrinkList e
	
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Drink (Share), Drink (Not Share)
	;With cteDrink AS
	(
		Select @sAgentCodeIn as wAgentCodeIn,  wCurrCode, 
				sum((case when RowID=0 then wNextFDShareAmt else 0 end)) as wDrinkShare,
				sum((case when RowID=1 then wNextFDNonShareAmt else 0 end)) as wDrinkNonShare,
				sum(wCommAmount) as wComm		
		from #sDrinkList 
		group by wCurrCode 
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Bonus Points
	cteBonusPoint AS
	(
		SELECT bp.wAgentCodeIn, 
			   cp.wCurr AS wCurrCode,
			   SUM(wPoints) AS wBonusPoint
		FROM vwBonusPoints bp
        LEFT JOIN
        	mCompany c ON bp.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr
		WHERE wAgentCodeIn = @sAgentCodeIn
			AND wYearMth = @sYearMth - 1
		GROUP BY bp.wAgentCodeIn, cp.wCurr
	)	
	SELECT 
			rn.wCurrCode,
			cast(0 as numeric(12,6)) as wFxRateCurrToLocal,
			cast(0 as numeric(12,6)) as wFxRateDivideCurrToLocal,
			cast(0 as numeric(18,4)) as wDrinkShareOrg,
			ISNULL(wDrinkShare,0) AS wDrinkShare,
			cast(0 as numeric(18,4)) as wDrinkNonShareOrg,		
			ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			cast(0 as numeric(18,4)) as wCommOrg,
			ISNULL(wComm, 0) AS wComm,
			ISNULL(wBonusPoint, 0) AS wBonusPoints
	FROM
		(
			SELECT  cl.wCurrCode, 			
					d.wDrinkShare, d.wDrinkNonShare, d.wComm, 
					bp.wBonusPoint
			FROM 
				@sCurrLst cl 
				LEFT JOIN cteDrink AS d ON cl.wCurrCode = d.wCurrCode
				LEFT JOIN cteBonusPoint AS bp ON cl.wCurrCode = bp.wCurrCode
		) rn
	where (rn.wDrinkShare<>0 or rn.wDrinkNonShare<>0 or rn.wBonusPoint<>0)
	*/

	
END
GO
GRANT EXECUTE ON  [apiGet].[CRM_GetExpDrink] TO [ITUserSU]
GO
