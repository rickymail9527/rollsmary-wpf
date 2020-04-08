SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteSupportToolsLog]
(
/*
Support Tools是爲了設定戶口轉線, 電投轉線, 停用戶口,更改戶口編號.
有操作以下SP時, 會Call這個LOg
1. spa.SupportTools_ChangeAgentLine_All (戶口轉線)				
2. spa.SupportTools_ChangeTelbCustomerLine (電投轉線)				
3. spa.SupportTools_CheckAgentOutstanding (停用戶口)				
4. spa.SupportTools_ChangeAgentNo (轉戶口number)		
5. spa.SupportTools_ChangeRollTranStatus(更改轉碼卡狀態）	
6. spa.SupportTools_CloneAgentLine（複製戶口的下線到新的上線）

*/
--  2019-05-08    添加更改戶口編號
--  2019-05-16    添加更改轉碼卡狀態
--  2020-02-12    添加複製戶口的下線到新的上線
	@pSupportType VARCHAR(50),--CHANGE_AGENTLINE (戶口轉線 ) / CHANGE_TELBCUSTOMER_LINE (電投轉線) /DISABLE_AGENT (停用戶口)/CHANGE_AGENTNO (轉戶口number)/CHANGE_ROLLTRAN_STATUS(更改轉碼卡狀態）/CLONE_AGENTLINE（複製戶口的下線到新的上線）									
	@RecTable VARCHAR(50),--mAgent/mCustomer/eRollTran
	@pUpdBy BIGINT, --經手人
	@pDataXmlNew	xml, --SupportDesc
	@pDataXmlOrg	xml, --SupportDesc
	@pDataDtlXmlNew	xml,--SupportDetails, 有更新多個Record時才需要(CHANGE_TELBCUSTOMER_LINE CHANGE_AGENTLINE COPY_AGENTLINE這三個case才需要）
	@pDataDtlXmlOrg	xml,--SupportDetails, 有更新多個Record時才需要(CHANGE_TELBCUSTOMER_LINE這兩個case才需要）
	@pErrCode1		int = 0 OUTPUT,  --避免Log出錯時外面運行不了，所有SupportToolsLog的Error 不返回
	@pErrMsg1		nvarchar(200) OUTPUT
)
AS
BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @pErrCode int = 0, --避免Log出錯時外面運行不了，所有SupportToolsLog的Error 不返回
		    @pErrMsg nvarchar(200);

    ---SupportToolsLog Field Data
	DECLARE @sCompNo int,
			@sCageCodeIn varchar(10),
			@sAgentCodeIn varchar(14),
			@sRecRid	bigint,
			@sRecRidValue varchar(500),
			@sRecTable			varchar(50),
			@sSupportDesc		nvarchar(500),
			@sTempSupporDesc	nvarchar(500) = '',
			@sSupportDetails	nvarchar(MAX),
			@sUpdBy			bigint,
			@sUpdDt			datetime,
			@sRecRidList varchar(500)='',
			---@pDataXml 只有一條record 如果有@pDataDtl，那麼@pDataDtl可能會有多條record
			@sXmlRecordCount INT,   --xml記錄數
			@sRecordCountStr varchar(10),
			@sIndex		     INT;

	 DECLARE @sCutOffDate DATETIME = GETDATE();
	 DECLARE @sYear VARCHAR(4) = DATEPART(YEAR ,@sCutOffDate),
			@sMonth VARCHAR(2) = DATEPART(MONTH ,@sCutOffDate);

	DECLARE @sNewAgentCode NVARCHAR(20),
			@sOrgAgentCode NVARCHAR(20)

	SELECT  @sRecordCountStr =  CAST(@pDataDtlXmlNew.query(('count(/*/*[local-name()=''Record''])')) AS varchar(10));
	SET @sXmlRecordCount = CAST(@sRecordCountStr AS INT);

	SELECT @sUpdBy = @pUpdBy;
	SELECT @sUpdDt = GETDATE();
	SET @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wCompNo''])[1]' , 'INT');
	SET @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wCageCodeIn''])[1]' , 'varchar(14)');
	SET @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)');
	

	--用mSettlePeriod的中央賬房拿Year, Month
	SELECT  @sYear =  msp.wYear, @sMonth= msp.wMonth
			FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
			WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
	--SELECT @sYear, @sMonth


	IF @pSupportType = 'CHANGE_AGENTLINE'
	BEGIN	        
		DECLARE @sAgentCode nvarchar(20),
				@sChgUpperTo nvarchar(20),
				@sPrefixOld NVARCHAR(10) = '',
				@sPrefixNew NVARCHAR(10) = '',	
				@sOrgLineGrp nvarchar(10),
				@sNewLineGrp nvarchar(10),
				@sNewGroupNo nvarchar(10),
				@sOrgGroupNo nvarchar(15),
				@sDesc nvarchar(500),
				@sNewAgentCodeInUpper varchar(14),
				@sOldAgentCodeInUpper varchar(14),
				@sOldAgentCodeUpper nvarchar(20),
				@sNewAgentCodeUpper nvarchar(20),
				@sOldAgentNo nvarchar(20),
				@sNewAgentNo nvarchar(20),
				@sEffYearMth varchar(6);

		SET @sAgentCode = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sChgUpperTo = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wChgUpperTo''])[1]' , 'nvarchar(20)');
		SET @sPrefixOld = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wPrefixOld''])[1]' , 'nvarchar(10)');
		SET @sPrefixNew = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wPrefixNew''])[1]' , 'nvarchar(10)');
		SET @sNewLineGrp = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wNewLineGrp''])[1]' , 'nvarchar(10)')	
		SET @sOrgLineGrp = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wOldLineGrp''])[1]' , 'nvarchar(10)')	
		--SET @sRecRid = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''RowID''])[1]' , 'BIGINT');
		SET @sNewGroupNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wNewGroupNo''])[1]' , 'nvarchar(15)');
		SET @sOrgGroupNo = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wOrgGroupNo''])[1]' , 'nvarchar(15)');
		SET @sEffYearMth = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wEffYearMth''])[1]' , 'varchar(6)');

		--SET @sSupportDesc = CONCAT(N'戶口號碼:',@sAgentCode,' ',N'線:',@sOrgLineGrp,'=>',@sNewLineGrp,',',@sPrefixOld, '=>',@sPrefixNew);
		--SET @sSupportDesc = CONCAT(N'戶口轉線：',@sAgentCode,',',@sPrefixOld,'=>',@sChgUpperTo,',',@sPrefixNew);
		SET @sSupportDesc = CONCAT(N'戶口轉線：',@sAgentCode,'=>',@sChgUpperTo,N',生效年月:',@sEffYearMth);
		SELECT  @sRecordCountStr =  CAST(@pDataDtlXmlNew.query(('count(/*/*[local-name()=''Record''])')) AS varchar(10));
		SET @sXmlRecordCount = CAST(@sRecordCountStr AS INT);
		SET @sIndex = 0;
		WHILE(@sIndex < @sXmlRecordCount OR @sIndex = 0)
		BEGIN
			SET @sIndex = @sIndex + 1;
			--SET @sAgentCodeIn = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(20)');
			SET @sNewAgentCode = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wNewAgentCode''])[1]' , 'nvarchar(20)');
		    SET @sOrgAgentCode = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wOldAgentCode''])[1]' , 'nvarchar(20)');
			SET @sNewGroupNo = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wNewGroupNo''])[1]' , 'nvarchar(15)')
			SET @sOrgGroupNo = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wOldGroupNo''])[1]' , 'nvarchar(15)')	
			SET @sNewAgentCodeInUpper = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeInUpper''])[1]' , 'varchar(14)')
			SET @sOldAgentCodeInUpper = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)')
			SET @sNewAgentCodeUpper = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wNewAgentCodeUpper''])[1]' , 'nvarchar(20)')
			SET @sOldAgentCodeUpper = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wOldAgentCodeUpper''])[1]' , 'nvarchar(20)')
			SET @sNewAgentNo = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wNewAgentNo''])[1]' , 'nvarchar(20)')
			SET @sOldAgentNo = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wOldAgentNo''])[1]' , 'nvarchar(20)')
			SET @sRecRid = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)');
			SET @sDesc = CONCAT('wOrgAgentCode:',ISNULL(@sOrgAgentCode,''),',','wOrgGroupNo:',ISNULL(@sOrgGroupNo,''),',',
								'wOrgAgentCodeInUpper:',ISNULL(@sOldAgentCodeInUpper,''),',','wOrgAgentCodeUpper:',ISNULL(@sOldAgentCodeUpper,''),',','wOrgAgentNo:',ISNULL(@sOldAgentNo,''),
								'=>','wNewAgentCode:',ISNULL(@sNewAgentCode,''),',','wNewGroupNo:',ISNULL(@sNewGroupNo,''),',',
								'wNewAgentCodeInUpper:',ISNULL(@sNewAgentCodeInUpper,''),',','wNewAgentCodeUpper:',ISNULL(@sNewAgentCodeUpper,''),',','wNewAgentNo:',ISNULL(@sNewAgentNo,''))
			SET @sSupportDetails = CONCAT(ISNULL(@sSupportDetails,''),@sDesc,';');
			SET @sRecRidList = CONCAT(@sRecRidList,CAST(@sRecRid AS varchar(500)),',');
		END
			SET @sRecRidValue =LEFT(@sRecRidList,LEN(@sRecRidList)-1);
	END
	ELSE IF @pSupportType = 'CHANGE_TELBCUSTOMER_LINE'
	BEGIN
	    DECLARE @sNewTelbCustomerID varchar(30),@sOldTelbCustomerID varchar(30),@sAgentCode_Display nvarchar(20),
		        @sNewTelbCustomerIDList varchar(500)='',@sOldTelbCustomerIDList varchar(500)='';
				

		--SET @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'varchar(500)');
		SET @sAgentCode_Display = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode_Display''])[1]' , 'nvarchar(20)');
		SET @sNewAgentCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wNewAgentCode''])[1]' , 'nvarchar(20)');
		SET @sOrgAgentCode = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wOrgAgentCode''])[1]' , 'nvarchar(20)');
		SET @sSupportDesc = CONCAT(N'戶口號碼:' + ISNULL(@sAgentCode_Display,''),',',N'電投線:',@sOrgAgentCode,'=>',@sNewAgentCode);

	---SupportDtl
		SET @sIndex = 0;
		WHILE(@sIndex < @sXmlRecordCount OR @sIndex = 0)
		BEGIN
			SET @sIndex = @sIndex + 1;
			SET @sNewTelbCustomerID = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wNewTelbCustomerID''])[1]' , 'varchar(30)');
			SET @sOldTelbCustomerID = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wOrgTelbCustomerID''])[1]' , 'varchar(30)');
			SET @sRecRid = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'bigint');
			--SELECT @sOldTelbCustomerID;
			SET @sNewTelbCustomerIDList = CONCAT(@sNewTelbCustomerIDList,@sNewTelbCustomerID,' ');
			SET @sOldTelbCustomerIDList = CONCAT(@sOldTelbCustomerIDList,@sOldTelbCustomerID,' ');
			SET @sRecRidList = CONCAT(@sRecRidList,CAST(@sRecRid AS varchar(500)),',');
		END


			--SELECT @sRecRidList;
			SET @sSupportDetails = CONCAT(@sOldTelbCustomerIDList,'=>',@sNewTelbCustomerIDList);
			SET @sRecRidValue =LEFT(@sRecRidList,LEN(@sRecRidList)-1);
	END
	ELSE IF @pSupportType = 'DISABLE_AGENT'
	BEGIN
		SET @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''RowID''])[1]' , 'bigint');
		SET @sAgentCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sEffYearMth = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wEffYearMth''])[1]' , 'nvarchar(20)');
		SET @sSupportDesc = CONCAT(N'戶口號碼：'+ISNULL(@sAgentCode,''),N' 狀態：啟用=>停用',N',查詢日期：',@sEffYearMth);
		SET @sRecRidValue = cast(@sRecRid AS varchar(500));
	END
	ELSE IF @pSupportType = 'CHANGE_AGENTNO'
	BEGIN
	    --2019-05-08  添加更改戶口編號
		DECLARE @sAgentCode_old NVARCHAR(20), @sAgentCode_new  NVARCHAR(20)

	    SET @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''RowID''])[1]' , 'bigint');
		SET @sRecRidValue = cast(@sRecRid AS varchar(500));

	    SET @sAgentCode_new = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sAgentCode_old = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sSupportDesc =N'戶口號碼:'+ISNULL(@sAgentCode_old,'')+N',戶口Number:'+ISNULL(@sAgentCode_old,'')+N'=> '+ISNULL(@sAgentCode_new,'');	  
	END
	ELSE IF @pSupportType = 'CHANGE_ROLLTRAN_STATUS'
	BEGIN
		DECLARE @sStatus_old char(1),@sStatus_new char(1);
		DECLARE @sCName NVARCHAR(30),@sDate DATE;
	    SET @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''RowID''])[1]' , 'bigint');
		SET @sRecRidValue = cast(@sRecRid AS varchar(500));
		SET @sStatus_old = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wOldStatus''])[1]' , 'char(1)');
		SET @sStatus_new = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wNewStatus''])[1]' , 'char(1)');
	    SET @sAgentCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sCName = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wCName''])[1]' , 'NVARCHAR(30)');
		SET @sDate = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wDate''])[1]' , 'DATE');
		SET @sSupportDesc = CONCAT(N'戶口號碼：'+ISNULL(@sAgentCode,''),+',' + N'場館：' + ISNULL(@sCName,'') +',' + N'日期:' + CONVERT(varchar(20),@sDate,120)+',' + N'轉碼卡狀態：' + @sStatus_old + '=>' + @sStatus_new );
	END
	ELSE IF @pSupportType = 'CLONE_AGENTLINE'
	BEGIN	        
		DECLARE @sAgentCodeNew nvarchar(20),
				@sNewUpLvlAgentCodeIn nvarchar(20),
				@sOldUpLvlAgentCodeIn nvarchar(20),
				@sNewAllLevelAgentCodeIn nvarchar(500),
				@sOldAllLevelAgentCodeIn nvarchar(500);

		SET @sAgentCode = @pDataXmlOrg.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sAgentCodeNew = @pDataXmlNew.value ('(/*/*[local-name()=''Record'']/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		SET @sSupportDesc = CONCAT(N'戶口號碼：'+ISNULL(@sAgentCode,''),+',' + N'複製戶口的下線：',@sAgentCode,'=>',@sAgentCodeNew);
		SELECT  @sRecordCountStr =  CAST(@pDataDtlXmlNew.query(('count(/*/*[local-name()=''Record''])')) AS varchar(10));
		SET @sXmlRecordCount = CAST(@sRecordCountStr AS INT);
		SET @sIndex = 0;
		WHILE(@sIndex < @sXmlRecordCount OR @sIndex = 0)
		BEGIN
			SET @sIndex = @sIndex + 1;
		    SET @sNewAgentCode = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCode''])[1]' , 'nvarchar(20)');
		    SET @sOrgAgentCode = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCode_From''])[1]' , 'nvarchar(20)');
			SET @sNewGroupNo = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wGroupNo''])[1]' , 'nvarchar(15)')
			SET @sOrgGroupNo = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wGroupNo_From''])[1]' , 'nvarchar(15)')	
			SET @sNewAgentNo = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentNo''])[1]' , 'nvarchar(20)')
			SET @sOldAgentNo = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentNo_From''])[1]' , 'nvarchar(20)')
			SET @sNewUpLvlAgentCodeIn = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpLvlAgentCodeIn''])[1]' , 'varchar(14)')
			SET @sOldUpLvlAgentCodeIn = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpLvlAgentCodeIn_From''])[1]' , 'varchar(14)')
			SET @sNewAllLevelAgentCodeIn = @pDataDtlXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAllLevelAgentCodeIn''])[1]' , 'nvarchar(20)')
			SET @sOldAllLevelAgentCodeIn  = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAllLevelAgentCodeIn_From''])[1]' , 'nvarchar(20)')
			SET @sRecRid = @pDataDtlXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn_From''])[1]' , 'varchar(14)');
			
			SET @sDesc = CONCAT('wOrgAgentCode:',ISNULL(@sOrgAgentCode,''),',','wOrgGroupNo:',ISNULL(@sOrgGroupNo,''),',',
								'wOldAgentNo:',ISNULL(@sOldAgentNo,''),',','wOldUpLvlAgentCodeIn:',ISNULL(@sOldUpLvlAgentCodeIn,''),',','wOldAllLevelAgentCodeIn:',ISNULL(@sOldAllLevelAgentCodeIn,''),
								'=>','wNewAgentCode:',ISNULL(@sNewAgentCode,''),',','wNewGroupNo:',ISNULL(@sNewGroupNo,''),',',
								'wNewAgentNo:',ISNULL(@sNewAgentNo,''),',','wNewUpLvlAgentCodeIn:',ISNULL(@sNewUpLvlAgentCodeIn,''),',','wNewAllLevelAgentCodeIn:',ISNULL(@sNewAllLevelAgentCodeIn,''))
			SET @sSupportDetails = CONCAT(ISNULL(@sSupportDetails,''),@sDesc,';');
			SET @sRecRidList = CONCAT(@sRecRidList,CAST(@sRecRid AS varchar(500)),',');
		END
			SET @sRecRidValue =LEFT(@sRecRidList,LEN(@sRecRidList)-1);
	END

	---insert record into dbo.SupportToolsLog
	DECLARE @sLogRowID   bigint;
	EXEC spa.GetRowId @sCompNo, 'SupportToolsLog', @sLogRowID OUTPUT
	INSERT INTO [SUNERP_Log].[dbo].[SupportToolsLog] (
		RowID,
		CompNo,
		CageCodeIn,
		CrtTimeStamp,
		RecYear,
		RecMonth,
		AgentCodeIn,
		SupportType,
		RecRid,
		RecTable,
		SupportDesc,
		SupportDetails,
		UpdBy,
		UpdDT
	)
	VALUES(
		@sLogRowID,
		@sCompNo,
		@sCageCodeIn,
		@sUpdDt,
		@sYear,
		@sMonth,
		@sAgentCodeIn,
		@pSupportType,
		@sRecRidValue,
		@RecTable,
		@sSupportDesc,
		@sSupportDetails,
		@sUpdBy,
		@sUpdDt
	);

 END TRY
 BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage,  ',tableName=', ISNULL(@RecTable,'') , CAST(@pDataXmlNew AS NVARCHAR(MAX)));
	    -- Write Log
	    EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH
GO
