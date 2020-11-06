SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummaryCustRatio]
(
	/*
		exec spq.GetAgentSummaryCustRatio '', '', '1000010180', 10, '','macau', '201407'
		exec spq.GetAgentSummaryCustRatio '', '', '1000010180', 0, '','macau', ''
	*/
	@pLineGrp AS		NVARCHAR(10),
    @pAgentCode AS		NVARCHAR(20),
    @pAgentCodeIn AS	VARCHAR(14),
    @pCompNo AS			INT = 0,
	@pCageCodeIn AS		VARCHAR(14),
	@pIncludeTerminate	VARCHAR='',
	@pLocation			VARCHAR(50)='macau',
	@pYearMth	AS		VARCHAR(6)=''
)
AS
BEGIN
SET NOCOUNT ON	
	
	-- edmx
	/*
	 Select
		wRowID = CAST(0 AS INT),
		wYearMth = CAST('' AS VARCHAR(6)),
		wCntGambler = CAST(0 AS INT),
		wCntAgent = CAST(0 AS INT)
	return
	*/

	declare @sStartYearMth varchar(6)
	declare @sEndYearMth varchar(6)
	declare @sDefCompNo int
	set @sDefCompNo =10
	declare @sDefCageCodeIn varchar(14)
	Select @sDefCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefCompNo AND wCageCode ='001'

	SELECT @sEndYearMth=max(wYear+wMonth) FROM mSettlePeriod s  WITH (NOLOCK)
		inner Join (SELECT Max(wDate) as wDate FROM eCompShift  WITH (NOLOCK) WHERE wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate

	Select @sStartYearMth=format(DATEADD(month, -2, Max(wDate)),'yyyyMM') FROM eCompShift  WITH (NOLOCK) WHERE wComplete=0


	IF (@pAgentCode != '' AND @pAgentCodeIn = '')
	BEGIN
		-- PRINT @pAgentCode;		
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK)
				WHERE (@pIncludeTerminate!='' OR wStatus='A') AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH')
	END	

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartYearMth)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCustWinLossTran VARCHAR(1);

	SET @sTable = 'eCustWinLossTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT; 	

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
	), cteCustAgentTypeDtl AS (
		SELECT 
			wYearMth = CONCAT(p.wYear, p.wMonth),
			wCntAgent = sum(case when e.wAgentType ='AGENT' then 1 else 0 end),
			wCntGambler = sum(case when e.wAgentType ='GAMBLERS' then 1 else 0 end)
			FROM cteAllCustWinLossTran e WITH (NOLOCK)
			inner join dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=e.wCompNo and p.wCageCodeIn = e.wCageCodeIn
			and e.wDate between  p.wStartDate and p.wEndDate 
			inner join dbo.mCustomer c WITH (NOLOCK) on c.RowID =e.wCustomerRid 
			where (p.wYear+p.wMonth between @sStartYearMth and @sEndYearMth) and c.wAgentCodeIn =@pAgentCodeIn 				  
			group by p.wYear ,p.wMonth
	)
    
	SELECT 
		wRowID = cast((ROW_NUMBER() OVER (Order by a.wAgentCodeIn)) as int),
		wYearMth = CONCAT(p.wYear, p.wMonth),
		wCntGambler = isnull(cust.wCntGambler, 0),
		wCntAgent = isnull(cust.wCntAgent, 0)
	FROM
		mSettlePeriod p WITH (NOLOCK) 		
	LEFT JOIN 
		cteCustAgentTypeDtl cust ON CONCAT(p.wYear, p.wMonth) = cust.wYearMth 
	LEFT JOIN 
		dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn=@pAgentCodeIn 
	WHERE
		(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
	AND
		a.wAgentCodeIn = @pAgentCodeIn
	AND
		(@pIncludeTerminate!='' OR a.wStatus='A')
	AND
		a.wType IN ('AGENT','STORE','STOREC')
	AND
		p.wCompNo =@sDefCompNo AND p.wCageCodeIn =@sDefCageCodeIn 
		AND CONCAT(p.wYear, p.wMonth) between @sStartYearMth and @sEndYearMth
	ORDER BY 
		CONCAT(p.wYear, p.wMonth) DESC

END
GO
