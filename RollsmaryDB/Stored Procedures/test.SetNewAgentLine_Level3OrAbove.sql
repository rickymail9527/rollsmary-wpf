SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*

-- Remove Whole Line #
-- EXEC qa.SetDeleteAgentLine '#'

-- Add level 1 to 2
-- EXEC [qa].[SetNewAgentLine_Level1To2] '#', '#A'

-- Line 1
EXEC [qa].[SetNewAgentLine_Level3OrAbove] '#', '#A', '1', N'測試員1', 'Tester1', 3,'',''
  
-- Line 1
EXEC [qa].[SetNewAgentLine_Level3OrAbove] '#', '#A1', '9999', N'測試員9999', 'Tester9999', 4,'',''

-- Line 2 and down level 4
EXEC [qa].[SetNewAgentLine_Level3OrAbove] '#', '#A1', '', N'陳世紀', 'BB Chan', 4, '#AB', '#11','',''

-- Line 2 and down level 5
EXEC [qa].[SetNewAgentLine_Level3OrAbove] '#', '#AB', '8888', N'陳8紀', 'BB. 8 Chan', 5, '', ''

-- Line 2 and down level 6
EXEC [qa].[SetNewAgentLine_Level3OrAbove] '#', '#AB8888', '7103', N'陳87紀', 'BB. 7103 Chan', 6, '', ''

*/

CREATE  PROCEDURE [test].[SetNewAgentLine_Level3OrAbove] (
	@pLineGrp NVARCHAR(10)='#'	,
	@pUpLvlAgentCode_Old NVARCHAR(100),	
	@pNewAgentCode NVARCHAR(40),
	@pNewAgentCName NVARCHAR(100),
	@pNewAgentEName NVARCHAR(80),
	@pNewAgentLevel INT = 3,
	@pNewShareGrp NVARCHAR(10)='',
	@pNewGroupNo NVARCHAR(10)=''
)
AS 
SET NOCOUNT ON;
SET XACT_ABORT ON  
	
