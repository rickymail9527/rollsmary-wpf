SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[spqGetUoAgentSummary_Amount]
(	
	--account_A
	-- exec uoa.spqGetUoAgentSummary_Amount '1000010180'
	-- exec uoa.spqGetUoAgentSummary_Amount '1000031235'
	@pAgentCodeIn varchar(14),
	@pCurrCode		AS CHAR(3),
	@pLocationGrp varchar(15),
	@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON
			    
    DECLARE
    	@sAgentCodeIn varchar(14),
		@sTotalIOUAmount		NUMERIC(18,4) = 0,
		@sSubIOUAmount			NUMERIC(18,4) = 0,
        @sIOUAmount				NUMERIC(18,4) = 0,
        @sIOUPenalty			NUMERIC(18,4) = 0,
        @sSubIOUPenalty			NUMERIC(18,4) = 0,
		@sSpIOUAmount_Y			NUMERIC(18,4) = 0,	-- 營運數
		@sSpIOUAmount_F			NUMERIC(18,4) = 0,	-- 海外數
		@sSpSubIOUAmountY		NUMERIC(18,4) = 0,	-- 下線營運數
		@sSpSubIOUAmountF		NUMERIC(18,4) = 0,	-- 下線海外數			
        @sIAmount				NUMERIC(18, 4) = 0,
        @sBAmount				NUMERIC(18, 4) = 0,
        @sMthInterestAmount		NUMERIC(18,4) = 0,
        @sRollingAmount			NUMERIC(22,4) = 0,
        @sExpAmount				NUMERIC(18,4) = 0,
        @sExpAmountUO			NUMERIC(18,4) = 0,
		@sBFExpAmount			NUMERIC(18,4) = 0,
        @sBFExpWynnAmount		NUMERIC(18,4) = 0,
		@sBFDrinkAmount			NUMERIC(18,4) = 0,
		@sDrinkShareAmount		NUMERIC(18,4) = 0,
		@sDrinkNonShareAmount 	NUMERIC(18,4) = 0,
		@sCommAmount			NUMERIC(18,4) = 0,
        @sRollingAmountLine		NUMERIC(22,4) = 0

	CREATE TABLE #CommList 
    (	
		wCompNo int,    	
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
    );

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sPrvYearMth varchar(6), @sPrvMthEndExist nvarchar(1), @sLineGrp nvarchar(10)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	declare @pCardCodeIn nvarchar(10),@pShowCommDrink VARCHAR(1)
	-- 4/5/2015 update MulitCurrency: 改 LocationGrp replace Location; 加wCurrCode filter
	----Set 不分Location 顯示全部Location 及用港幣顯示
	
	SET @pLocation = ''
	SET @pLocationGrp = ''
	set @pCardCodeIn  = ''
    set @pShowCommDrink  = 'N'
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn
--	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent WHERE (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode)  
--					AND wStatus='A' AND wType='AGENT'

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	print @sYearMth + ' ' + @pYear + ' ' + @pMonth

	Select @sLineGrp = g.wLineGrp 
		From mAgent m 
		inner join 
			(select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where wAgentCodeIn = @sAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	end		
	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	Set @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)
	IF (@sYearMth <='201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN	
		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>0 THEN 'Y' ELSE 'N' END) From eSettleTran 
			Where wYearMth=@sPrvYearMth And wSettleLineGrp = @sLineGrp
		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V' SET @sPrvMthEndExist = 'Y'
	END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	Insert into #CommList
		EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @sAgentCodeIn, @sAgentCodeIn, 'Y', 'Y', 'Y', '', '';
	--------------------------------------------------------------------------------------------------------------------------------
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	SELECT * INTO #subAgentCodeInIOU FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
    SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
    --------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
    	SELECT 
        	--@sIOUAmount = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
			@sIOUAmount = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
							ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eIOUTran e WITH (NOLOCK) 
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO','PO')
        AND
        	e.wStatus = 'O'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

    -- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
    	SELECT 
        	--@sSubIOUAmount = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
			@sSubIOUAmount = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
							ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eIOUTran e WITH (NOLOCK)
        INNER JOIN
        	#subAgentCodeInIOU al ON e.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
	        e.wAgentCodein != @sAgentCodeIn 
        AND
        	wTranType IN ('SO','IO','CIO','PO')
        AND
        	e.wStatus = 'O'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)


	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty
    SELECT 
    	--@sIOUPenalty = SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
		@sIOUPenalty = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
						ELSE SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) END
    FROM
    	eIOUPenalty ioup WITH (NOLOCK)
	LEFT JOIN 
			mCompany mc on ioup.wCompNo = mc.wCompNo
    WHERE
    	wAgentCodeIn = @sAgentCodeIn
    AND
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
    AND
    	ioup.wStatus = 'O'
    AND
    	ioup.wDisable_Current = 0
    AND
    	ioup.wDisable_Permanent = 0
    AND
    	wActionType = ''
	AND 
		wMType = 'IOU'
    AND 
		(@pLocation = '' or wLocation = @pLocation)
		--(@pLocationGrp = '' or wLocation = @pLocationGrp)
	AND 
		(@pCurrCode = '' OR ioup.wCurrCode = @pCurrCode)

    -- Get Sub IOU Penalty
    SELECT 
    	--@sSubIOUPenalty = SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
		@sSubIOUPenalty = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
							ELSE  SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) END
    FROM
    	eIOUPenalty ioup WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInIOU al ON iouP.wAgentCodeIn = al.wAgentCodeIn 
	LEFT JOIN 
			mCompany mc on ioup.wCompNo = mc.wCompNo
    WHERE
		ioup.wAgentCodein != @sAgentCodeIn 
	AND
    	ioup.wStatus = 'O'
    AND
    	wActionType = ''
    AND
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0   
	AND 
		wMType = 'IOU'		     
    AND 
		(@pLocation = '' or wLocation = @pLocation)
		--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
	AND 
		(@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Y (營運數)
    	SELECT 
        	@sSpIOUAmount_Y = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
								ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='Y'
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

	-- Get IOU F (海外數)
    	SELECT 
        	@sSpIOUAmount_F = CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
							ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='F'
        AND
        	e.wStatus = 'O'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)
            
	-- Get Sub SP IOU (下線營運數, 下線海外數)
   		SELECT 
       		@sSpSubIOUAmountY = SUM(CASE WHEN wType = 'Y' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END),
       		@sSpSubIOUAmountF = SUM(CASE WHEN wType = 'F' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END)
		FROM
			eSpecialIOUTran siou WITH (NOLOCK)
		INNER JOIN
			#subAgentCodeInIOU al ON siou.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on siou.wCompNo = mc.wCompNo
		WHERE
			siou.wType In ('F','Y')
        AND
        	wCheckOutDateTime IS NOT NULL
		AND
			siou.wAgentCodein != @sAgentCodeIn 
		AND
			RIGHT(wTranType, 1) = 'O'
		AND
			siou.wStatus = 'O'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR siou.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Deposit (I)
    	SELECT
            --@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0)) 
			@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0) *  ISNULL(cp.wFxRate, 1)) 
        FROM
        	eChipTran c WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on c.wCompNo = mc.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr 
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType = 'CS'
        AND
        	c.wStatus = 'O'
		AND
			wType = 'I'
		AND 
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
		AND 
			(@pCurrCode = '' OR cp.wCurr = @pCurrCode)

	-- Get Deposit (B)
    	SELECT 
        	@sBAmount = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)) 
        FROM
        	mAgentBal mab WITH (NOLOCK)
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON mab.wCurrCode = cp.wCurr 
		INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
		AND
			--wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR cp.wCurr = @pCurrCode)
     
	--------------------------------------------------------------------------------------------------------------------------------       
	-- GET MONTHLY INTEREST
    ;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip * cp.wFxRate) AS wStoreCashChip, 
            SUM(wMthInterestAmt * cp.wFxRate) AS wMthInterestAmt,
			SUM(wCapitalAmt * cp.wFxRate) AS wCapitalAmt,
            SUM(wYellowAmt * cp.wFxRate) AS wYellowAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
        INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
		LEFt JOIN
			(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp on mab.wCurrCode = cp.wCurr
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
		AND
			--wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)  
		AND 
			(@pCurrCode = '' OR mab.wCurrCode = @pCurrCode)
        GROUP BY 
        	wAgentCodeIn
    )
    
    	SELECT
        	@sMthInterestAmount = wMthInterestAmt
        FROM
        	cteAgentBal ab
		WHERE
        	ab.wAgentCodeIn = @sAgentCodeIn

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Rolling
		SELECT 
        	@sRollingAmount = sum(rtd.wRolling * rtd.wFxRate)
    	FROM
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo	
		LEFT JOIN 
			mCompany mc on rtd.wCompNo = mc.wCompNo			
		WHERE 
        	rt.wAgentCodeIn = @sAgentCodeIn 
		AND
        	s.wYear = @pYear AND s.wMonth = @pMonth 
		AND
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','E')
	-- Get Rolling Line
    	SELECT 
        	@sRollingAmountLine = sum(rtd.wRolling * rtd.wFxRate)
    	FROM
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn		
		LEFT JOIN 
			mCompany mc on rtd.wCompNo = mc.wCompNo				
		WHERE 
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','E') 
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Expense ('' - 食飛)
/*    
    	SELECT 
    		@sExpAmount = SUM(CASE WHEN wExpGroup = '' THEN et.wAmount ELSE 0 END),
            @sExpAmountUO = SUM(CASE WHEN wExpGroup = 'UO' THEN et.wAmount ELSE 0 END)
		FROM 
         	mSettlePeriod s 
		INNER JOIN
        	eExpTran et ON et.wPeriodCodeIn=s.wPeriodCodeIn
		WHERE
			wAgentCodeIn = @sAgentCodeIn
		AND
        	s.wYear=@pYear AND s.wMonth=@pMonth
		AND
			(wExpGroup = '' OR wExpGroup = 'UO')
*/
	
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)
    	SELECT
			@sBFExpAmount = SUM(CASE WHEN c.wDrinkGrp = 0 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END),
            @sBFExpWynnAmount = SUM(CASE WHEN c.wDrinkGrp = 1 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END) 
		FROM 
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eBFTran bft WITH (NOLOCK) ON bft.wPeriodCodeIn_Process=s.wPeriodCodeIn
        LEFT JOIN
        	mCompany c WITH (NOLOCK) ON bft.wCompNo = c.wCompNo
        WHERE
        	wAgentCodeIn = @sAgentCodeIn 
        AND 
        	wItemGrp = 'BFEXP'
		AND 
        	s.wYear + s.wMonth <= @pYear + @pMonth
		AND 
        	NOT (bft.wActionType = 'ADJ' And bft.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth) 
		AND
			(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		AND 
			(@pCurrCode = '' OR bft.wCurrCode = @pCurrCode)

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process)
	-- When @sPrvMthEndExist ='Y', 先顯示
