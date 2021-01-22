SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileDefaultSet]
(
	/*
	 ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
	 SUN API V3
	 4. Set Agent Profile DefaultSet 下線預設條件
	  設置下線預設條件(zeplin:Taro-個人化設定-下線預設條件 -> 儲存)

		declare @pErrCode int, @pErrMsg nvarchar(200),@pXML XML;
		SET @pXML = '<DataSet><Record AgentCodeIn="1000010180"  CallBeforeIOU="Y" CreditAmt="20000" CreditDay="28"  NotifyRollingCash="Y" ReceivePromoSMS="Y" AllowChipInvoice="N" AllowWithdrawWin="Y" MthEndComm="200" MthEndSharePoint="50" MthEndNoSharePoint="100"/></DataSet>'
		exec [apiSet].[SUN_SetAgentProfileDefaultSet] @pXML, 10, 0, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT
		select @pErrCode AS rtnErrCode, @pErrMsg  AS rtnErrMsg
	*/
	  @pXML XML , --callBeforeIOU, notifyRollingCash,receivePromoSMS,allowChipInvoice,allowWithdrawWin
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
			@sEnableAppsSetting VARCHAR(1),
			@sCnt INT,
			@sProcessXML XML;

	    ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

	    DECLARE @vDataSet_SetgentProfileOthers TABLE
        (
            wRowNum           BIGINT IDENTITY(1, 1) PRIMARY KEY,
            RowID             BIGINT,
            CrtTimestamp      DATETIME2(7),
            AgentCodeIn       VARCHAR(14),
            UseDefaultSet     VARCHAR(1),
            CallBeforeIOU     VARCHAR(1),--貸款必須電話通知
            CreditAmt         NUMERIC(18,4),   --貸款批額
            CreditDay         INT,       --免息天期
            ReceivePromoSMS   VARCHAR(1),--收公司推廣訊息
            AllowChipInvoice  VARCHAR(1),--帳房暫存
            AllowWithdrawWin  VARCHAR(1),--提取贏錢 
            NotifyRollingCash VARCHAR(1),--接收現金出碼SMS
			MthEndComm        NUMERIC(18,4), -- 月結抽取佣金
			MthEndSharePoint  NUMERIC(18,4), -- 月結給予共通積分
			MthEndNoSharePoint NUMERIC(18,4), -- 月結給予不共通積分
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
												 MthEndComm,
												 MthEndSharePoint,
												 MthEndNoSharePoint,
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
					   MthEndComm = T.tmp.value('@MthEndComm', 'NUMERIC(18,4)'),
					   MthEndSharePoint = T.tmp.value('@MthEndSharePoint', 'NUMERIC(18,4)'),
					   MthEndNoSharePoint = T.tmp.value('@MthEndNoSharePoint', 'NUMERIC(18,4)'),
                       RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
                       UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
                       UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
                       RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
                FROM   @pXML.nodes('/DataSet/Record') T(tmp);

		SELECT @sAgentCodeIn = AgentCodeIn FROM @vDataSet_SetgentProfileOthers

		SELECT @sEnableAppsSetting =  EnableAppsSetting FROM dbo.AgentProfileExt WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A'
		IF (ISNULL(@sEnableAppsSetting,'') <> 'Y')
		BEGIN
			SET @pErrCode = 100005
			SET @pErrMsg = N'未開通戶口APP個人化設定,不能儲存'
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
						   'Y' AS UseDefaultSet,
						   dsapo.CallBeforeIOU,
						   dsapo.CreditAmt,
						   dsapo.CreditDay,
						   dsapo.ReceivePromoSMS,
						   dsapo.AllowChipInvoice,
						   dsapo.AllowWithdrawWin,
						   dsapo.NotifyRollingCash,
						   dsapo.MthEndComm,
						   dsapo.MthEndSharePoint,
						   dsapo.MthEndNoSharePoint,
						   apo.RecStatus,
						   100000001 AS UpdBy, --API交易經手人
						   apo.UpdDT,
						   'U' AS  RecordState
						FROM @vDataSet_SetgentProfileOthers dsapo 
						INNER JOIN dbo.AgentProfileOthers AS apo ON dsapo.AgentCodeIn = apo.AgentCodeIn
						WHERE apo.RecStatus = 'A'
						FOR	 XML RAW('Record'),ROOT('DataSet')
					);	
			END
			ELSE	
			BEGIN
				SELECT @sProcessXML = (
					SELECT 0 AS RowID,
						   dbo.fnUTC8Now()  AS CrtTimestamp,
						   dsapo.AgentCodeIn,
						  'Y' AS  UseDefaultSet,
						   dsapo.CallBeforeIOU,
						   dsapo.CreditAmt,
						   dsapo.CreditDay,
						   dsapo.ReceivePromoSMS,
						   dsapo.AllowChipInvoice,
						   dsapo.AllowWithdrawWin,
						   dsapo.NotifyRollingCash,
						   dsapo.MthEndComm,
						   dsapo.MthEndSharePoint,
						   dsapo.MthEndNoSharePoint,
						   'A' AS RecStatus,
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
