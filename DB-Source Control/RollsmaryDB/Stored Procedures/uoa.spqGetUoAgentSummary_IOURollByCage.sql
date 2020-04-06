SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoAgentSummary_IOURollByCage]
(
	@pAgentCode AS VARCHAR(20)
	,@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
	-- exec [uoa].[spqGetUoAgentSummary_IOURollByCage] '1000010180'
)
AS
BEGIN
	SET NOCOUNT ON

    DECLARE @RtnList TABLE
    (
    	RowID			BIGINT,
		wCompNo			int,
		wCompCName		NVARCHAR(30),      
        wAgentCodeIn varchar(14),
		wAgentCode		NVARCHAR(20),             
        wIOUAmount		NUMERIC(22,4) DEFAULT 0,
        wRollingAmount	NUMERIC(22,4) DEFAULT 0
	);
    -- End ---------------------------------------
   
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	declare @sAgentCodeIn varchar(14)

	set @pAgentCode=upper(@pAgentCode)

	-- Get Current Date of Shift

	Set @sCutOffDate = CONVERT(date, getdate())
   
    EXEC spqGetCurrShiftYearMth @sYearMth OUTPUT; 

	-- Get AgentCodeIn from Master
	Select @sAgentCodeIn = wAgentCodeIn    
		From mAgent m WITH (NOLOCK) Where (wAgentCode= @pAgentCode Or wAgentCode_Old = @pAgentCode) and wType='AGENT'
		 
	-------------------------------------------------------------------------------------------------------------------------------
	INSERT INTO
    	@RtnList	
	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        comp.wCompNo, 
		comp.wCName AS wCompCName, 
        @sAgentCodeIn AS wAgentCodeIn,
		@pAgentCode AS wAgentCode,
		totalIou.wAmount as wIOUAmount,
        rolling.wAmount AS wRollingAmount
    FROM
    	mCompany comp WITH (NOLOCK)
    LEFT JOIN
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
            wTranType IN ('SO','IO','CIO','PO')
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
-- Get Rolling
    	(Select rd.wCompNo , 
			case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
				sum(rd.wRollingHKD)
			else
				sum(rd.wRolling)
			end as wAmount 
    			From mSettlePeriod s WITH (NOLOCK) 
				inner Join eRollTranDtl rd WITH (NOLOCK) on rd.wPeriodCodeIn=s.wPeriodCodeIn
				inner Join eRollTran t WITH (NOLOCK) on t.wTranNo=rd.wTranNo
				inner join mCompany mc on mc.wCompNo = rd.wCompNo				
			Where t.wAgentCodeIn = @sAgentCodeIn  
				And s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') in ('','BX','E')
				AND (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
				AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wCompNo 
		) AS rolling ON rolling.wCompNo  = comp.wCompNo 

	where comp.wStatus='A' and comp.wNotForRolling = 0

    --------------------------------------------------------------------------------------------------------------
    INSERT INTO
    	@RtnList
    SELECT
    	0 AS RowID,
		0 as CompNo,
		N'總計' AS CompCName,  
        @sAgentCodeIn AS AgentCodeIn,
		@pAgentCode as AgentCode,      
		SUM(wIOUAmount) AS wIOUAmount,
        SUM(wRollingAmount) AS wRollingAmount        
    FROM
    	@RtnList
    --------------------------------------------------------------------------------------------------------------
	 SELECT * FROM @RtnList order by RowID  
END

SET ANSI_NULLS ON


GO
