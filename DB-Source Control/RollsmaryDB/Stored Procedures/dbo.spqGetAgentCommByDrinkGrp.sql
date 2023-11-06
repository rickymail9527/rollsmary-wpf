SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[spqGetAgentCommByDrinkGrp]
(
	--- For 即出 Preview (Rolling, Expense, BF Drink)
	/*			
		exec spqGetAgentCommByDrinkGrp '201407','1000013269', 'mac01'
		exec spqGetAgentCommByDrinkGrp '201302','1000010180', 'aust01'
	


		Select e.wCompNo, e.wCurrCode, e.wAgentCodeIn, sum(e.wInAmt)
				From mSettlePeriod s 
					inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
					inner Join mCompany c on c.wCompNo = e.wCompNo			
				Where wItemGrp = 'DRINK' And wActionType='' And e.wAgentCodeIn='1000013269'
					  And s.wYear + s.wMonth <='201407'
					  And e.wExpirePeriod >= '201407'
				Group by e.wCompNo, e.wCurrCode, e.wAgentCodeIn
	*/
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLocationGrp varchar(15) =''
)
AS
BEGIN
	SET NOCOUNT ON;	
	declare @sYear varchar(4), @sMth varchar(2)	
	set @sYear =left(@pYearMth ,4)
	set @sMth =right(@pYearMth ,2)	

	-- Clone for VS get DataStructure ------
	 DECLARE @sRtnLst TABLE
    (
    	wConfirm			INT,
		wDrinkGrp			INT, 
		wDrinkGrpName		NVARCHAR(20),	
        wIOUAmount			NUMERIC (18,4) DEFAULT 0,
		wIOUAmount_OverseaInstant NUMERIC (18,4) DEFAULT 0,
		wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
        wRollingAmount		NUMERIC (18,4) DEFAULT 0,
        wExpAmount			NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO		NUMERIC (18,4) DEFAULT 0,
		wExpTotalAmount		NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount		NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount		NUMERIC (18,4) DEFAULT 0
		--wDrinkAmount		NUMERIC (18,4) DEFAULT 0,
		--wCommAmount			NUMERIC (18,4) DEFAULT 0,
		--wExpRemain			NUMERIC (18,4) DEFAULT 0,
		--wCommission			NUMERIC (18,4) DEFAULT 0,
		--wCommissionCutOff	NUMERIC (18,4) DEFAULT 0
	);