BEGIN TRY
	DECLARE @sBeginTranCount		INT = @@trancount;
	DECLARE @sProcedureName NVARCHAR(2000) = OBJECT_NAME(@@PROCID);
	DECLARE @sRtnCode INT;
	DECLARE @sRtnMessage NVARCHAR(2000);
	DECLARE @sUpLvlAgentCodeIn VARCHAR(14);
	DECLARE @sNewAgentCodeIn VARCHAR(14);
	DECLARE @sShareGrp NVARCHAR(20);
	DECLARE @sAgentNo VARCHAR(100);
	DECLARE @sIsShareGrp VARCHAR(1)=' ';
	DECLARE @sShareLevel VARCHAR(1)='1';

	--IF @sBeginTranCount = 0 BEGIN
	--	BEGIN TRAN
	--END
	PRINT 'running... ' + @sProcedureName;

	-- Checking Input parameters
	IF NOT EXISTS (SELECT COUNT(1) FROM dbo.mAgent m WHERE m.wLineGrp =@pLineGrp)
	BEGIN
	    SET @sRtnCode = 2
		SET @sRtnMessage = N'Line Not Existed'
		RAISERROR (@sRtnMessage, 12, 1)
	END
	ELSE IF NOT EXISTS (SELECT COUNT(1) FROM dbo.mAgent WHERE wAgentCode =@pNewAgentCode AND wLineGrp= @pLineGrp AND wAgentLevel=@pNewAgentLevel AND wStatus='A')
    BEGIN 
		SET @sRtnCode = 3
		SET @sRtnMessage = N'戶口己存在'
		RAISERROR (@sRtnMessage, 13, 1)
	END 
	ELSE IF NOT EXISTS (SELECT COUNT(1) FROM dbo.mAgent WHERE wAgentCode_Old =@pUpLvlAgentCode_Old AND wLineGrp= @pLineGrp AND wAgentLevel=(@pNewAgentLevel-1) AND wStatus='A' AND wIsShareGrp='Y')
    BEGIN 
		SET @sRtnCode = 4
		SET @sRtnMessage = N'上線戶口不存在'
		RAISERROR (@sRtnMessage, 14, 1)
	END 
	ELSE IF ISNULL(@pNewAgentCode, '')='' AND ISNULL(@pNewShareGrp, '')=''
    BEGIN 
		SET @sRtnCode = 5
		SET @sRtnMessage = N'沒有新戶口 - 號碼'
		RAISERROR (@sRtnMessage, 15, 1)
	END 
	ELSE IF ISNULL(@pNewAgentCName, '')=''    BEGIN 
		SET @sRtnCode = 6
		SET @sRtnMessage = N'沒有新戶口 - 中文名'
		RAISERROR (@sRtnMessage, 16, 1)
	END 
	ELSE IF ISNULL(@pNewAgentEName, '')=''
    BEGIN 
		SET @sRtnCode = 7
		SET @sRtnMessage = N'沒有新戶口 - 英文名'
		RAISERROR (@sRtnMessage, 17, 1)
	END 

	-- Get Info.
	DECLARE @sUpLvlAgentCode NVARCHAR(100)
	DECLARE @sUpLvlGroupNo NVARCHAR(10)

	SELECT @sUpLvlAgentCodeIn = wAgentCodeIn, @sUpLvlAgentCode = wAgentCode, @sShareGrp =wShareGrp , @sUpLvlGroupNo = wGroupNo	
	--SELECT  wAgentCodeIn,  wAgentCode, wShareGrp , wGroupNo
	FROM dbo.mAgent 
	WHERE 
		--wAgentCode_Old ='#A' AND wLineGrp= '#' AND wAgentLevel=2 AND wStatus='A' AND wIsShareGrp='Y'
		wAgentCode_Old =@pUpLvlAgentCode_Old AND wLineGrp= @pLineGrp AND wAgentLevel=(@pNewAgentLevel-1) AND wStatus='A' --AND wIsShareGrp='Y'
	
	-- update for New Share Line
	------------------
	
	SELECT @sAgentNo = @pNewAgentCode;

	IF (ISNULL(@pNewShareGrp,'') !='')
	BEGIN
		SELECT @sShareGrp = @pNewShareGrp, @sUpLvlGroupNo = @pNewGroupNo, @sShareLevel='2', @sIsShareGrp='Y';
    END 

	---------------------

	DECLARE @sCurDateTimeDateStr  VARCHAR(50) = CONVERT(VARCHAR(50), sysdatetime());
	declare @p4 int
	set @p4=0
	declare @p5 nvarchar(2000)
	set @p5=N'OK'
	declare @p7 XML
	set @p7=convert(xml,N'<DataSet><Record 
		RowID="0" 
		wCompNo="10" 
		wCageCodeIn="1000000001" 
		wAgentCode="'+ @sUpLvlGroupNo + @pNewAgentCode +'" 
		wAgentCodeIn="." 
		wCName="'+ @pNewAgentCName +'" 
		wEName="'+ @pNewAgentEName +'" 
		wSex="M" 
		wTelSMS="+863452343344" 
		wTelSMS_Roll="" 
		wIDType="ID" 
		wNationality="" 
		wLang1="CN" 
		wLang2="EN" 
		wWebPassword="5olbS3eIgXMRTnjd84Bz7Q==" 
		wAgentLevel="'+CAST(@pNewAgentLevel AS VARCHAR) +'" 
		wUpLvlAgentCodeIn="'+ @sUpLvlAgentCodeIn +'" 
		wAccountType="1" 
		wCreateDate="2015-10-05 00:00:00.000000" 
		wLineGrp="'+@pLineGrp+'" 
		wStatus="A" wType="AGENT" wUpdBy="1000000000" 
		wUpdDt="2019-05-09 15:46:22.239719" 
		wTelSMS_IOU="" 
		wStoreLock="N" 
		wStoreNegative="N" 
		wIsShareGrp="'+ @sIsShareGrp +'" 
		wShareLevel="'+ @sShareLevel +'" 
		wStoreNoInt="N" 
		wTelSMS_Exp="" 
		wAuthBy="0" wGroupNo="'+ @sUpLvlGroupNo + '"
		wAgentNo="'+ @sAgentNo +'" 
		wAgentCode_Old="'+@sShareGrp + @pNewAgentCode + '" 
		wShareGrp="'+ @sShareGrp +'" 
		wSpokenLang="" 
		wSpokenOther="" 
		wWrittenLang="" 
		wContactMethod="" 
		wCanBeElite=" " 
		wIsInterestedInGoft=" " 
		wIsBindingMobileSunApps=" " 
		wIsNameCardProvided=" " 
		wOverseasVIPExp=" " 
		wOverseasVIPExpDtl="" 
		wAgentType="" 
		wLevelType=""
		wHoldStoreCashChip="0" 
		wStoreNegativeAmt="0" 
		wOverseasArea=""
		wIOUContractNo="" 
		wCashIOUContractNo=""
		wIsDirectCreditAcc="N"
		wNoIVR="N" 
		wEliteMember=""
		wTelebetCurrCode="CNY"
		wIsSysTelbPw="Y" 
		wTelbCashType="CREDIT" 
		wNationalityDesc=""/>
		</DataSet>')

		SELECT @p7 AS p7;
    /*
	set @p7=convert(xml,N'<DataSet><Record RowID="0" wCompNo="10" wCageCodeIn="1000000001" 
	wAgentCode="'+ @sUpLvlGroupNo + @pNewAgentCode +  '"  
	wAgentCodeIn="." 
	wCName="'+ @pNewAgentCName+ '"  
	wEName="'+ @pNewAgentEName+ '" 
	wSex="M" 
	wTelSMS="+863452343344" 
	wTelSMS_Roll="" wIDType="ID" wNationality="" wLang1="CN" wLang2="EN" wWebPassword="YH+9faR+WyU21EzIXOSfAQ==" 
	wAgentLevel="3" 
	wUpLvlAgentCodeIn="' + @sUpLvlAgentCodeIn + '" 
	wAccountType="1" 
	wCreateDate="' + @sCurDateTimeDateStr +'" 
	wLineGrp="' + @pLineGrp + '" 
	wStatus="A" wType="AGENT" wUpdBy="1000000000" 
	wUpdDt="' + @sCurDateTimeDateStr +'" 
	wTelSMS_IOU="" wStoreLock="N" wStoreNegative="N" wIsShareGrp=" " wShareLevel="1" wStoreNoInt="N" wTelSMS_Exp="" wAuthBy="0" 
	wGroupNo="' + @sUpLvlGroupNo + '" 
	wAgentNo="' + @pNewAgentCode + '" 
	wAgentCode_Old="' + @sShareGrp + @pNewAgentCode  +'" 
	wShareGrp="' + @sShareGrp +'" 
	wSpokenLang="" wSpokenOther="" 
	wWrittenLang="" wContactMethod="" 
	wCanBeElite=" " wIsInterestedInGoft=" " 
	wIsBindingMobileSunApps=" " 
	wIsNameCardProvided=" " 
	wOverseasVIPExp=" " wOverseasVIPExpDtl="" 
	wAgentType="" wLevelType="" wHoldStoreCashChip="0" 
	wStoreNegativeAmt="0" wOverseasArea="" wIOUContractNo="" 
	wCashIOUContractNo="" wIsDirectCreditAcc="N" wNoIVR="N" 
	wEliteMember="" wTelebetCurrCode="CNY" wIsSysTelbPw="Y" 
	wTelbCashType="CREDIT" wNationalityDesc=""/></DataSet>'
	)*/
	DECLARE @p9 xml
	set @p9=convert(xml,N'<DataSet>
			<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="86" wTel="3452343344" wSMSGrp="SMS_GRP_ACCOUNT" wSeq="0" wCountryCode="CHN" RecordState="I"/>
			<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="86" wTel="1232134421" wSMSGrp="TEL_GRP_TEL" wSeq="0" wCountryCode="CHN" wSunBinding="N" RecordState="I"/>
			</DataSet>')
	DECLARE @p10 xml
	SET @p10=convert(xml,N'<DataSet><Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" 
	RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record 
	RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" 
	wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="APP_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="SMS_UO" wStatus="A" RecordState="I"/><Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="APP_UO" wStatus="A" RecordState="I"/></DataSet>')
	DECLARE @p11 int
	SET @p11=NULL
	EXEC sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentInsert] @pSessionInfo = @p0, @pRtnCode = @p1 OUTPUT, @pErrMessage = @p2 OUTPUT, @pRowCompNo = @p3, @pMAgent = @p4, @pIsSyncOthLineGrp = @p5, @pUsrSMSTel = @p6, @pUsrSMSGroupSet = @p7',N'@p0 nvarchar(4000),@p1 int output,@p2 nvarchar(2000) output,@p3 int,@p4 xml,@p5 bit,@p6 xml,@p7 xml,@RETURN_VALUE int output',@p0=N'',@p1=@p4 output,@p2=@p5 output,@p3=10,@p4=@p7,@p5=1,@p6=@p9,@p7=@p10,@RETURN_VALUE=@p11 output
	SELECT @p4, @p5, @p11

	/*
	DECLARE @p4 int
	set @p4=0
	declare @p5 nvarchar(2000)
	set @p5=N'OK'
	declare @p7 xml
	set @p7=convert(xml,N'<DataSet><Record RowID="0" wCompNo="10" wCageCodeIn="1000000001" 
	wAgentCode="'+ @pNewAgentCode +  '" 
	wAgentCodeIn="." 
	wCName="'+ @pNewAgentCName+ '" 
	wEName="'+ @pNewAgentEName+ '" 
	wSex="M" wTelSMS="" wTelSMS_Roll="" wIDType="ID" wNationality="" wLang1="CN" wLang2="EN" wWebPassword="In2knup4ER5uvBZu6i56Xw==" wAgentLevel="3" 
	wUpLvlAgentCodeIn="' + @sUpLvlAgentCodeIn + '" 
	wAccountType="1" wCreateDate="2015-10-05 00:00:00.000000" wLineGrp="#" wStatus="A" wType="AGENT" wUpdBy="1000000000" 
	wUpdDt="' + CONVERT(VARCHAR(50), SYSDATETIME()) +'" wTelSMS_IOU="" wStoreLock="N" wStoreNegative="N" wIsShareGrp=" " wShareLevel="1" wStoreNoInt="N" wTelSMS_Exp="" wAuthBy="0" wGroupNo="" 
	wAgentNo="' + @pNewAgentCode + '" 
	wAgentCode_Old="' + @sShareGrp + @pNewAgentCode  +'" 
	wShareGrp="' + @sShareGrp +'" 
	wSpokenLang="" wSpokenOther="" wWrittenLang="" wContactMethod="" wCanBeElite=" " wIsInterestedInGoft=" " wIsBindingMobileSunApps=" " wIsNameCardProvided=" " wOverseasVIPExp=" " wOverseasVIPExpDtl="" wAgentType="" wLevelType="" wHoldStoreCashChip="0" wStoreNegativeAmt="0" wOverseasArea="" wIOUContractNo="" wCashIOUContractNo="" wIsDirectCreditAcc="N" wNoIVR="N" wEliteMember="" wTelebetCurrCode="CNY" wIsSysTelbPw="Y" wTelbCashType="CREDIT" wNationalityDesc=""/></DataSet>')
	declare @p9 xml
	set @p9=convert(xml,N'<DataSet/>')
	declare @p10 xml
	set @p10=convert(xml,N'<DataSet>
		<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
		<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="APP_UO" wStatus="A" RecordState="I"/></DataSet>')
	declare @p11 int
	set @p11=0
	exec sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentInsert] @pSessionInfo = @p0, @pRtnCode = @p1 OUTPUT, @pErrMessage = @p2 OUTPUT, @pRowCompNo = @p3, @pMAgent = @p4, @pIsSyncOthLineGrp = @p5, @pUsrSMSTel = @p6, @pUsrSMSGroupSet = @p7',N'@p0 nvarchar(4000),@p1 int output,@p2 nvarchar(2000) output,@p3 int,@p4 xml,@p5 bit,@p6 xml,@p7 xml,@RETURN_VALUE int output',@p0=N'',@p1=@p4 output,@p2=@p5 output,@p3=10,@p4=@p7,@p5=1,@p6=@p9,@p7=@p10,@RETURN_VALUE=@p11 output
	select @p4, @p5, @p11

	*/
	SELECT * FROM dbo.mAgent WHERE wAgentCode = @pNewAgentCode AND wUpLvlAgentCodeIn = @sUpLvlAgentCodeIn AND wLineGrp= @pLineGrp AND wAgentLevel=@pNewAgentLevel

	IF ((@p11 <> 0) OR (NOT EXISTS (SELECT * FROM dbo.mAgent WHERE wAgentNo = @pNewAgentCode AND wUpLvlAgentCodeIn = @sUpLvlAgentCodeIn AND wLineGrp= @pLineGrp AND wAgentLevel=@pNewAgentLevel)))
    BEGIN 
		SET @sRtnCode = 8
		SET @sRtnMessage = N'執行錯誤 - 沒有新戶口 (wAgentCodeIn)'
		RAISERROR (@sRtnMessage, 18, 1)
	END 
	DECLARE @RETURN_VALUE INT 

	-- Get Info.
	SELECT @sNewAgentCodeIn =wAgentCodeIn FROM dbo.mAgent WHERE wAgentCode = @pNewAgentCode AND wUpLvlAgentCodeIn = @sUpLvlAgentCodeIn AND wLineGrp= @pLineGrp AND wAgentLevel=@pNewAgentLevel;

	EXEC @RETURN_VALUE = qa.SetNewAgentExt @pAgentCodeIn =@sNewAgentCodeIn
	
	IF (@RETURN_VALUE <>0)
	BEGIN
		SET @sRtnCode = 10
		SET @sRtnMessage = N'Fail to add mAgentExt table'
		RAISERROR (@sRtnMessage, 110, 1)
	END     
	
	
	--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	--    COMMIT
	--END
	
	SELECT @sRtnCode=0, @sRtnMessage='Successful: ' + @sProcedureName;

	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 
	RETURN 0

END TRY
BEGIN CATCH	
	DECLARE
    @xstate             INT;
 
	SELECT	@xstate = XACT_STATE();
	SELECT @sRtnCode = ERROR_NUMBER();
	SELECT @sRtnMessage = ERROR_MESSAGE();	
	
	SELECT @xstate   ;
	--IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
	--	-- transaction created within this sp		
	--    ROLLBACK;
	--END
	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 

   RETURN -1
  
END CATCH
GO
