SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_CustomerByAgentCode]
(
	/*
		exec spq.GetAgentSummary_CustomerByAgentCode'', '', '1000010180', 10, '','macau', '201407','H'
		exec spq.GetAgentSummary_CustomerByAgentCode'', '', '1000010180', 0, '','macau', '','D'
	*/
	@pLineGrp AS		NVARCHAR(10),
    @pAgentCode AS		NVARCHAR(20),
    @pAgentCodeIn AS	VARCHAR(14),
    @pCompNo AS			INT = 0,
	@pCageCodeIn AS		VARCHAR(14),
	@pIncludeTerminate	VARCHAR='',
	@pLocation			VARCHAR(50)='macau',
	@pYearMth	AS		VARCHAR(6)='',
	@pType		AS		VARCHAR(1)='H'
)
AS
BEGIN
SET NOCOUNT ON	
	
	-- edmx
	/*
	 Select
		 cast(0  as int)			as wRowID, 
		 cast('' as varchar(14))	as wAgentCodeIn,
		 cast('' as varchar(6))		as wYearMth,
		 cast(0 as numeric(18,4))	as wCnt_Gambler,
		 cast(0 as numeric(18,4))   as wCnt_Agent,			
		 cast(0 as numeric(18,4))   as wRatio_Gambler,
		 cast(0 as numeric(18,4))   as wRatio_Agent,
		 cast('testtest' as nvarchar(40))   as wRatioDesc	
	return
	*/

	declare @sStartYearMth varchar(6)
	declare @sEndYearMth varchar(6)
	declare @sDefCompNo int
	declare @sDefCageCodeIn varchar(14)
	set @sDefCompNo =10
	SELECT @sDefCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefCompNo AND wCageCode ='001'

	SELECT @sEndYearMth=max(wYear+wMonth) FROM mSettlePeriod s
		inner Join (SELECT Max(wDate) as wDate FROM eCompShift WHERE wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate

	Select @sStartYearMth=format(DATEADD(month, -2, Max(wDate)),'yyyyMM') FROM eCompShift WHERE wComplete=0

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sStartYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCustWinLossTran VARCHAR(1);

	SET @sTable = 'eCustWinLossTran';
	SET @sDateTime = CONCAT(@sStartYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	IF (@pAgentCode != '' AND @pAgentCodeIn = '')
	BEGIN
		-- PRINT @pAgentCode;		
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK)
				WHERE (@pIncludeTerminate!='' OR wStatus='A') AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH')
	END	

	IF @pType='H' 
	BEGIN
		;WITH cteAllCustWinLossTran AS (
			SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
		),
			cteCustAgentTypeDtl as (
			SELECT a.wAgentCodeIn, @sEndYearMth as wYearMth,
					cast(sum((case when e.wAgentType ='AGENT' then 1 else 0 end)) as numeric(18,4)) as wCnt_Agent,
					cast(sum((case when e.wAgentType ='GAMBLERS' then 1 else 0 end)) as numeric(18,4)) as wCnt_Gambler	
				FROM cteAllCustWinLossTran e WITH (NOLOCK)
				inner join dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=e.wCompNo and p.wCageCodeIn = e.wCageCodeIn
					and e.wDate between  p.wStartDate and p.wEndDate 
				inner join dbo.mCustomer c WITH (NOLOCK) on c.RowID =e.wCustomerRid 
				inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn =c.wAgentCodeIn
				where (p.wYear+p.wMonth between @sStartYearMth and @sEndYearMth)
					and a.wAgentCodeIn=@pAgentCodeIn 						  
				group by a.wAgentCodeIn
		),
		cteCustAgentType as (		
			Select wAgentCodeIn,
					cast((case when wCnt_Agent+wCnt_Gambler=0 then 
							0 
							else
								round(((wCnt_Agent /
								(wCnt_Agent+wCnt_Gambler)) *100 ),0,0)
							end	) as numeric(18,4)) as wRatio_Agent,
					cast((case when wCnt_Agent+wCnt_Gambler=0 then 
							0 
							else
								100 - round(((wCnt_Agent /
								(wCnt_Agent+wCnt_Gambler)) *100),0,0)
							end	) as numeric(18,4)) as wRatio_Gambler
			from cteCustAgentTypeDtl			
		)
		SELECT 
			cast((ROW_NUMBER() OVER (Order by a.wAgentCodeIn)) as int) as wRowID,
			a.wAgentCodeIn,		
			@sEndYearMth as wYearMth,
			cast(0 as numeric (18,4)) as wCnt_Gambler,
			cast(0 as numeric (18,4)) as wCnt_Agent,			
			cast(isnull(cust.wRatio_Gambler, 0) as numeric(18,4)) as wRatio_Gambler,
			cast(isnull(cust.wRatio_Agent, 0)  as numeric(18,4)) as wRatio_Agent,			
			cast((
			 N'玩 '+ FORMAT(isnull(cust.wRatio_Gambler, 0), '##0') +'%'
			 +' | '+
			 N'代 '+ FORMAT(isnull(cust.wRatio_Agent,   0), '##0') +'%'
			) as nvarchar(40))
			as wRatioDesc			 
		FROM
			dbo.mAgent a WITH (NOLOCK)
			left join cteCustAgentType cust on cust.wAgentCodeIn=a.wAgentCodeIn 
		WHERE
			(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
		AND
			a.wAgentCodeIn = @pAgentCodeIn
		AND
			(@pIncludeTerminate!='' OR a.wStatus='A')
		AND
			a.wType IN ('AGENT','STORE','STOREC')
	END
	ELSE
	BEGIN
		;WITH cteAllCustWinLossTran AS (
			SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentType, wCompNo, wCageCodeIn, wDate, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
		),
		cteCustAgentTypeDtl as (
			SELECT Top 20  a.wAgentCodeIn, (p.wYear+p.wMonth) as wYearMth,
					cast(sum((case when e.wAgentType ='AGENT' then 1 else 0 end)) as numeric(18,4)) as wCnt_Agent,
					cast(sum((case when e.wAgentType ='GAMBLERS' then 1 else 0 end)) as numeric(18,4)) as wCnt_Gambler	
				FROM cteAllCustWinLossTran e WITH (NOLOCK)
				inner join dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=e.wCompNo and p.wCageCodeIn = e.wCageCodeIn
					and e.wDate between  p.wStartDate and p.wEndDate 
				inner join dbo.mCustomer c WITH (NOLOCK) on c.RowID =e.wCustomerRid 
				inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn =c.wAgentCodeIn
				where (p.wYear+p.wMonth between @sStartYearMth and @sEndYearMth)
					and a.wAgentCodeIn=@pAgentCodeIn 						  
				group by p.wYear ,p.wMonth , a.wAgentCodeIn
		)		
		SELECT 
			cast((ROW_NUMBER() OVER (Order by a.wAgentCodeIn)) as int) as wRowID,
			a.wAgentCodeIn,			
			p.wYear+p.wMonth as wYearMth,
			cast(isnull(cust.wCnt_Gambler, 0) as numeric(18,4)) as wCnt_Gambler,
			cast(isnull(cust.wCnt_Agent, 0) as numeric(18,4)) as wCnt_Agent,			
			cast(0 as numeric (18,4)) as wRatio_Gambler ,
			cast(0 as numeric (18,4)) as wRatio_Agent,
			cast('' as nvarchar(40)) as wRatioDesc			
		FROM
			mSettlePeriod p  WITH (NOLOCK) 		
			left join cteCustAgentTypeDtl cust on p.wYear+p.wMonth=cust.wYearMth 
			left join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn=@pAgentCodeIn 
		WHERE
			(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
		AND
			a.wAgentCodeIn = @pAgentCodeIn
		AND
			(@pIncludeTerminate!='' OR a.wStatus='A')
		AND
			a.wType IN ('AGENT','STORE','STOREC')
		AND
			p.wCompNo =@sDefCompNo and p.wYear+p.wMonth between @sStartYearMth and @sEndYearMth
		AND p.wCageCodeIn = @sDefCageCodeIn
		ORDER BY p.wYear+p.wMonth desc
	END
END
GO