--SELECT * FROM @sRtnLst;return;
    -- End ---------------------------------------

	--select 
	--	cast(0 as int) as wDrinkGrp, 
	--	cast('' as nvarchar(20) ) as wDrinkGrpName,
	--  cast(0 as NUMERIC(18,4)) as wIOUAmount,
	--  cast(0 as NUMERIC(18,4)) as wIAmount,
	--  cast(0 as NUMERIC(18,4)) as wBAmount,
	--  cast(0 as NUMERIC(18,4)) as wRollingAmount,
	--  cast(0 as NUMERIC(18,4)) as wExpAmount,
	--  cast(0 as NUMERIC(18,4)) as wExpAmountUO,
	--	cast(0 as NUMERIC(18,4)) as wExpTotalAmount,
	--	cast(0 as NUMERIC(18,4)) as wBFExpAmount,
	--	cast(0 as NUMERIC(18,4)) as wBFDrinkAmount,
	--	cast(0 as NUMERIC(18,4)) as wDrinkAmount,
	--	cast(0 as NUMERIC(18,4)) as wCommAmount,
	--	cast(0 as NUMERIC(18,4)) as wExpRemain,
	--	cast(0 as NUMERIC(18,4)) as wCommission,
	--	cast(0 as NUMERIC(18,4)) as wCommissionCutOff	
	--Select * from @sRtnLst 
	--return 

 	CREATE TABLE #RtnList 
	(
    	RowID			BIGINT,
		wCompNo			int,
		wCageCodeIn		VARCHAR(14),
		wAgentCodeIn	VARCHAR(14),
		wCompCName		NVARCHAR(30),
		wCageCName		NVARCHAR(30),
		wIOUAmount		NUMERIC (18,4) DEFAULT 0,		
		wIOUExpireAmount NUMERIC (18,4) DEFAULT 0,
		wIOUAmount_OverseaInstant NUMERIC (18,4) DEFAULT 0,
		wIAmount		NUMERIC (18,4) DEFAULT 0,
		wBAmount		NUMERIC (18,4) DEFAULT 0,
		wRollingAmount	NUMERIC (18,4) DEFAULT 0,
		wExpAmount		NUMERIC (18,4) DEFAULT 0,
		wExpAmountUO	NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount	NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount	NUMERIC (18,4) DEFAULT 0,
		--wDrinkShareAmount NUMERIC (18,4) DEFAULT 0,
		--wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		--wCommAmount		NUMERIC (18,4) DEFAULT 0
	);
	CREATE TABLE #CommList 
	(	
		wCompNo int,    		
		wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
		wComm NUMERIC (18,4) default 0,
		wBFDrinkShare NUMERIC (18,4) default 0,
		wBFDrinkNonShare NUMERIC (18,4) default 0,
		wDrinkShare NUMERIC (18,4) default 0,
		wDrinkNonShare NUMERIC (18,4) default 0,
		wExpense NUMERIC (18,4) default 0,
		wExpenseC NUMERIC (18,4) default 0
	);
	CREATE TABLE #sLocCompList 
    (
    	wCompNo int    	
    );
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime, @sIsOversea varchar(1)
	--
	SET @sYearMth = @sYear + @sMth;		
	SET @sCutOffDate = CONVERT(date, Getdate());
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Comp List
	Insert into #sLocCompList 
		Select wCompNo From mCompany Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)
	--------------------------------------------------------------------------------------------------------------------------------
	Insert into #CommList
		EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @pAgentCodeIn, @pAgentCodeIn, 'N', 'Y', 'Y', '', @pLocationGrp
	--------------------------------------------------------------------------------------------------------------------------------
	--PRINT @sShowRoll;
		INSERT INTO
    		#RtnList	
		SELECT
    		ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
			comp.wCompNo, cage.wCageCodeIn as wCageCodeIn,
			@pAgentCodeIn AS wAgentCodeIn,
    		comp.wCName AS wCompCName,
    		cage.wCName AS wCageCName,        
			iou.wAmount AS wIOUAmount,			
			iou.wIOUExpireAmount AS wIOUExpireAmount,
			iou.wIOUAmount_OverseaInstant AS wIOUAmount_OverseaInstant,
			0 as wIAmount,
			0 as wBAmount,
			rolling.wAmount AS wRollingAmount,
			ex.wAmount AS wExpAmount,
			ex.wUOAmount AS wExpAmountUO,
			bfExp.wBFExpAmount as wBFExpAmount,
			bfdrink.wBFDrinkAmount as wBFDrinkAmount 
			--dks.wDrink_Share as wDrink_Share,
			--dkns.wDrink_NonShare as wDrink_NonShare,
			--comm.wComm as wComm
		FROM mCompany comp	
		inner join #sLocCompList lc on lc.wCompNo = comp.wCompNo
		inner join mCage cage on comp.wCompNo = cage.wCompNo

	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
    	LEFT JOIN
			(SELECT i.wCompNo, 
				SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wAmount,				
    			SUM((CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount,
				SUM((CASE WHEN @sIsOversea='Y' And isnull(wSettleInstantTranNo,'')='' THEN isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END)) AS wIOUAmount_OverseaInstant
			FROM
        		eIOUTran i
				inner join #sLocCompList lc on lc.wCompNo = i.wCompNo
			WHERE
				wAgentCodeIn = @pAgentCodeIn
			AND
        		wTranType IN ('SO','IO','CIO','PO')
			AND
        		wStatus = 'O'
			GROUP BY
        		i.wCompNo 
			) AS iou ON iou.wCompNo = comp.wCompNo 
					
	-- Get Rolling
    	LEFT JOIN
			(Select rd.wCompNo , sum(rd.wRolling) as wAmount 
    				From mSettlePeriod s 
					inner Join eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn
					inner Join eRollTran t on t.wTranNo=rd.wTranNo
					inner join #sLocCompList lc on lc.wCompNo = t.wCompNo			
				Where t.wAgentCodeIn = @pAgentCodeIn 
					And ((@sIsOversea = 'N' And s.wYear=@sYear And s.wMonth=@sMth) 
							Or (@sIsOversea='Y' And isnull(t.wSettleInstantTranNo,'')='') And s.wYear=@sYear And s.wMonth=@sMth)
					AND ISNULL(t.wShowType,'') in ('','BX','E')
				Group by rd.wCompNo 
			) AS rolling ON rolling.wCompNo  = comp.wCompNo 
		
	-- Get B/F Expense (BFExp - 其他欠費)
		-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)		    	
		LEFT JOIN
			(SELECT
				tmp.wCompNo, SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
			FROM mSettlePeriod s 
				inner Join eBFTran tmp on tmp.wPeriodCodeIn_Process=s.wPeriodCodeIn
				inner join #sLocCompList lc on lc.wCompNo = tmp.wCompNo
			WHERE
        		wAgentCodeIn = @pAgentCodeIn And wItemGrp = 'BFEXP'
				AND s.wYear + s.wMonth <= @sYear + @sMth
				--AND NOT (tmp.wActionType = 'ADJ' And (isnull(tmp.wSettleTranNo,'') <>'' Or isnull(tmp.wSettleInstantTranNo,'') <>'') And s.wYear + s.wMonth = @sYear + @sMth) 
			GROUP BY
        		tmp.wCompNo 
			) AS bfExp ON bfExp.wCompNo  = comp.wCompNo 		
	-- Get Expense ('' - 食飛)		
    	LEFT JOIN
			(Select wCompNo, sum(wExpense) as wAmount, sum(wExpenseC) as wUOAmount
			 From #CommList
			 Group by wCompNo
			) as ex on ex.wCompNo = comp.wCompNo
	-- Get B/F Drink (BF Drink)
		LEFT JOIN
			(Select wCompNo, sum(isnull(wBFDrinkShare, 0) +isnull(wBFDrinkNonShare,0)) as wBFDrinkAmount
			 From #CommList
			 Group by wCompNo
			) as bfdrink on bfdrink.wCompNo = comp.wCompNo		
	---- Get Drink (Share)	
	--	LEFT JOIN
	--		(Select wCompNo, sum(wDrinkShare) as wDrink_Share
	--		 From #CommList
	--		 Group by wCompNo
	--		) as dks on dks.wCompNo = comp.wCompNo		
	---- Get Drink (Not Share)
	--	LEFT JOIN
	--		(Select wCompNo, sum(wDrinkNonShare) as wDrink_NonShare
	--		 From #CommList
	--		 Group by wCompNo
	--		) as dkns on dkns.wCompNo = comp.wCompNo
	---- Get Comm
	--	LEFT JOIN
	--		(Select wCompNo, sum(wComm) as wComm
	--		 From #CommList
	--		 Group by wCompNo
	--		) as comm on comm.wCompNo = comp.wCompNo
	--	where comp.wStatus <> 'T'
	--		  And comp.wLocationGrp = @pLocationGrp
	--	Order by comp.wSortSeq;

		--------------------------------------------------------------------------------------------
		Update #RtnList set wIOUAmount=isnull(wIOUAmount,0),
							wIOUAmount_OverseaInstant=isnull(wIOUAmount_OverseaInstant,0),	
							wRollingAmount=isnull(wRollingAmount,0),
							wExpAmount=isnull(wExpAmount,0),
							wExpAmountUO=isnull(wExpAmountUO,0),						 
							wBFExpAmount=isnull(wBFExpAmount,0),
							wBFDrinkAmount=isnull(wBFDrinkAmount,0)
							--wDrinkShareAmount=isnull(wDrinkShareAmount,0),
							--wDrinkNonShareAmount=isnull(wDrinkNonShareAmount,0),
							--wCommAmount=isnull(wCommAmount,0)

		-----------------
		--select * from #RtnList;return;
		--------------------------------------------------------------------------------------------------------------
		INSERT INTO
    		@sRtnLst (wConfirm, wDrinkGrp, wDrinkGrpName, wIOUAmount, wIOUAmount_OverseaInstant, wIAmount, wBAmount, wRollingAmount, wExpAmount, wExpAmountUO, wExpTotalAmount,
					  wBFExpAmount,	wBFDrinkAmount)
		SELECT
    		0 as wConfirm,
			0 as wDrinkGrp,
			N'津貼(共用)' as wDrinkGrpName,
			isnull(SUM(wIOUAmount),0) AS wIOUAmount,
			isnull(SUM(wIOUAmount_OverseaInstant),0) AS wIOUAmount_OverseaInstant,
			isnull(SUM(wIAmount),0), 
			isnull(SUM(wBAmount),0),
			isnull(SUM(wRollingAmount),0) AS wRollingAmount,
			isnull(SUM(wExpAmount),0) AS wExpAmount,
			isnull(SUM(wExpAmountUO),0) AS wExpAmountUO,
			isnull(SUM(wExpAmount+wExpAmountUO),0) AS wExpTotalAmount,
			isnull(SUM(wBFExpAmount),0) as wBFExpAmount,
			isnull(SUM(wBFDrinkAmount),0) as wBFDrinkAmount
			--SUM(wDrinkShareAmount) AS wDrinkAmount,
			--SUM(wCommAmount) AS wCommAmount,
			--0 as wExpRemain,
			--0 as wComission,
			--0 as wCommissionCutOff 
		FROM
    		#RtnList r
		LEFT JOIN mCompany m on m.wCompNo =r.wCompNo 
		WHERE wDrinkGrp =0
		
		--------------------------------------------------------------------------------------------------------------
		INSERT INTO
    		@sRtnLst (wConfirm, wDrinkGrp, wDrinkGrpName, wIOUAmount, wIOUAmount_OverseaInstant, wIAmount, wBAmount, wRollingAmount, wExpAmount, wExpAmountUO, wExpTotalAmount, 
					  wBFExpAmount,	wBFDrinkAmount)
		SELECT
    		0 as wConfirm,
			1 as wDrinkGrp,
			N'津貼(不共用)' as wDrinkGrpName,
			isnull(SUM(wIOUAmount),0) AS wIOUAmount,
			isnull(SUM(wIOUAmount_OverseaInstant),0) AS wIOUAmount_OverseaInstant,
			isnull(SUM(wIAmount),0), 
			isnull(SUM(wBAmount),0),
			isnull(SUM(wRollingAmount),0) AS wRollingAmount,
			isnull(SUM(wExpAmount),0) AS wExpAmount,
			isnull(SUM(wExpAmountUO),0) AS wExpAmountUO,
			isnull(SUM(wExpAmount+wExpAmountUO),0) AS wExpTotalAmount,
			isnull(SUM(wBFExpAmount),0) as wBFExpAmount,
			isnull(SUM(wBFDrinkAmount),0) as wBFDrinkAmount
			--SUM(wDrinkNonShareAmount) AS wDrinkAmount,
			--SUM(wCommAmount) AS wCommAmount,
			--0 as wExpRemain,
   -- 		0 as wComission,
			--0 as wCommissionCutOff 
		FROM
    		#RtnList r
		LEFT JOIN mCompany m on m.wCompNo =r.wCompNo 
		WHERE wDrinkGrp =1

		-- Select * from #RtnList;return;				
		--------------------------------------------------------------------------------------------------------------
		--update @sRtnLst set  wExpRemain =  ((wBFDrinkAmount + wDrinkAmount) - (wExpTotalAmount + wBFExpAmount)) * -1
		--		where  ((wBFDrinkAmount + wDrinkAmount) - (wExpTotalAmount + wBFExpAmount))<0
		--update @sRtnLst set wCommission = wCommAmount  - wExpRemain 
		--update @sRtnLst set wCommissionCutOff =(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) < 50 
		--											THEN wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int)
		--											ELSE wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) +50
		--										 END)
		--------------------------------------------------------------------------------------------------------------		
		SELECT * FROM @sRtnLst 

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL 
		DROP TABLE #CommList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList

END
SET ANSI_NULLS ON





GO
