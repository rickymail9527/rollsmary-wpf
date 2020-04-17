SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoSubAgentIncome]
(	
	--account_C
	/*
		exec [uoa].[spqGetUoSubAgentIncome] '1000010180', '', 'mac01'
	*/
	@pAgentCode AS VARCHAR(20)
	,@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE 
		@sAgentCodeIn varchar(14),
		@sDrinkShare 		NUMERIC(18, 4),
		@sDrinkNonShare 	NUMERIC(18, 4),
		@sComm 				NUMERIC(18, 4),
		@sIOUAmount			NUMERIC(18, 4),
		@sRolling			NUMERIC(18, 4),
		@sYearMth varchar(6),
        @sSubIOUPenalty			NUMERIC(18,4) = 0,
		@sSpSubIOUAmountY		NUMERIC(18,4) = 0,	-- 下線營運數
		@sSpSubIOUAmountF		NUMERIC(18,4) = 0	-- 下線海外數
       
	CREATE TABLE #sCommRtnListx 
    (	
		wSeqNo int,	
		wCompNo int,
		wCompCName nvarchar(30),
		wAgentCode nvarchar(20),
    	wAgentCodeIn varchar(14),
		wAgentCName nvarchar(30),
		wLvlAgentCode nvarchar(20),
		wLvlAgentCodeIn varchar(14),
		wLvlAgentCName nvarchar(30),
		wRolling NUMERIC(22,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDrinkShare NUMERIC(18,4) default 0,
		wDrinkNonShare NUMERIC(18,4) default 0,
		wType nvarchar(1)
    );		
   
	set @sYearMth=convert(varchar(6), getdate(),112)
	
	 
		-- Get AgentCodeIn from Master
		Select @sAgentCodeIn = wAgentCodeIn    
			From mAgent m Where (wAgentCode= @pAgentCode Or wAgentCode_Old= @pAgentCode) and m.wType='AGENT' AND wStatus='A'

		Insert into  #sCommRtnListx 
				EXEC dbo.spqGetAgentCommDrinkDtl 0,	@sYearMth, @sAgentCodeIn, '', '', '', @pLocationGrp, @pCurrCode

		Select 
			@sDrinkShare =sum(isnull(wDrinkShare,0)),
			@sDrinkNonShare = sum(isnull(wDrinkNonShare,0)),
			@sComm = sum(isnull(wComm,0))
		from 
			#sCommRtnListx 
		where
			wAgentCodeIn<>@sAgentCodeIn 

		DROP TABLE #sCommRtnListx

	SELECT * INTO #subAgentCodeInIOU FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
    SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
    
 -- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
 	SELECT 
		@sIOUAmount = SUM(
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
			isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)
		else
			isnull(wAmount,0) - isnull(wTotSetAmt,0)
		end) 
	FROM
		eIOUTran e
	inner join mCompany mc
		on mc.wCompNo = e.wCompNo
	WHERE
		wAgentCodeIn IN (SELECT wAgentCodein FROM mAgentLevel  where wLvlAgentCodeIn = @sAgentCodeIn and 
					 ( wExpireYearMth >= @sYearMth   or isNull(wExpireYearMth,'') = '') and wAgentCodeIn <> @sAgentCodeIn group by wAgentCodein)
	AND
		wAgentCodein != @sAgentCodeIn 
	AND
		wTranType IN ('SO','IO','CIO','PO')
	AND
		e.wStatus = 'O'
	AND
		(e.wCurrCode = @pCurrCode or @pCurrCode = '')
	AND
		(mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
		

	-- Get Subsidary Rolling
	SELECT
		@sRolling = 
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
			SUM(rtd.wRollingHKD)
		else
			SUM(rtd.wRolling)
		end
	FROM
		#subAgentCodeInRolling al WITH (NOLOCK)
    INNER JOIN
    	eRollTran rt WITH (NOLOCK) ON al.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIN
		vwROllTranDtl rtd WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
	inner join
		mCompany mc on mc.wCompNo = rtd.wCompNo
	WHERE
    	al.wAgentCodeIn != @sAgentCodeIn
	AND
		--dbo.fnGetPeriodCodeInYearMth(rtd.wPeriodCodeIn, 'N', 'N') = @sYearMth
		rtd.wYear + rtd.wMonth = @sYearMth
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
	AND
		(rtd.wCurrCode = @pCurrCode or @pCurrCode = '')
	AND
		(mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')

    -- Get Sub IOU Penalty
    SELECT 
    	@sSubIOUPenalty = SUM(
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
			ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0)
		else
			ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)
		end )
    FROM
    	eIOUPenalty ioup WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInIOU al ON iouP.wAgentCodeIn = al.wAgentCodeIn
	inner join
		mCompany mc on mc.wCompNo = ioup.wCompNo
    WHERE
		ioup.wAgentCodeIn != @sAgentCodeIn
    AND
    	ioup.wStatus = 'O'
    AND
    	wActionType = ''
	AND
		wMType = 'IOU'
    AND
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
	AND
		(ioup.wCurrCode = @pCurrCode or @pCurrCode = '')
	AND
		(mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
    
	-- Get Sub SP IOU (下線營運數, 下線海外數)
   	SELECT 
       	@sSpSubIOUAmountY = SUM(CASE WHEN siou.wType = 'Y' THEN 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
				ISNULL(wAmountHKD, 0) - ISNULL(wTotSetAmtHKD, 0)
			else
				ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)
			end
		ELSE 
			0 
		END),

       	@sSpSubIOUAmountF = SUM(CASE WHEN siou.wType = 'F' THEN 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
				ISNULL(wAmountHKD, 0) - ISNULL(wTotSetAmtHKD, 0) 
			else
				ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0) 
			end
		ELSE 
			0 
		END)
	FROM
		eSpecialIOUTran siou WITH (NOLOCK)
	INNER JOIN
		#subAgentCodeInIOU al ON siou.wAgentCodeIn = al.wAgentCodeIn
	INNER JOIN
		mCompany mc ON mc.wCompNo = siou.wCompNo
	WHERE
		siou.wType In ('F','Y')
	AND
		siou.wAgentCodein != @sAgentCodeIn 
    AND
    	siou.wCheckOutDateTime IS NOT NULL
	AND
		RIGHT(wTranType,1) = 'O'
	AND
		siou.wStatus = 'O'
	AND
		(siou.wCurrCode = @pCurrCode OR @pCurrCode = '')
	AND
		(mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')

	SELECT 
    	wDrinkShare = ISNULL(@sDrinkShare,0), 
        wDrinkNonShare = ISNULL(@sDrinkNonShare,0) , 
        wComm = ISNULL(@sComm,0), 
        wIOUAmount = ISNULL(@sIOUAmount,0), 
        wRolling = ISNULL(@sRolling,0),
        wSubIOUPenalty = ISNULL(@sSubIOUPenalty, 0),
        wSpSubIOUAmountY = ISNULL(@sSpSubIOUAmountY, 0),
        wSpSubIOUAmountF = ISNULL(@sSpSubIOUAmountF, 0)
END



GO
