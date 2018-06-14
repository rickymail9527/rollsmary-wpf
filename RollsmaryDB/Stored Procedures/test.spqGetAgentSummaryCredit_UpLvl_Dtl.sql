SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [test].[spqGetAgentSummaryCredit_UpLvl_Dtl]
(
	/*
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010180','Y'
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010266'
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '3000010218'
		
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010181'
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '1000014967'
		exec test.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010291'
		
		
	*/
	
	@pAgentCodeIn	    varchar(18) = null,
	@pIsUpAgent			NVARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
)
AS
BEGIN
	SET NOCOUNT ON	
	
	Create table #sTmpLevelList (		
		wAgentCodeIn			varchar(18),
		wLvlAgentCodeIn			varchar(18),
		wLevel					int,
        wIsShare				BIT,
        wShareLevel				INT DEFAULT 1,
		wGroupHasCapital		BIT
	);
	
	--Declare  @Rtn table(
	--	RowID					BIGINT,
	--	wCompName				NVARCHAR(30) , 
	--	wSite					NVARCHAR(30) , 
	--	wAgentCodeIn			NVARCHAR(30) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wFreezeAgentCode		NVARCHAR(20) , 
	--	wFreezeAgentCName		NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					NVARCHAR(15) , 
	--	wIOUType				NVARCHAR(5) , 
	--	wType					NVARCHAR(10) , 
	--	wTranType				NVARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				NVARCHAR(5) , 
	--	wAmount					NUMERIC(18,4),
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				NVARCHAR(1),
	--	wIsCheckOut				NVARCHAR(1),
	--	wIsFreeze				NVARCHAR(1),
	--	wUpdBy					NVARCHAR(30)
	--);
	--SELECT * FROM @Rtn
	
	--CREATE   table #Rtn(
	--	wCompName				NVARCHAR(30) , 
	--	wAgentCodeIn			NVARCHAR(30) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					NVARCHAR(15) , 
	--	wIOUType				NVARCHAR(5) , 
	--	wType					NVARCHAR(10) , 
	--	wTranType				NVARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				NVARCHAR(5) , 
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				NVARCHAR(1),
	--	wIsCheckOut				NVARCHAR(1),
	--	wIsFreeze				NVARCHAR(1),
	--	wUpdBy					NVARCHAR(30)

	--);
    ---------------------------------------------------------------------
    
    DECLARE @sCurrentDate DATETIME=GETDATE(),  @sYearMth nvarchar(6)
    DECLARE @sAgentCodeIn	varchar(18), @sShareLevel INT
       
	
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'	    
	SELECT @sYearMth=max(wYear+wMonth) FROM mSettlePeriod s
		inner Join (SELECT Max(wDate) as wDate FROM eCompShift WHERE wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	 
		SET @sSHRInterfaceOn = 'Y';
	END
	SELECT 
		@sAgentCodeIn = wLvlAgentCodeIn  
	FROM 
		mAgentLevel 
	WHERE 
		wAgentCodeIn =  @pAgentCodeIn AND wAgentLevel = 1
	
	IF (@pIsUpAgent = 'N') BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END
    ----------------------------------------------------------------------------
	-- SHR_MODE ---------------------------------------------------------------- 
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel, wIsShare, wShareLevel, wGroupHasCapital
		FROM 
			dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,0,'Y') vs 
	END 
	ELSE BEGIN
		
		INSERT INTO #sTmpLevelList	
			--Select wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM mAgentLevel WHERE wLvlAgentCodeIn = @sAgentCodeIn
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel, wIsShare, wShareLevel, wGroupHasCapital
		FROM
			dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@sAgentCodeIn,0,'N') vs 
	END 
    
/*
	UPDATE
    	al
    SET
    	al.wGroupHasCapital = sub.wGroupHasCapital
    FROM
		#sTmpLevelList al 
	INNER join
		(SELECT wAgentCodeIn,wGroupHasCapital FROM mAgentLevel WHERE  wExpireYearMth ='' GROUP BY wAgentCodeIn,wGroupHasCapital) sub ON al.wAgentCodeIn = sub.wAgentCodeIn 
*/
    SELECT @sShareLevel = a.wShareLevel FROM mAgent a WHERE wAgentCodeIn = @sAgentCodeIn   
--Select * from #sAfterRtnList order by wRefNo
--Select * from @sCompList
--Select * from @sAgentList
--select * from #sTmpLevelList
--SELECT * FROM cteSubShareHolder
--RETURN;
    
			SELECT 
				wSite = '',
				wCompName = '',
				--wAgentCodeIn = ecf.wIOUAgentCodeIn,
				wAgentCodeIn = ecf.wAgentCodeIn,
				ag.wAgentCode,
				ag.wAgentCode_Display,
				wAgentCName = ag.wCName,
				wFreezeAgentCode = ag2.wAgentCode,
				wFreezeAgentCName = ag2.wCName,
				wCurrDateTime = ecf.wStartDate,
				wCheckOutDateTime = ecf.wStartDate,
				wRefNo = ecf.wIOURefNo,
				wIOUType = 'FM',
				wType = 'N',
				wTranType = '',
				wCustomerRid = -1 ,
				ecf.wCurrCode,
				wAmount = ecf.wFreezeAmtHKD,
				wOutStanding = ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD,
				wDaysPassed = 0 ,
				wRemark = '',
				wCreditDay = 0,
				wIsNormalM = 'N',
				wIsCheckOut = 'Y',
				wIsFreeze = 'Y',
				wUpdBy = -1
			FROM
					eCapitalTranFreezeDtl  ecf
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = ecf.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				INNER JOIN
					mAgent ag2 on ag2.wAgentCodeIn = ecf.wAgentCodeIn
				WHERE
					ecf.wEndDate IS NULL
				AND 
					(ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD) != 0
				AND 
					ecf.wIOUType = 'IOU'
				ORDER BY wRefNo
			
		
END



GO