/*    
		Select 
        @sBFDrinkAmount = SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) 
			From mSettlePeriod s 
			inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From eBFTranSettle b 
						inner join eBFTran e on e.RowID=b.wSettleRID
						inner join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
					Where e.wItemGrp = 'DRINK' And e.wActionType!='' And e.wAgentCodeIn=@sAgentCodeIn 
						AND s.wYear + s.wMonth <= @pYear + @pMonth 
						AND NOT (e.wActionType = 'ADJ' And e.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth)
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' And e.wAgentCodeIn=@sAgentCodeIn
				And s.wYear + s.wMonth <= @pYear + @pMonth 
				And e.wExpirePeriod >= @pYear + @pMonth
				And @sPrvMthEndExist = 'Y'
*/
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Drink (Share), Drink (Not Share), Comm
		SELECT 
        	@sDrinkShareAmount = SUM(CASE WHEN c.wDrinkGrp = 0 THEN isnull(wDrinkShare,0) + isnull(wBFDrinkShare,0) - 
															isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END *  isnull(cp.wFxRate,0)),
            @sDrinkNonShareAmount = SUM(CASE WHEN c.wDrinkGrp = 1 THEN isnull(wDrinkNonShare,0) + isnull(wBFDrinkNonShare,0) - 
															isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END *  isnull(cp.wFxRate,0)),
            @sCommAmount = SUM(isnull(wComm,0) * isnull(cp.wFxRate,0))
		FROM 
        	#CommList com
        LEFT JOIN
        	mCompany c ON com.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr 

    --------------------------------------------------------------------------------------------------------------

    SELECT 
    	wAgentCode,
        wAgentCodeIn,
		wTotalIouAmount = ISNULL(@sIOUAmount,0) + ISNULL(@sSubIOUAmount,0) + 
        				  ISNULL(@sSpIOUAmount_Y,0) + ISNULL(@sSpSubIOUAmountY,0) +
                          ISNULL(@sSpIOUAmount_F,0) + ISNULL(@sSpSubIOUAmountF,0),
        ISNULL(@sIOUAmount,0) AS wIOUAmount,
		ISNULL(@sSubIOUAmount,0) AS wSubIOUAmount,
        ISNULL(@sIOUPenalty,0) AS wIOUPenalty,
		ISNULL(@sSubIOUPenalty,0) AS wSubIOUPenalty,
		ISNULL(@sSpIOUAmount_Y,0) AS wSpIOUAmount_Y,
        ISNULL(@sSpSubIOUAmountY,0) AS wSpSubIOUAmountY,
        ISNULL(@sSpIOUAmount_F,0) AS wSpIOUAmount_F,
        ISNULL(@sSpSubIOUAmountF,0) AS wSpSubIOUAmountF,
        ISNULL(@sIAmount,0) AS wIAmount,
        ISNULL(@sBAmount,0) AS wBAmount,
        ISNULL(@sMthInterestAmount, 0) AS wMthInterestAmount,
        ISNULL(@sRollingAmount,0) AS wRollingAmount,
        ISNULL(@sRollingAmountLine, 0) AS wRollingAmountLine,
        ISNULL(@sExpAmount,0) AS wExpAmount, -- Didn't Cal
        ISNULL(@sExpAmountUO,0) AS wExpAmountUO, -- Didn't Cal
		ISNULL(@sBFExpAmount,0) AS wBFExpAmount,
		ISNULL(@sBFDrinkAmount,0) AS wBFDrinkAmount, -- Didn't Cal
		ISNULL(@sDrinkShareAmount,0) - ISNULL(@sBFExpAmount, 0) AS wDrinkShareAmount,
		ISNULL(@sDrinkNonShareAmount,0) - ISNULL(@sBFExpWynnAmount,0) AS wDrinkNonShareAmount,
		ISNULL(@sCommAmount,0) AS wCommAmount
    FROM
    	mAgent WITH (NOLOCK)
    WHERE
    	wAgentCodeIn = @sAgentCodeIn

END



GO
