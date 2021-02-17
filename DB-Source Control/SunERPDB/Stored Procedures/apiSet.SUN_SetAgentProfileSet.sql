SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileSet]
(
	/*
		******test1 SCHEMA 2019-06-19即將刪除 舊的AgentProfile SP, 已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
	 SUN API V3
		7. Set Agent Profile Set   下線戶口設定
		下線戶口設定(zeplin:Taro-個人化設定-下線戶口設定-預設條件關 -> 儲存)

		declare @pErrCode int, @pErrMsg nvarchar(200),@pXML XML;
		SET @pXML = '<DataSet><Record AgentCodeIn="1000010951" UseDefaultSet="N" CallBeforeIOU="Y" CreditAmt="35000" CreditDay="20" NotifyRollingCash="Y" ReceivePromoSMS="Y" AllowChipInvoice="N" AllowWithdrawWin="Y"/></DataSet>'
		exec [apiSet].[SUN_SetAgentProfileSet] @pXML, 10, 0, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT
		select @pErrCode AS rtnErrCode, @pErrMsg  AS rtnErrMsg
	*/
	  @pXML XML , --agentCodeIn, useDefaultSet, callBeforeIOU, notifyRollingCash,receivePromoSMS,allowChipInvoice,allowWithdrawWin
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	/**/
	DECLARE @sAgentCodeIn VARCHAR(14),
			@sLvlAgentCodeIn VARCHAR(14),--上線要開通個人化設定才能設置下線的戶口設定
			@sEnableAppsSetting VARCHAR(1),
			@sCnt INT,
			@sProcessXML XML;

	    DECLARE @vDataSet_SetgentProfileOthers TABLE
        (
            wRowNum           BIGINT IDENTITY(1, 1) PRIMARY KEY,
            RowID             BIGINT,
            CrtTimestamp      DATETIME2(7),
            AgentCodeIn       VARCHAR(14),
            UseDefaultSet     VARCHAR(1),
            CallBeforeIOU     VARCHAR(1),--貸款必須電話通知
            CreditAmt         NUMERIC(18,4),
            CreditDay         INT,
            ReceivePromoSMS   VARCHAR(1),--收公司推廣訊息
            AllowChipInvoice  VARCHAR(1),--帳房暫存
            AllowWithdrawWin  VARCHAR(1),--提取贏錢 
            NotifyRollingCash VARCHAR(1),--接收現金出碼SMS
            RecStatus         CHAR(1),
            UpdBy             BIGINT,
            UpdDT             DATETIME2(7),
            RecordState       VARCHAR(1)
        );

    INSERT INTO @vDataSet_SetgentProfileOthers ( RowID,
                                                 CrtTimestamp,
                                                 AgentCodeIn,
                                                 UseDefaultSet,
                                                 CallBeforeIOU,
                                                 CreditAmt,
                                                 CreditDay,
                                                 ReceivePromoSMS,
                                                 AllowChipInvoice,
                                                 AllowWithdrawWin,
                                                 NotifyRollingCash,
                                                 RecStatus,
                                                 UpdBy,
                                                 UpdDT,
                                                 RecordState )
                SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
                       CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
                       AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                       UseDefaultSet = T.tmp.value('@UseDefaultSet', 'VARCHAR(1)'),
                       CallBeforeIOU = T.tmp.value('@CallBeforeIOU', 'VARCHAR(1)'),
                       CreditAmt = T.tmp.value('@CreditAmt', 'NUMERIC(18,4)'),
                       CreditDay = T.tmp.value('@CreditDay', 'INT'),
                       ReceivePromoSMS = T.tmp.value('@ReceivePromoSMS', 'VARCHAR(1)'),
                       AllowChipInvoice = T.tmp.value('@AllowChipInvoice', 'VARCHAR(1)'),
                       AllowWithdrawWin = T.tmp.value('@AllowWithdrawWin', 'VARCHAR(1)'),
                       NotifyRollingCash = T.tmp.value('@NotifyRollingCash', 'VARCHAR(1)'),
                       RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
                       UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
                       UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
                       RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
                FROM   @pXML.nodes('/DataSet/Record') T(tmp);

		SELECT @sAgentCodeIn = AgentCodeIn FROM @vDataSet_SetgentProfileOthers

		SELECT @sLvlAgentCodeIn = wUpLvlAgentCodeIn FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn AND wType = 'AGENT';

		SELECT @sEnableAppsSetting =  EnableAppsSetting FROM dbo.AgentProfileExt WHERE AgentCodeIn = @sLvlAgentCodeIn AND RecStatus = 'A'
		IF (ISNULL(@sEnableAppsSetting,'') <> 'Y')
		BEGIN
			SET @pErrCode = 100005
			SET @pErrMsg = N'上線未開通戶口APP個人化設定,不能儲存'
		END
		ELSE
        BEGIN
			SELECT @sCnt = COUNT(1) FROM dbo.AgentProfileOthers WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A';

			IF @sCnt  >= 1
			BEGIN --callBeforeIOU, notifyRollingCash,receivePromoSMS,allowChipInvoice,allowWithdrawWin
				 SELECT @sProcessXML = (
					SELECT apo.RowID,
						   apo.CrtTimestamp,
						   dsapo.AgentCodeIn,
						   'N' AS  UseDefaultSet,
						   dsapo.CallBeforeIOU,
						   dsapo.CreditAmt,
						   dsapo.CreditDay,
						   dsapo.ReceivePromoSMS,
						   dsapo.AllowChipInvoice,
						   dsapo.AllowWithdrawWin,
						   dsapo.NotifyRollingCash,
						   apo.MthEndComm,
						   apo.MthEndSharePoint,
						   apo.MthEndNoSharePoint,
						  CASE WHEN dsapo.UseDefaultSet = 'Y' THEN 'T' ELSE 'A' END AS RecStatus, --| useDefaultSet 下線預設條件(Y/N: Y預設;  N個人,即下線自己設置)  |
						   100000001 AS UpdBy, --API交易經手人
						   apo.UpdDT,
						   'U' AS  RecordState
						FROM @vDataSet_SetgentProfileOthers dsapo 
						INNER JOIN dbo.AgentProfileOthers AS apo ON dsapo.AgentCodeIn = apo.AgentCodeIn
						WHERE apo.UseDefaultSet = 'N' AND  apo.RecStatus = 'A'
						FOR	 XML RAW('Record'),ROOT('DataSet')
					);

			END
			ELSE	
			BEGIN
				SELECT @sProcessXML = (
					SELECT 0 AS RowID,
						   dbo.fnUTC8Now()  AS CrtTimestamp,
						   dsapo.AgentCodeIn,
						  'N' AS  UseDefaultSet,
						   dsapo.CallBeforeIOU,
						   dsapo.CreditAmt,
						   dsapo.CreditDay,
						   dsapo.ReceivePromoSMS,
						   dsapo.AllowChipInvoice,
						   dsapo.AllowWithdrawWin,
						   dsapo.NotifyRollingCash,
						   MthEndComm = 0,
						   MthEndSharePoint = 0,
						   MthEndNoSharePoint = 0,
						 	CASE WHEN dsapo.UseDefaultSet = 'Y' THEN 'T' ELSE 'A' END AS RecStatus,
							100000001 AS UpdBy, --API交易經手人
						   dbo.fnUTC8Now() AS UpdDT,
						   'I' AS RecordState
						FROM @vDataSet_SetgentProfileOthers dsapo 
						FOR	 XML RAW('Record'),ROOT('DataSet')
				);
			END
			
			EXEC spa.SetAgentProfileOthers @pXML = @sProcessXML,                 -- xml
			                            @pMainCompNo = 0,             -- int
			                            @pTestMode = 0,               -- int
			                            @pNonceToken = '',            -- varchar(64)
			                            @pReturnResultSet = @pReturnResultSet,       -- char(1)
			                            @pErrCode = @pErrCode OUTPUT, -- int
			                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		
		END

END
GO
