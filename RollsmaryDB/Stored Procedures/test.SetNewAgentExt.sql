SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

create PROCEDURE [test].[SetNewAgentExt]
	(
	  @pAgentCodeIn VARCHAR(14)	  
	)
AS
SET NOCOUNT ON;
SET XACT_ABORT ON;
	
BEGIN TRY
	DECLARE @sBeginTranCount		INT = @@trancount;
	DECLARE @sProcedureName NVARCHAR(2000) = OBJECT_NAME(@@PROCID);
	DECLARE @sRtnCode INT;
	DECLARE @sRtnMessage NVARCHAR(2000);


	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
	IF ISNULL(@pAgentCodeIn, '')=''
    BEGIN 
		SET @sRtnCode = 9
		SET @sRtnMessage = N'沒有新戶口 - wAgentCodeIn'
		RAISERROR (@sRtnMessage, 19, 1)
	END 

	DECLARE @p3 xml
	set @p3=convert(xml,N'<DataSet><Record 
		wAgentCodeIn="' + @pAgentCodeIn+ '" 
		wUpdBy="1000000000" 
		wUpdDt="'  + convert(VARCHAR(50), SYSUTCDATETIME()) +'" 
		wStopM="N" wStopMRecoverCount="0" wStopSettleTran="N" wCreditBlackList="N" wStopExp="N" wExpAutoPay="N" wMarketLevelType="EMPTY" wSmallAmount="N" wRollSMSUnderAgent="N" wDownloadSunCityApp="N" wSubscribeSunCity="N" wIntroSunChat="N" wDoNotDistrubList="N" wInternalUse="N" wBindingSunAppTel="" wIsSupremacy="N" wStoreOutPeriodLimit="N" wStoreOutPeriodLimitAmt="0" wStoreOutOneTimeLimit="N" wStoreOutOneTimeLimitAmt="0" wIsManualAgentType="N" wIsPatron="N" wIsMDCount="N" wMDAdjust="0" wIsNewsSubscripted="N" wIsIntroSunChat="N" wIsOnDontDisturbList="N" wExtGrpProfitRate="0" wIsExtGrp="N" wLabelCashSecretPlay="N" wLabelCreditSecretPlay="N" wLabelIsFreeMargin="N" wIsFamous="N" wSunAppTransferLimit="1000000" wIsSpecApprovedCredit="N" wMDBossSex="N" wAuRemark="N" wIsSpecialCreateAcct="N" wIsSpecialCreateQualified="I" wIsActivatePoker="N" wIsInsurePoker="N" wIsPokerMNotic="N"/></DataSet>')
	declare @p8 int
	set @p8=0
	declare @p9 nvarchar(200)
	set @p9=N''
	declare @p10 int
	set @p10=0
	exec sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentExt] @pXML = @p0, @pActionType = @p1, @pMainCompNo = @p2, @pRtnTable = @p3, @pNonceToken = @p4, @pErrCode = @p5 OUTPUT, 
	@pErrMsg = @p6 OUTPUT',N'@p0 xml,@p1 char(1),@p2 int,@p3 char(1),@p4 varchar(8000),@p5 int output,@p6 nvarchar(200) output,@RETURN_VALUE int output',@p0=@p3,@p1='U',@p2=10,@p3='Y',@p4=NULL,@p5=@p8 output,@p6=@p9 output,@RETURN_VALUE=@p10 output
	select @p8, @p9, @p10

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END
	
	SELECT @sRtnCode=0, @sRtnMessage='Successful';

	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 
	RETURN 0

END TRY
BEGIN CATCH
DECLARE
    @xstate             INT;
 
	SELECT	@xstate = XACT_STATE();
	SELECT @sRtnCode = ERROR_NUMBER();
	SELECT @sRtnMessage = ERROR_MESSAGE();	
	
	--SELECT @xstate   ;
	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp		
	    ROLLBACK;
	END
	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 

   RETURN -1

END CATCH
GO
