SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	食津累數跟進
*/
CREATE PROCEDURE [spq].[GetBFControlLst]
(
	/*
		-- Manager
		exec dbo.spqGetBFControlLst 'H', '', 'DRINK', 0, 'Y'
		exec dbo.spqGetBFControlLst 'H', '1000029911', 'DRINK', 0, 'Y'
		-- Staff
		exec dbo.spqGetBFControlLst 'H','', 'DRINK', 10, 'N'
		exec dbo.spqGetBFControlLst 'H', '1000029911', 'DRINK', 0, 'N'
		-- popup
		exec dbo.spqGetBFControlLst 'D', '1000029911', 'DRINK', 0, 'Y'

		EXEC [spq].[GetBFControlLst] 'D', '1000029911', 'DRINK', 0, 'Y'
	*/
	@pRecType			as			CHAR(1),
	@pAgentCodeIn	    as			VARCHAR(14) = null,
	@pItemGrp			as			VARCHAR(15) = 'DRINK',
	@pAssignedCompNo	as			INT,
	@pIsMgr				as			CHAR(1) = 'N'
)
AS
BEGIN	
	SET NOCOUNT ON;

	CREATE TABLE #rtnLst
	(
			RecType						CHAR(1),
			wAgentSort					BIGINT,
			RowID						BIGINT,
			wCompNo						INT,
			wCompCName					NVARCHAR(30) ,
			wCageCodeIn					VARCHAR(10),
			wAgentCodeIn				VARCHAR(14), 
			wAssignedCompNo				INT,
			wAssignedCompCName			NVARCHAR(30) ,
			wAgentCode					NVARCHAR(20) ,
			wAgentCName					NVARCHAR(50) ,
			wAgentCode_Display			NVARCHAR(40) ,
			wTelSMS						VARCHAR(200),

			wItemGrp					VARCHAR(15),		-- 'DRINK' 食津
			wBonusPoints				NUMERIC(18,4),
			wYearMth					VARCHAR(6),
			wExpirePeriod				VARCHAR(6),
			wDrink_S					NUMERIC(18,4) DEFAULT 0, --食津累數 共用
			wDrink_NS					NUMERIC(18,4) DEFAULT 0, --食津累數 非共用
			wBFDrinkOutstand_S			NUMERIC(18,4) DEFAULT 0, --食津餘額 共用
			wBFDrinkOutstand_NS			NUMERIC(18,4) DEFAULT 0, --食津餘額 非共用
			wDrinkBal_S					NUMERIC(18,4) DEFAULT 0, --當月津貼餘額 共用
			wDrinkBal_NS				NUMERIC(18,4) DEFAULT 0, --當月津貼餘額 非共用
			
			wRemark						NVARCHAR(1000),
			wHistory					NVARCHAR(1000),
			wResponse					VARCHAR(20),
			wNotifyDateTime				DATETIME2(7),
			
			wStartDate					DATETIME2(7),--------+++++++++++++++++++++++++++++
			wEndDate					DATETIME2(7),
			wUpdDt						DATETIME2(7),

			wManageBy					BIGINT,
			wManageByCName				NVARCHAR(30),
			wStartBy					BIGINT,
			wStartByCName				NVARCHAR(30),
			wEndBy						BIGINT,
			wEndByCName					NVARCHAR(30),
			wUpdBy						BIGINT,
			wUpdCName					NVARCHAR(30),

			wSort1						NVARCHAR(20),
			wSort2						NVARCHAR(20),
			wSort3						NVARCHAR(20),
			wManagerMode				VARCHAR(5)
	)

	CREATE TABLE #cLst
	(
		wRefRowID			BIGINT,   -- RowID of eBFControl
		wAgentCodeIn		VARCHAR(14),
		wAssignedCompNo		INT,      -- Manager assign to which cage can edit
		wRemark				NVARCHAR(1000),
		wHistory			NVARCHAR(1000),
		wResponse			VARCHAR(20),
		wCurDateTime		DATETIME,
		wStartDate			DATETIME2(7),
		wEndDate			DATETIME2(7),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME,
		wManageBy			BIGINT,
		wStartBy			BIGINT,
		wEndBy				BIGINT,
		wNotifyDateTime		DATETIME2(7)
	)

	CREATE TABLE #commLst
	(
		wCompNo					INT,
		wAgentCode				NVARCHAR(20) ,
		wlvlAgentCodeIn			VARCHAR(14),
		wComm					NUMERIC(18,4) DEFAULT 0,
		wBFDrinkShare			NUMERIC(18,4) DEFAULT 0,
		wBFDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		wDrinkShare				NUMERIC(18,4) DEFAULT 0,
		wDrinkNonShare			NUMERIC(18,4) DEFAULT 0,
		wExpense				NUMERIC(18,4) DEFAULT 0,
		wExpenseC				NUMERIC(18,4) DEFAULT 0
	)


	CREATE TABLE #expLst
	(
		wAgentCodeIn			VARCHAR(14),
		wExp_S					NUMERIC(18,4) DEFAULT 0, --當月消費 共用
		wExp_NS					NUMERIC(18,4) DEFAULT 0, --當月消費 非共用
		wDrink_S				NUMERIC(18,4) DEFAULT 0, --當月食津總計 共用
		wDrink_NS				NUMERIC(18,4) DEFAULT 0, --當月食津總計 非共用
		wCardInt				NUMERIC(18,4) DEFAULT 0, --卡消費 內
		wCardExt				NUMERIC(18,4) DEFAULT 0, --卡消費 外
		wBonusPoints			NUMERIC(18,4) DEFAULT 0, --積分
	)

	---------------------------------------------------------------------
    DECLARE @sCutOffDate			DATETIME
	DECLARE @sYearMth				VARCHAR(6),
			@sYear					VARCHAR(4),
			@sMonth					VARCHAR(2)
    DECLARE @sDefaultMainCompNo		INT,
			@sDefaultMainCageCodeIn	VARCHAR(14)
	
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	

	SELECT @sDefaultMainCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'

	--SELECT @sYearMth=wYear+wMonth 
	--FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate

		;WITH cteAllCompShift AS (
			SELECT ecs.RowID, ecs.wCompNo, ecs.wCageCodeIn, ecs.wDate, ecs.wShift FROM dbo.eCompShift AS ecs
			UNION ALL
			SELECT vcs.RowID, vcs.wCompNo, vcs.wCageCodeIn, vcs.wDate, vcs.wShift FROM arch.vwCompShift AS vcs
		)
	    Select @sYearMth = ISNULL((
						 SELECT
							   p.wYear + p.wMonth
						 FROM
							   (SELECT TOP 1
									 cteAllCompShift.wCompNo,
									 cteAllCompShift.wCageCodeIn,
									 cteAllCompShift.wDate,
									 cteAllCompShift.wShift
							    FROM cteAllCompShift
							    WHERE cteAllCompShift.wCompNo = @sDefaultMainCompNo
								AND cteAllCompShift.wCageCodeIn = @sDefaultMainCageCodeIn
							    ORDER BY
									   cteAllCompShift.wDate DESC, cteAllCompShift.wShift DESC) e
							   LEFT JOIN dbo.mSettlePeriod p
							   ON p.wCompNo = e.wCompNo
							   AND p.wCageCodeIn = e.wCageCodeIn
							  AND e.wDate BETWEEN p.wStartDate AND p.wEndDate), '')
	-- v2db testing, only 201405 has value atm
	SET @sYearMth = '201405'
	SET @sYear = SUBSTRING(@sYearMth, 1,4)
	SET @sMonth = SUBSTRING(@sYearMth, 5,2)
	--select @sYearMth, @sYear, @sMonth; return;
	IF @pAgentCodeIn is null BEGIN SET @pAgentCodeIn = '' END 
	---- manager must return the whole list in order to START / END, so cannot filter 
	--IF (@pIsMgr = 'Y' AND @pRecType = 'H')
	--BEGIN
	--	SET @pAgentCodeIn = ''; SET @pAgentCName = ''; SET @pResponse = ''; SET @pRemark = '';
	--END 

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBFTran VARCHAR(1),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eBFTran';
	SET @sDateTime = CONCAT(@sYear, @sMonth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBFTran OUTPUT; 	

	SET @sTable = 'eExpTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT; 	
	---------------------------------------------------------------------
	-- import BFDrink

    CREATE TABLE #sBFDrinkLst
    (	
		wAgentCode nvarchar(20),
		wAgentName nvarchar(30),
		wCompCName nvarchar(30),
		wInAmtShare NUMERIC(18,4) default 0,
		wInAmtNonShare NUMERIC(18,4) default 0,
		wTotSetAmtShare NUMERIC(18,4) default 0,
		wTotSetAmtNonShare NUMERIC(18,4) default 0,
		wBalShare NUMERIC(18,4) default 0,
		wBalNonShare NUMERIC(18,4) default 0,
		wYearMth VARCHAR(6),
		wExpirePeriod VARCHAR(6),
		wRemark nvarchar(150),
		wAgentCode_Display nvarchar(40),
		wCurrCode varchar(3) NULL DEFAULT '',
		wLocationGrp varchar(15)
    );	
    
	INSERT INTO #sBFDrinkLst exec dbo.spqGetFoodDrinkBF 0, @pAgentCodeIn, @sYear, @sMonth, '', 'N', 'N', '', 'mac01';

	ALTER TABLE #sBFDrinkLst ADD wAgentCodeIn VARCHAR(14), 
								wSort1 VARCHAR(20), 
								wSort2 VARCHAR(20), 
								wSort3 VARCHAR(20),
								wCompNo INT

	UPDATE #sBFDrinkLst SET wAgentCodeIn = m.wAgentCodeIn, wSort1 = m.wSort1, wSort2 = m.wSort2, wSort3 = m.wSort3, wCompNo= m.wCompNo
			FROM #sBFDrinkLst tmp INNER JOIN dbo.mAgent m ON m.wAgentCode = tmp.wAgentCode

	--SELECT * from #sBFDrinkLst;
	---------------------------------------------------------------------------------- 
	/* Insert new records exists in eBFTran not in eBFControl */ 

	;WITH cteAllBFTran AS (
				    SELECT ebt.wAgentCodeIn, ebt.wCompNo, ebt.wCageCodeIn, ebt.wItemGrp, ebt.wExpirePeriod FROM dbo.eBFTran AS ebt
				    UNION ALL
				    SELECT vbt.wAgentCodeIn, vbt.wCompNo, vbt.wCageCodeIn, vbt.wItemGrp, vbt.wExpirePeriod FROM arch.vwBFTran AS vbt WHERE @sUseArcheBFTran = 'Y'
				)
	INSERT INTO dbo.eBFControl (wAgentCodeIn, wCompNo, wCageCodeIn, wItemGrp, wCrtBy, wCurDateTime)
		SELECT bf.wAgentCodeIn, MAX(bf.wCompNo) as wCompNo, MAX(bf.wCageCodeIn) as wCageCodIn, @pItemGrp as wItemGrp, 1000000001 as wCrtBy, GETDATE() as wCurDateTime 
			from cteAllBFTran bf
			where
				wItemGrp = @pItemGrp
			AND 
				bf.wExpirePeriod >= @sYearMth
			AND
				bf.wAgentCodeIn not in (
										SELECT distinct wAgentCodeIn from dbo.eBFControl where wEndDate is null
									) 
			GROUP BY
				bf.wAgentCodeIn
			ORDER BY bf.wAgentCodeIn

    ---------------------------------------------------------------------
	IF (@pIsMgr = 'Y')
		BEGIN -- Manager can see all
			INSERT INTO #cLst
				select RowID, wAgentCodeIn, wAssignedCompNo, wRemark, wHistory, wResponse, wCurDateTime, wStartDate, wEndDate, wUpdBy, wUpdDt, wManageBy, wStartBy, wEndBy, wNotifyDateTime
				from dbo.eBFControl
				where wEndDate is null
					AND	(@pAgentCodeIn = '' or @pAgentCodeIn = wAgentCodeIn)
		END
		ELSE
		BEGIN -- Staffs only see those assigned to their cage
			INSERT INTO #cLst
				select RowID, wAgentCodeIn, wAssignedCompNo, wRemark, wHistory, wResponse, wCurDateTime, wStartDate, wEndDate, wUpdBy, wUpdDt, wManageBy, wStartBy, wEndBy, wNotifyDateTime
				from dbo.eBFControl
				where wEndDate is null
					AND wStartDate is not null 
					AND @pAssignedCompNo = wAssignedCompNo
					AND	(@pAgentCodeIn = '' or @pAgentCodeIn = wAgentCodeIn)
		END
	--select * from #cLst;

	---------------------------------------------------------------------
	/************* HEADER for UI *************/
	IF @pRecType = 'H'
	BEGIN
		/* commLst, only for calculate current commDrink */
		INSERT INTO #commLst 
			EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @pAgentCodeIn, '', 'Y', 'Y', 'Y', '', 'mac01'
		DELETE FROM #commLst WHERE wlvlAgentCodeIn NOT IN
			(SELECT wAgentCodeIn FROM #cLst)
		--SELECT * FROM #commLst;
		-- EXEC spqGetAgentCommDrink 0, '201405', '1000029911', '', 'Y', 'Y', 'Y', '', 'mac01'
		-----------------------------------------------------------------------
		/* Expense */
		
		;WITH cteAllExpTran AS (
		  SELECT eet.wAgentCodeIn, eet.wExpGroup, eet.wAmount, eet.wExpType, eet.wPeriodCodeIn, eet.wCompNo, eet.wCardCodeIn, eet.wDeductType FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wAgentCodeIn, vet.wExpGroup, vet.wAmount, vet.wExpType, vet.wPeriodCodeIn, vet.wCompNo, vet.wCardCodeIn, vet.wDeductType FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
		),
		cteBonusPoints AS (
			SELECT wAgentCodeIn
				,SUM(wPoints) as wBonusPoints
			FROM dbo.vwBonusPoints
			WHERE wExpireDate >= GETDATE()
				AND (@pAgentCodeIn = '' or @pAgentCodeIn = wAgentCodeIn)
			GROUP BY wAgentCodeIn
		)
		INSERT INTO #expLst (wAgentCodeIn, wExp_S, wExp_NS, wCardInt, wCardExt, wBonusPoints, wDrink_S, wDrink_NS)
		SELECT 
				tmp.wAgentCodeIn,
				SUM(CASE WHEN tmp.wExpGroup != 'UO' AND c.wDrinkGrp = 0 THEN tmp.wAmount ELSE 0 END) AS wExp_S,
				SUM(CASE WHEN tmp.wExpGroup != 'UO' AND c.wDrinkGrp = 1 THEN tmp.wAmount ELSE 0 END) AS wExp_NS,
				SUM(CASE WHEN tmp.wExpGroup = 'UO' AND tmp.wExpType ='I' THEN tmp.wAmount ELSE 0 END) AS wCardInt,
				SUM(CASE WHEN tmp.wExpGroup = 'UO' AND tmp.wExpType ='E' THEN tmp.wAmount ELSE 0 END) AS wCardExt,
				MAX(ISNULL(bp.wBonusPoints, 0)) as wBonusPoints,
				MAX(ISNULL(dk.wDrink_S, 0)) as wDrink_S,
				MAX(ISNULL(dk.wDrink_NS, 0)) as wDrink_NS
			 FROM dbo.mSettlePeriod s 
				INNER JOIN cteAllExpTran tmp on tmp.wPeriodCodeIn=s.wPeriodCodeIn
				INNER JOIN dbo.mCompany c on tmp.wCompNo=c.wCompNo
				INNER JOIN #cLst ct on tmp.wAgentCodeIn = ct.wAgentCodeIn
				LEFT JOIN dbo.mAgentCard mac on tmp.wCardCodeIn = mac.wCardCodeIn and tmp.wAgentCodeIn = mac.wAgentCodeIn
				LEFT JOIN cteBonusPoints bp on tmp.wAgentCodeIn = bp.wAgentCodeIn
				LEFT JOIN (
					SELECT wlvlAgentCodeIn AS wAgentCodeIn,
						   SUM(wDrinkShare) AS wDrink_S,
						   SUM(wDrinkNonShare) AS wDrink_NS
							FROM #commLst
						GROUP by wlvlAgentCodeIn
				)  dk on tmp.wAgentCodeIn = dk.wAgentCodeIn
			 WHERE	
        			s.wYear=@sYear And s.wMonth=@sMonth
				AND
					isnull(tmp.wDeductType, '') !='X' 
				AND
					(c.wLocationGrp = 'mac01')
				AND 
					(@pAgentCodeIn = '' or @pAgentCodeIn = tmp.wAgentCodeIn)
			GROUP BY
				tmp.wAgentCodeIn

		--select * from #expLst;
		-----------------------------------------------------------------------
		;WITH cteLatestRemark AS (
			SELECT wAgentCodeIn
				,wResponse
				,wRemark
				,wNotifyDateTime
				,wEndDate
				,ROW_NUMBER() OVER(PARTITION BY wAgentCodeIn
									ORDER BY wUpdDt DESC) AS seq
			FROM dbo.eBFControl
			WHERE wRemark is not null or wResponse is not null
		)
			INSERT INTO #rtnLst
			SELECT
				'H' as RecType,
				ROW_NUMBER() over( order by ag.wSort1,ag.wSort2,ag.wSort3) as wAgentSort,
				MAX(bc.wRefRowID) as RowID,
				MAX(bf.wCompNo) as wCompNo,
				MAX(comp.wCName) as wCompCName,
				null as wCageCodeIn, -- not used
				bc.wAgentCodeIn, 
				MAX(bc.wAssignedCompNo) as wAssignedCompNo,
				MAX(acomp.wCName) as wAssignedCompCName,
				MAX(ag.wAgentCode) as wAgentCode, 
				MAX(ag.wCName) as wAgentCName,  
				MAX(ag.wAgentCode_Display) as wAgentCode_Display,
				MAX(ag.wTelSMS) as wTelSMS,

				null as wItemGrp, -- not used
				MAX(isnull(exp.wBonusPoints, 0)) as wBonusPoints,
				null as wYearMth,
				null as wExpirePeriod,
				MAX(ISNULL(exp.wDrink_S, 0)) as wDrink_S,
				MAX(ISNULL(exp.wDrink_NS, 0)) as wDrink_NS,
				wBFDrinkOutstand_S = CASE WHEN MAX(exp.wBonusPoints - exp.wExp_S - exp.wCardInt - exp.wCardExt) >= 0 THEN SUM(ISNULL(bf.wBalShare, 0))
									ELSE SUM(ISNULL(bf.wBalShare, 0)) - MAX(exp.wExp_S - exp.wCardInt - exp.wCardExt + exp.wBonusPoints) END,
				wBFDrinkOutstand_NS = CASE WHEN MAX(exp.wBonusPoints - exp.wExp_NS) >= 0 THEN SUM(ISNULL(bf.wBalNonShare, 0))
									ELSE SUM(ISNULL(bf.wBalNonShare, 0)) - MAX(exp.wExp_NS + exp.wBonusPoints) END,
				--wDrinkBal_S = CASE WHEN MAX(exp.wDrink_S) > 0 THEN MAX(exp.wDrink_S) ELSE MAX(exp.wDrink_S - wBFDrinkOutstand_S) END,
				--wDrinkBal_NS = CASE WHEN MAX(exp.wDrink_NS) > 0 THEN MAX(exp.wDrink_NS) ELSE MAX(exp.wDrink_NS - wBFDrinkOutstand_NS) END,
				wDrinkBal_S = 0, -- update later
				wDrinkBal_NS = 0, -- update later

				MAX(rem.wRemark) as wRemark,
				MAX(bc.wHistory) as wHistory, -- not used
				MAX(rem.wResponse) as wResponse,
				MAX(rem.wNotifyDateTime) as wNotifyDateTime,

				MAX(bc.wStartDate) as wStartDate,
				MAX(bc.wEndDate) as wEndDate,
				MAX(bc.wUpdDt) as wUpdDt,

				MAX(bc.wManageBy) as wManageBy,
				null as wManageByCName,
				MAX(bc.wStartBy) as wStartBy,
				null as wStartByCName,
				MAX(bc.wEndBy) as wEndBy,
				null as wEndByCName,
				MAX(bc.wUpdBy) as wUpdBy,
				MAX(updby.wCName) as wUpdCName,

				MAX(ag.wSort1) as wSort1,
				MAX(ag.wSort2) as wSort2,
				MAX(ag.wSort3) as wSort3,
				wManagerMode = CASE WHEN MAX(bc.wStartDate) is not null and MAX(bc.wEndDate) is null THEN 'ON' ELSE 'OFF' END
			FROM
				#cLst bc
				INNER JOIN dbo.mAgent ag on ag.wAgentCodeIn = bc.wAgentCodeIn
				INNER JOIN #expLst exp on bc.wAgentCodeIn = exp.wAgentCodeIn
				LEFT JOIN #sBFDrinkLst bf on bf.wAgentCodeIn = bc.wAgentCodeIn
				INNER JOIN dbo.mCompany comp on comp.wCompNo = bf.wCompNo
				LEFT JOIN dbo.mCompany acomp on acomp.wCompNo = bc.wAssignedCompNo
				--LEFT JOIN eBFTran bf ON bc.wAgentCodeIn = ag.wAgentCodeIn
				--LEFT JOIN cteBounsPoints as bp on bc.wAgentCodeIn = bp.wAgentCodeIn 
				LEFT JOIN cteLatestRemark rem on rem.wAgentCodeIn = bc.wAgentCodeIn and rem.seq = 1
				LEFT join dbo.mUsr updby on updby.RowID = bc.wUpdBy
			
			WHERE
			--	bf.wItemGrp = @pItemGrp
			--and
				(@pAgentCodeIn = '' or bc.wAgentCodeIn = @pAgentCodeIn)
			and 
				bf.wExpirePeriod >= @sYearMth
			and
				((@pIsMgr = 'Y' OR @pAssignedCompNo = 0)
				or 
				bc.wAssignedCompNo = @pAssignedCompNo)
			GROUP BY
				bc.wAgentCodeIn, ag.wSort1, ag.wSort2, ag.wSort3

		/* update DrinkBal*/
		Update #rtnLst SET wDrinkBal_S = CASE WHEN wDrink_S >= 0 THEN wDrink_S ELSE wDrink_S - wBFDrinkOutstand_S END,
						 wDrinkBal_NS = CASE WHEN wDrink_NS >= 0 THEN wDrink_NS ELSE wDrink_NS - wBFDrinkOutstand_NS END
	END
	-------------------------------------------

	/************* DETAIL for POPUP *************/
	ELSE IF (@pRecType = 'D')
	BEGIN
		INSERT INTO #rtnLst
			(RecType, wAgentSort, RowID, wCompNo, wCompCName, wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wDrink_S, wDrink_NS, wYearMth, wExpirePeriod, 
			  wSort1, wSort2, wSort3)
		SELECT
			'D' as RecType,
			ROW_NUMBER() over( order by ag.wSort1,ag.wSort2,ag.wSort3) as wAgentSort,
			bc.wRefRowID as RowID,
			d.wCompNo as wCompNo,
			c.wCName as wCompCName,
			bc.wAgentCodeIn as wAgentCodeIn,
			ag.wAgentCode as wAgentCode,
			ag.wCName as wAgentCName,
			ag.wAgentCode_Display as wAgentCode_Display,
			d.wBalShare as wDrink_S,
			d.wBalNonShare as wDrink_NS,
			d.wYearMth as wYearMth,
			d.wExpirePeriod as wExpirePeriod,
			ag.wSort1, ag.wSort2, ag.wSort3
		FROM
			#cLst bc
		INNER JOIN dbo.mAgent ag on ag.wAgentCodeIn = bc.wAgentCodeIn
		LEFT JOIN #sBFDrinkLst d on d.wAgentCodeIn = bc.wAgentCodeIn
		INNER JOIN dbo.mCompany c on c.wCompNo = d.wCompNo
	END
---------------------------------------
		SELECT * from #rtnLst ORDER BY wSort1,wSort2,wSort3
/*
-- use for edmx (wcf)
Declare @tmpTblResult Table
	(
			RecType						CHAR(1),
			wAgentSort					BIGINT,
			RowID						BIGINT,
			wCompNo						INT,
			wCompCName					NVARCHAR(30) ,
			wCageCodeIn					VARCHAR(14),
			wAgentCodeIn				VARCHAR(14), 
			wAssignedCompNo				INT,
			wAssignedCompCName			NVARCHAR(30) ,
			wAgentCode					NVARCHAR(20) ,
			wAgentCName					NVARCHAR(30) ,
			wAgentCode_Display			NVARCHAR(40) ,
			wTelSMS						VARCHAR(200),

			wItemGrp					VARCHAR(15),		-- 'DRINK' 食津
			wBonusPoints				NUMERIC(18,4),
			wYearMth					VARCHAR(6),
			wExpirePeriod				VARCHAR(6),
			wDrink_S					NUMERIC(18,4) DEFAULT 0, --食津累數 共用
			wDrink_NS					NUMERIC(18,4) DEFAULT 0, --食津累數 非共用
			wBFDrinkOutstand_S			NUMERIC(18,4) DEFAULT 0, --食津餘額 共用
			wBFDrinkOutstand_NS			NUMERIC(18,4) DEFAULT 0, --食津餘額 非共用
			wDrinkBal_S					NUMERIC(18,4) DEFAULT 0, --當月津貼餘額 共用
			wDrinkBal_NS				NUMERIC(18,4) DEFAULT 0, --當月津貼餘額 非共用
			
			wRemark						NVARCHAR(1000),
			wHistory					NVARCHAR(1000),
			wResponse					VARCHAR(20),
			wNotifyDateTime				DATETIME2(7),
			
			wStartDate					DATETIME2(7),--------+++++++++++++++++++++++++++++
			wEndDate					DATETIME2(7),
			wUpdDt						DATETIME2(7),

			wManageBy					BIGINT,
			wManageByCName				NVARCHAR(30),
			wStartBy					BIGINT,
			wStartByCName				NVARCHAR(30),
			wEndBy						BIGINT,
			wEndByCName					NVARCHAR(30),
			wUpdBy						BIGINT,
			wUpdCName					NVARCHAR(30),

			wSort1						NVARCHAR(20),
			wSort2						NVARCHAR(20),
			wSort3						NVARCHAR(20),
			wManagerMode				VARCHAR(5)
);
 SELECT * from @tmpTblResult;
*/
	IF OBJECT_ID('tempdb..#cLst') IS NOT NULL
		DROP TABLE #cLst
	IF OBJECT_ID('tempdb..#rtnLst') IS NOT NULL
		DROP TABLE #rtnLst
	IF OBJECT_ID('tempdb..#sBFDrinkLst') IS NOT NULL
		DROP TABLE #sBFDrinkLst
	IF OBJECT_ID('tempdb..#commLst') IS NOT NULL
		DROP TABLE #commLst
	IF OBJECT_ID('tempdb..#expLst') IS NOT NULL
		DROP TABLE #expLst
END


GO
