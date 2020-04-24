SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[TG_GetRequestIDRemainTime]
(	
	/*
		Travel Global (TG):
		1.2 Get The Request ID's Alive Time (Remain Time in Seconds)
		
		RollsMary.WebAPI\RollsMary.WebAPI.TG\Controllers\V1\ApiTGController.cs
	*/

	-- exec [apiGet].[TG_GetRequestIDRemainTime] '99000000010001', 0, ''
	
	@pRequestID	varchar(14),
	@pCode INT = 0 OUTPUT,
	@pMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	
	
	declare  @sRtnLst as TABLE
	(   		
		wRemainTime	int	default (0)
    );

	--FOR DBML
	--Select * from @sRtnLst
	--return 


	declare @sStatus varchar(10)
	declare @sStartDateTime datetime2(7)
	declare @sRemainTime int=0
	declare @sMaxTimeOut int
	declare @sRequestID bigint
	
	

	--Checking------------------------------------------------------------------------------------------------
	-- Load Config
	
	SELECT @sMaxTimeOut=cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_ONETIMEPASS_TIMEOUT'
	set @sMaxTimeOut=isnull(@sMaxTimeOut,0)

	declare @sGetCurDateTime datetime2(7)= dbo.fnUTC8Now()
	
	set @sRequestID =cast(@pRequestID as bigint)

	if not exists (Select RowID from eApiAuthTran with (nolock) where wType IN ('TG','SUNTRIP') and RowID = @sRequestID)
	begin
		SET @pCode = 5;
		SET @pMsg = N'RequestID Not Found';		
	end
	else
	begin
		Select @sStartDateTime =wCurDateTime, @sStatus=wStatus from eApiAuthTran with (nolock) where wType IN ('TG','SUNTRIP') and RowID = @sRequestID
		set  @sRemainTime =@sMaxTimeOut - DATEDIFF(second, @sStartDateTime, @sGetCurDateTime)
		
		if (@sStatus='C')
		begin
			SET @pCode = 7;
			SET @pMsg = N'Completed'
			SET @sRemainTime = 0
		end
		else if (@sStatus='F')
		begin
			SET @pCode = 8;
			SET @pMsg = N'Failed'
			SET @sRemainTime = 0
		end
		else if (@sRemainTime<=0)
		begin
			SET @pCode = 6;
			SET @pMsg = N'Expired'
			SET @sRemainTime = 0
		end
	end

	insert into @sRtnLst (wRemainTime)
		select @sRemainTime 

	
	if isnull(@pCode,0)=0 and @sStatus='O'
	begin
		set @pCode=20
		set @pMsg ='Active'
	end
	else if isnull(@pCode,0)=0
	begin
		set @pCode=999
		set @pMsg ='Not expected Error'
	end

	--Return 
	Select 
		wRemainTime 
	from 
		@sRtnLst

end

GO
