SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessOperatingApproval]
(
 --  From Rollex \Wcf.Views.cs -> OperatingApproval
	@pMainCompNo		INT,
	@pOperateTranDtlRID  BIGINT,
	@pStatusOperate	     VARCHAR(5),-- 1 設定中，2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩 , 6 要求離場, 8 已發離場訊息, 9 已取消, 10 已離場, 11 已結算
	@pSetStatusPlace	 VARCHAR(5),--   確認 = 2,  不批准 = 3
	@pRolling			 NUMERIC(18,4),
	@pWinLoss			 NUMERIC(18,4),
	@pLangXML			 XML, --wRefNo 單號碼,txtAddCapital 加彩, txtCancel 取消
	@pUpdBy				 BIGINT,
	@pNonceToken		 VARCHAR(64),
	@pErrCode			 INT = 0 OUTPUT,  
	@pErrMsg			 NVARCHAR(200) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @sStatusPlace		varchar(5),
		    @sStatusOperate		varchar(5),
			@sDbStatusOperate	varchar(5),
			@sOperateTranRID	bigint,
			@sHeaderRefNo		varchar(20),
			@sCompCreditXml		xml,
			@sBeginTranCount	INT = 0,
			@sOpTranDtlXmlNew   xml,--TranLog
			@sOpTranDtlXmlOrg	xml;

	DECLARE @sLangRefNo   nvarchar(50),
			@sLangCancel  nvarchar(50),
			@sLangAddCapital nvarchar(50);

	DECLARE @sOperateTranDtl TABLE(
		RowID bigint primary key,
		wOperateTranRID bigint,
		wSeqNo int,		
		wCurDateTime datetime2(7),
		wDate date,	
		wPeriodCodeIn varchar(14),	
		wAgentCodeIn varchar(14),
		wIntroducer varchar(14),		
		wStatusPlace varchar(5),
		wStatusOperate varchar(5),		
		wCapital numeric(18, 4),
		wCapitalTemp numeric(18, 4),
		wCapitalTempSMS numeric(18, 4),	
		wCapitalTempSMSStr varchar(100),	
		wRolling numeric(18, 4),
		wWinLoss numeric(18, 4),
		wSendAgentSMS char(1),		
		wUpdBy bigint,
		wUpdDt datetime2(7)
	);

	DECLARE @sCompTable TABLE(
		wOperateCompRID bigint,
		wRatio  numeric(18, 4)
	);

	DECLARE @sCreditTable TABLE(
		RowID bigint primary key,
		wStatus char(1),
		wOperateCompRID bigint,
		wCreditBal numeric(18, 4),
		wCreditBalHKD numeric(18, 4),
		wTmpCredit numeric(18, 4)
	);

	IF(SELECT COUNT(*) FROM RollsMary.[dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID) = 0
	BEGIN
		--返回NULL
		SELECT RowID, wSeqNo, wAgentCodeIn,'N' AS wSendAgentSMS, wIntroducer
			FROM @sOperateTranDtl WHERE RowID = -1;
		RETURN;
	END

	IF @sBeginTranCount = 0 BEGIN
	     BEGIN TRAN
	END

	INSERT INTO @sOperateTranDtl(RowID, wOperateTranRID, wSeqNo, wCurDateTime, wDate, 
				wPeriodCodeIn, wAgentCodeIn, wIntroducer, wStatusPlace, wStatusOperate,
				wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr, wRolling, wWinLoss, wSendAgentSMS, wUpdBy, wUpdDt)
		SELECT RowID, wOperateTranRID, wSeqNo, wCurDateTime, wDate, 
				wPeriodCodeIn, wAgentCodeIn, wIntroducer, wStatusPlace, wStatusOperate,
				wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr, wRolling, wWinLoss, wSendAgentSMS, wUpdBy, wUpdDt
			FROM RollsMary.[dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;

	SELECT TOP 1 @sDbStatusOperate = wStatusOperate, @sOperateTranRID = wOperateTranRID
		FROM @sOperateTranDtl;
		
	EXEC RollsMary.[spq].[GetOperatingStatusFlow] @sDbStatusOperate, @pSetStatusPlace,@sStatusPlace OUTPUT, @sStatusOperate OUTPUT;

	UPDATE s SET wRolling = @pRolling,
				 wWinLoss = @pWinLoss,
				 wStatusPlace = @sStatusPlace,
				 wStatusOperate = @sStatusOperate,
				 wUpdDt = dbo.fnUTC8Now(),
				 wUpdBy = @pUpdBy
		FROM @sOperateTranDtl s;

	--要求加彩並得到確認
	IF(@sStatusOperate = '5' AND @sStatusPlace = '2')
	BEGIN
		--Lang
		SELECT @sLangRefNo =  @pLangXML.value('(/*/*/@*[local-name()=''wRefNo''])[1]' , 'nvarchar(50)'); 
		SELECT @sLangAddCapital = @pLangXML.value('(/*/*/@*[local-name()=''txtAddCapital''])[1]' , 'nvarchar(50)'); 

		UPDATE s SET wCapital = wCapital + ISNULL(wCapitalTemp,0),
					 wCapitalTempSMS = wCapitalTemp,
					 wCapitalTempSMSStr = ISNULL(wCapitalTempSMSStr,'') + '+' + FORMAT((ISNULL(wCapitalTemp,0)/10000),'#,##0.#')
			FROM @sOperateTranDtl s;
		
		--加彩同時加CREDIT
		DECLARE @sOpCapitalTemp numeric(18, 4); --@sOperateTranDtl.wCapitalTemp

		SELECT TOP 1 @sHeaderRefNo = wRefNo FROM RollsMary.[dbo].[eOperateTran] WHERE RowID = @sOperateTranRID;

		SELECT @sOpCapitalTemp = wCapitalTemp FROM @sOperateTranDtl;

		INSERT INTO @sCompTable(wOperateCompRID, wRatio)
			SELECT wOperateCompRID, wRatio
				FROM RollsMary.[dbo].[eOperateTranComp] WHERE wOperateTranRID = @sOperateTranRID;

		
		INSERT INTO @sCreditTable(RowID, wOperateCompRID, wCreditBal, wCreditBalHKD, wStatus,wTmpCredit)
			SELECT c.RowID, c.wOperateCompRID, c.wCreditBal, c.wCreditBalHKD, c.wStatus,
				(ISNULL(@sOpCapitalTemp, 0) * s.wRatio / 100 * 3 ) * (-1)
				FROM RollsMary.[dbo].[eOperateCompCredit] AS c INNER JOIN
					  @sCompTable AS s ON s.wOperateCompRID = c.wOperateCompRID
				WHERE c.wStatus = 'O';
		
		UPDATE RollsMary.[dbo].[eOperateCompCredit] SET wStatus = 'C' WHERE RowID IN(SELECT RowID FROM @sCreditTable);
		

		SELECT @sCompCreditXml = 
				(SELECT 
					wOperateCompRID = c.wOperateCompRID,
					wPeriodCodeIn = op.wPeriodCodeIn,
					wDate = op.wDate,
                    wCurDateTime = op.wCurDateTime,
                    wCredit = c.wTmpCredit,
                    wCreditBal = c.wTmpCredit + c.wCreditBal,
                    wStatus = 'O',
                    wCurrCode = 'HKD',
                    wFxRate = 1,
                    wCreditHKD = c.wTmpCredit,
                    wCreditBalHKD = c.wTmpCredit + ISNULL(c.wCreditBalHKD, 0),
                    wUpdBy = @pUpdBy,
                    wUpdDt = op.wUpdDt,
                    wRemark = @sLangRefNo + ':' + @sHeaderRefNo + '-' + @sLangAddCapital
					FROM @sCreditTable AS c LEFT OUTER JOIN
						(SELECT TOP 1 * FROM @sOperateTranDtl) AS op ON 1 = 1						
				    FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC RollsMary.[spa].[SetOperateCompCredit] @sCompCreditXml,'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT,@pErrMsg OUTPUT;

		UPDATE s SET wCapitalTemp = 0
			FROM  @sOperateTranDtl AS s;
	END --end 要求加彩并得到确认

	--要求離場並得到確認
	IF(@sStatusOperate = '10' AND @sStatusPlace = '2')
	BEGIN
		UPDATE s SET wStatus = '3' 
			FROM RollsMary.[dbo].[eOperateTran] AS s WHERE RowID = @sOperateTranRID;
	END --end 要求離場並得到確認

	--要求取消並得到確認
	--Update eOperateCompCredit 
	IF(@sStatusOperate = '9' AND @sStatusPlace = '2')
	BEGIN
		DECLARE @sHeaderCapitalHKD numeric(18, 4);

		--Lang
		SELECT @sLangRefNo =  @pLangXML.value('(/*/*/@*[local-name()=''wRefNo''])[1]' , 'nvarchar(50)'); 
		SELECT @sLangCancel = @pLangXML.value('(/*/*/@*[local-name()=''txtCancel''])[1]' , 'nvarchar(50)'); 


		SELECT @sHeaderRefNo = wRefNo, @sHeaderCapitalHKD = wCapitalHKD  FROM RollsMary.dbo.eOperateTran WHERE RowID = @sOperateTranRID;

		INSERT INTO @sCompTable(wOperateCompRID, wRatio)
			SELECT wOperateCompRID, wRatio
				FROM RollsMary.[dbo].[eOperateTranComp] WHERE wOperateTranRID = @sOperateTranRID;

		INSERT INTO @sCreditTable(RowID, wOperateCompRID, wCreditBal, wCreditBalHKD, wStatus,wTmpCredit)
			SELECT c.RowID, c.wOperateCompRID, c.wCreditBal, c.wCreditBalHKD, c.wStatus,
				(ISNULL(@sHeaderCapitalHKD, 0) * s.wRatio / 100 * 3 )
				FROM RollsMary.[dbo].[eOperateCompCredit] AS c INNER JOIN
					  @sCompTable AS s ON s.wOperateCompRID = c.wOperateCompRID
				WHERE c.wStatus = 'O';
		
		UPDATE RollsMary.[dbo].[eOperateCompCredit] SET wStatus = 'C' WHERE RowID IN(SELECT RowID FROM @sCreditTable);
		

		SELECT @sCompCreditXml = 
				(SELECT 
					wOperateCompRID = c.wOperateCompRID,
					wPeriodCodeIn = op.wPeriodCodeIn,
					wDate = op.wDate,
                    wCurDateTime = op.wCurDateTime,
                    wCredit = c.wTmpCredit,
                    wCreditBal = c.wTmpCredit + c.wCreditBal,
                    wStatus = 'O',
                    wCurrCode = 'HKD',
                    wFxRate = 1,
                    wCreditHKD = c.wTmpCredit,
                    wCreditBalHKD = c.wTmpCredit + ISNULL(c.wCreditBalHKD, 0),
                    wUpdBy = @pUpdBy,
                    wUpdDt = op.wUpdDt,
                    wRemark = @sLangRefNo + ':' + @sHeaderRefNo + '-' + @sLangCancel
					FROM @sCreditTable AS c LEFT OUTER JOIN
						(SELECT TOP 1 * FROM @sOperateTranDtl) AS op ON 1 = 1						
				    FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC RollsMary.[spa].[SetOperateCompCredit] @sCompCreditXml,'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT,@pErrMsg OUTPUT;
	END --end 要求取消並得到確認

	--TranLog Org
	SELECT @sOpTranDtlXmlOrg = 
		(SELECT * 
			FROM RollsMary.[dbo].[eOperateTranDtl] 
			WHERE RowID IN(SELECT RowID FROM @sOperateTranDtl)
			FOR XML RAW('Record'), ROOT('DataSet'));

	--Update
	UPDATE u SET wRolling = o.wRolling,
				 wWinLoss = o.wWinLoss,
				 wStatusPlace = o.wStatusPlace,
				 wStatusOperate = o.wStatusOperate,
				 wUpdDt = o.wUpdDt,
				 wUpdBy = o.wUpdBy,
				 wCapital = o.wCapital,
				 wCapitalTempSMS = o.wCapitalTempSMS,
				 wCapitalTempSMSStr = o.wCapitalTempSMSStr,
				 wCapitalTemp = o.wCapitalTemp
	   FROM RollsMary.[dbo].[eOperateTranDtl] AS u  INNER JOIN
			@sOperateTranDtl AS o ON u.RowID = o.RowID;

	--TranLog
	SELECT @sOpTranDtlXmlNew = 
		(SELECT * 
			FROM RollsMary.[dbo].[eOperateTranDtl] 
			WHERE RowID IN(SELECT RowID FROM @sOperateTranDtl)
			FOR XML RAW('Record'), ROOT('DataSet'));
	
	EXEC RollsMary.[spa].[ProcessTranLog] 'eOperateTranDtl', NULL, 'U', @sOpTranDtlXmlNew, @sOpTranDtlXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;


	--Return
	SELECT TOP 1 RowID, wSeqNo, wAgentCodeIn, wSendAgentSMS, wIntroducer
			FROM @sOperateTranDtl;
	
	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END

END TRY
BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
		
		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
	    -- Write Log
	    EXEC RollsMary.spa.WriteErrorLog -1, -1, @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH

GO
