
CREATE PROCEDURE [apiGet].[SUN_GetAgentInHouseSummaryByCage]
(
	@pAgentCodeIn AS VARCHAR(14)
	,@pCurrCode varchar(3)
	,@pLocationGrp varchar(15)
	-- exec [apiGet].[SUN_GetAgentInHouseSummaryByCage] '1000010180', 'HKD', 'mac01'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @RtnList TABLE (
		RowID          BIGINT,
		wCompNo_TT     VARCHAR(50),
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn_TT VARCHAR(50),
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wAgentCodeIn   VARCHAR(14),
		--wIOUAmount		NUMERIC(22,4) DEFAULT 0,
		wCurrCode_TT   VARCHAR(50),
		wCurrCode      VARCHAR(3),
		wRollingAmount NUMERIC(22, 4) DEFAULT 0
	);
	-- End ---------------------------------------

	--dhml

	--SELECT *
	--FROM @RtnList;
	--RETURN;
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	declare @sAgentCodeIn varchar(14)

	-- Check Agent Exists
	if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	begin
		Select * from @RtnList
		return 
	end 

	-- Get Current Date of Shift

	Set @sCutOffDate = CONVERT(date, getdate())
   
    EXEC spqGetCurrShiftYearMth @sYearMth OUTPUT; 

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sCutOffDate = '2014-05-28';
		SET @sYearMth = '201405'
	END

	-- Get AgentCodeIn from Master
	--Select @sAgentCodeIn = wAgentCodeIn    
	--	From mAgent m WITH (NOLOCK) Where (wAgentCode= @pAgentCode Or wAgentCode_Old = @pAgentCode) and wType='AGENT'
	SELECT @sAgentCodeIn = @pAgentCodeIn
		 
	-------------------------------------------------------------------------------------------------------------------------------
	INSERT INTO
    	@RtnList
    			( RowID,
    			  wCompNo_TT,
    			  wCompNo,
    			  wCompCName,
    			  wCageCodeIn_TT,
    			  wCageCodeIn,
    			  wCageCName,
    			  wAgentCodeIn,
    			  wCurrCode_TT,
    			  wCurrCode,
    			  wRollingAmount )
	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
		'TT_COMPANY' as wCompNo_TT,
        comp.wCompNo, 
		comp.wCName AS wCompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
        cage.wCageCodeIn,
		cage.wCName AS wCageCName,
        @sAgentCodeIn AS wAgentCodeIn,
		--totalIou.wAmount as wIOUAmount,
		'TT_CURRENCY' as wCurrCode_TT,
		rolling.wCurrCode,
        ISNULL(rolling.wAmount, 0) AS wRollingAmount
    FROM
		dbo.mCage AS cage (NOLOCK)
	LEFT JOIN mCompany comp WITH (NOLOCK)
		ON comp.wCompNo = cage.wCompNo
    LEFT JOIN
	/*
    -- Get Agent 個人 Marker 
    	(SELECT e.wCompNo, 
		SUM( case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
				isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)
			else
				isnull(wAmount,0) - isnull(wTotSetAmt,0)
			end) AS wAmount
        FROM
        	eIOUTran e WITH (NOLOCK)
		Inner join 
			mCompany mc on mc.wCompNo = e.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
		AND   
            wTranType IN ('SO','IO','CIO')
		AND
        	e.wStatus = 'O'
		AND
		    wCurDateTime < @sCutOffDate + 1
		AND
			(e.wCurrCode = @pCurrCode or @pCurrCode = '')
		AND 
			(mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
        GROUP BY
        	e.wCompNo 
        ) AS totalIou ON totalIou.wCompNo = comp.wCompNo 
    LEFT JOIN
	*/
-- Get Rolling
    	(Select rd.wCompNo , rd.wCageCodeIn, rd.wCurrCode, sum(isnull(rd.wRolling,0)) as wAmount

			--case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
			--	sum(ISNULL(rd.wRolling, 0))
			--else
			--	sum(ISNULL(rd.wRollingHKD, 0))
			--end as wAmount 
    			From mSettlePeriod s WITH (NOLOCK) 
				inner Join eRollTranDtl rd WITH (NOLOCK) on rd.wPeriodCodeIn=s.wPeriodCodeIn
				inner Join eRollTran t WITH (NOLOCK) on t.wTranNo=rd.wTranNo
				inner join mCompany mc on mc.wCompNo = rd.wCompNo
				INNER JOIN 
				(SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE  
				(
					wEffectYearMth <= @sYearMth
				AND (
						wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					))
				) mal ON rd.wAgentCodeIn = mal.wAgentCodeIn			
			Where mal.wLvlAgentCodeIn = @sAgentCodeIn  
				And s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') in ('','BX','B','BG')
				AND (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
				AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode 
		) AS rolling ON rolling.wCompNo  = comp.wCompNo AND rolling.wCageCodeIn = cage.wCageCodeIn

	where comp.wStatus='A' and comp.wNotForRolling = 0 AND cage.wStatus = 'A'

    --------------------------------------------------------------------------------------------------------------
    INSERT INTO
    	@RtnList
    			( RowID,
    			  wCompNo_TT,
    			  wCompNo,
    			  wCompCName,
    			  wCageCodeIn_TT,
    			  wCageCodeIn,
    			  wCageCName,
    			  wAgentCodeIn,
    			  wCurrCode_TT,
    			  wCurrCode,
    			  wRollingAmount )
    SELECT
    	0 AS RowID,
		'TT_COMPANY' as wCompNo_TT,
		0 as CompNo,
		N'總計' AS CompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
		'' as wCageCodeIn,
		N'總計' AS wCageCName, 
        @sAgentCodeIn AS AgentCodeIn,
		--SUM(wIOUAmount) AS wIOUAmount,
		'TT_CURRENCY' as wCurrCode_TT,
		wCurrCode,
        SUM(wRollingAmount) AS wRollingAmount        
    FROM
    	@RtnList 
	GROUP BY wCurrCode 
    --------------------------------------------------------------------------------------------------------------
	-- Return
	SELECT * FROM @RtnList where wRollingAmount<>0 order by RowID  
END

SET ANSI_NULLS ON