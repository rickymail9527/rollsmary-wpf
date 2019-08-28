SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SC_GetRequestIDRemainTime]
(	
	/*
		SC:
		1.4 Get The Request ID's Alive Time (Remain Time in Seconds)
		
		RollsMary.WebAPI\RollsMary.WebAPI.SC\Controllers\V1\ApiSCController.cs
	*/

	-- exec [apiGet].[SC_GetRequestIDRemainTime] '99000000010001', 0, ''
	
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
	, @sStartDateTime datetime2(7)
	, @sRemainTime int=0
	, @sMaxTimeOut int
	, @sRequestID bigint
	, @sGetCurDateTime datetime2(7)= dbo.fnUTC8Now()
	, @sIS_DISABLE_RM_OTP VARCHAR(1) = 'N'
	, @sResetOTPCnt INT = 0

	--Checking------------------------------------------------------------------------------------------------
	-- Load Config
	
	SELECT @sIS_DISABLE_RM_OTP = ISNULL(wValue,'N') FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_DISABLE_RM_OTP'
	SELECT @sMaxTimeOut=cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_ONETIMEPASS_TIMEOUT'
	set @sMaxTimeOut=isnull(@sMaxTimeOut,0)
	
	SET @sRequestID =cast(@pRequestID as bigint)

	if not exists (Select RowID from eApiAuthTran with (nolock) where wType IN ('SUN','SUNTRIP') and RowID = @sRequestID)
	begin
		SET @pCode = 5;
		SET @pMsg = N'RequestID Not Found';		
	end
	else
	begin
		Select @sStartDateTime =wCurDateTime, @sStatus=wStatus, @sResetOTPCnt = wResetOTPCnt from eApiAuthTran with (nolock) where wType IN ('SUN','SUNTRIP') and RowID = @sRequestID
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
		END
        ELSE IF (@sIS_DISABLE_RM_OTP = 'Y' AND @sResetOTPCnt = -1)
		begin
			SET @pCode = 9;
			SET @pMsg = N'SetSMS'
			SET @sRemainTime = -1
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
