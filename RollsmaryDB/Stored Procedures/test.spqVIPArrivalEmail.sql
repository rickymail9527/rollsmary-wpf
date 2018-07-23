SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

------------------------------------------------------------------------------------------------------------------------
-- send Email to notice Customer Relationship dept if VIP start rolling
------------------------------------------------------------------------------------------------------------------------
--REGION Data Manipulation
CREATE PROCEDURE [test].[spqVIPArrivalEmail]
(
	@pAgentCodeIn varchar(14),
    @pCompNo INT,
	@pRolling NUMERIC(22,4),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS 
SET NOCOUNT ON 
DECLARE @sBeginTranCount BIGINT
SET @sBeginTranCount=@@trancount

IF @sBeginTranCount=0
BEGIN
	SET XACT_ABORT ON  
END

BEGIN TRY
    declare @vProc varchar(50) = 'dbo.spqVIPArrivalEmail'

    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    --Declare parameters

	DECLARE @wCompNo int
	DECLARE @wCompCName nvarchar(30)
	DECLARE @wAccountType nvarchar(10)
	DECLARE @wAgentCode nvarchar(20)
	DECLARE @wAgentCName nvarchar(30)
	DECLARE @wShareholder varchar(13) = null
	DECLARE @Recipients varchar(50) 
	DECLARE @Message nvarchar(200)
	DECLARE @Subject nvarchar(100)


	--Get Agent from vwVIPAndShareholder
	set @wAgentCode = null

	SELECT @wCompNo = wCompNo ,@wAccountType = wAccountType , @wAgentCode = wAgentCode , @wAgentCName = wCName , @wShareholder =  wShareholder
	From vwVIPAndShareholder Where wAgentCodeIn = @pAgentCodeIn

	if @wAgentCode is null begin
		return 0
	end

	--Get Comp Chinese Name From mCompany, may be it should get it from userInput?
	SELECT @wCompCName = wCName
	From mCompany Where wCompNo = @pCompNo

	--Get Recipients From mSysTable
	SELECT @Recipients = wValue
	FROM mSysTable
	Where wItemCode = 'NOTIFY_AL' and wType = 'EMAIL'

	--Check ShareHolder is null
	if @wShareholder is not null and LEN(@wShareholder) > 0 
		BEGIN	
			Set @wShareholder = '/' + N'股東'
		END
	else
		BEGIN
			Set @wShareholder = ''
		END

	--{0}戶口:({1}) {2} 於 {3} {4}萬 進場
	--Form a Message
	Set @Message = @wAccountType + @wShareholder +  N' 戶口：(' + @wAgentCode + N') ' + @wAgentCName + N' 於 ' + 
					@wCompCName + N' 本金' + FORMAT(@pRolling / 10000.0, '#,##0.####') + N'萬' + N' 進場'
	EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@Recipients,
			@subject = @Message,
			@body = @Message,
			@body_format = 'TEXT' ;


    RETURN 0

end try
begin catch
	 declare @vLogInfo nvarchar(max)    

	--Setting default parameters
	set @pRtnCode = -1
    set @vLogInfo = 
	'<AgentCodeIn:' + fns.ToString(@pAgentCodeIn) + '>'
	+ '<CompNo:' + fns.ToString(@pCompNo) + '>'
	+ '<Rolling:' + fns.ToString(@pRolling) + '>'

	--Write Log
	exec spa.WriteErrorLog @wCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output
    --exec misc.WriteLog 'SE', @vProc, 'SYSTEM', @vLogInfo, 'SYSTEM', @pRtnCode OUTPUT, @pErrMessage OUTPUT

    RETURN -1

END CATCH
--ENDREGION



GO
