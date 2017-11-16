CREATE  PROCEDURE [spa].[SetProcessOperatingApproval]
(
/*
	 版面:	營運確認
	 Remark: 營運確認/不批准 		@SetData   function
*/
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
			@sOpTranDtlXmlNew   xml,--TranLog
			@sBeginTranCount	INT = 0,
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
		wRemark NVARCHAR(2000),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wTotCapitalTempSMS numeric(18, 4)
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

	SET @sBeginTranCount = @@trancount;


	IF(SELECT COUNT(*) FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID) = 0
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
				wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr, wRolling, wWinLoss, wSendAgentSMS,wRemark, wUpdBy, wUpdDt, wTotCapitalTempSMS)
		SELECT RowID, wOperateTranRID, wSeqNo, wCurDateTime, wDate, 
				wPeriodCodeIn, wAgentCodeIn, wIntroducer, wStatusPlace, wStatusOperate,
				wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr, wRolling, wWinLoss, wSendAgentSMS,wRemark, wUpdBy, wUpdDt, wTotCapitalTempSMS
			FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;

	SELECT TOP 1 @sDbStatusOperate = wStatusOperate, @sOperateTranRID = wOperateTranRID
		FROM @sOperateTranDtl;
		
	EXEC [spq].[GetOperatingStatusFlow] @sDbStatusOperate, @pSetStatusPlace,@sStatusPlace OUTPUT, @sStatusOperate OUTPUT;

	--轉碼數和上下數不可修改 2017-03-09
	UPDATE s SET --wRolling = @pRolling,
				 --wWinLoss = @pWinLoss,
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
					 wCapitalTempSMSStr = ISNULL(wCapitalTempSMSStr,'') + '+' + FORMAT((ISNULL(wCapitalTemp,0)/10000),'#,##0.#'),
					 wTotCapitalTempSMS = ISNULL(wTotCapitalTempSMS,0) + wCapitalTemp
					 --wRemark=(CASE WHEN LEN(wRemark) > 0 THEN ISNULL(wRemark + CHAR(13), '') ELSE '' end) + N'加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + N'萬, ' --已經不需要自動生成的系統備註 2017-04-05
			FROM @sOperateTranDtl s;
		
		--加彩同時加CREDIT
		DECLARE @sOpCapitalTemp numeric(18, 4); --@sOperateTranDtl.wCapitalTemp

		SELECT TOP 1 @sHeaderRefNo = wRefNo FROM [dbo].[eOperateTran] WHERE RowID = @sOperateTranRID;

		SELECT @sOpCapitalTemp = wCapitalTemp FROM @sOperateTranDtl;

		DECLARE @sXMLStr XML;
		DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
		)
		--eOperateTranDtlCapital 加彩確認
		IF ISNULL(@sOpCapitalTemp,0) <> 0
		BEGIN
			SELECT @sXMLStr = (SELECT wOperateTranRID, dtl.RowID AS wOperateTranDtlRID,wSeqNo,dtl.wLastSectionNo AS wSectionNo,
					wCompNo, dbo.fnUTC8Now() AS wCurDateTime, 'ADDCAPITAL' AS wType, @sOpCapitalTemp AS wOpAmount,wRemark, @pUpdBy AS wUpdBy, dbo.fnUTC8Now() AS wUpdDt
				FROM [dbo].[eOperateTranDtl] AS dtl 
				WHERE RowID = @pOperateTranDtlRID
				FOR XML RAW('Record'),ROOT('DataSet'));

			INSERT INTO @sReturnRowID EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'I', @pMainCompNo, NULL,@pErrCode OUTPUT, @pErrMsg OUTPUT;
			IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
			BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END
		-- 營運管理暫時不需要處理 eOperateCompCredit ---------------------
		--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21 
		--INSERT INTO @sCompTable(wOperateCompRID, wRatio)
		--	SELECT wOperateCompRID, wRatio
		--		FROM [dbo].[eOperateTranComp] WHERE wOperateTranRID = @sOperateTranRID AND wOperateTranDtlRID = @pOperateTranDtlRID;

		
		--INSERT INTO @sCreditTable(RowID, wOperateCompRID, wCreditBal, wCreditBalHKD, wStatus,wTmpCredit)
		--	SELECT c.RowID, c.wOperateCompRID, c.wCreditBal, c.wCreditBalHKD, c.wStatus,
		--		(ISNULL(@sOpCapitalTemp, 0) * s.wRatio / 100 * 3 ) * (-1)
		--		FROM [dbo].[eOperateCompCredit] AS c INNER JOIN
		--			  @sCompTable AS s ON s.wOperateCompRID = c.wOperateCompRID
		--		WHERE c.wStatus = 'O';
		
		--UPDATE [dbo].[eOperateCompCredit] SET wStatus = 'C' WHERE RowID IN(SELECT RowID FROM @sCreditTable);
		

		--SELECT @sCompCreditXml = 
		--		(SELECT 
		--			wOperateCompRID = c.wOperateCompRID,
		--			wPeriodCodeIn = op.wPeriodCodeIn,
		--			wDate = op.wDate,
  --                  wCurDateTime = op.wCurDateTime,
  --                  wCredit = c.wTmpCredit,
  --                  wCreditBal = c.wTmpCredit + c.wCreditBal,
  --                  wStatus = 'O',
  --                  wCurrCode = 'HKD',
  --                  wFxRate = 1,
  --                  wCreditHKD = c.wTmpCredit,
  --                  wCreditBalHKD = c.wTmpCredit + ISNULL(c.wCreditBalHKD, 0),
  --                  wUpdBy = @pUpdBy,
  --                  wUpdDt = op.wUpdDt,
  --                  wRemark = @sLangRefNo + ':' + @sHeaderRefNo + '-' + @sLangAddCapital
		--			FROM @sCreditTable AS c LEFT OUTER JOIN
		--				(SELECT TOP 1 * FROM @sOperateTranDtl) AS op ON 1 = 1						
		--		    FOR XML RAW('Record'),ROOT('DataSet'));

		----接收[SetOperateCompCredit]返回的RowID，避免外面出現Error
		--DECLARE @sTempCompCreditRtn AS TABLE(
		--	RowID bigint
		--);
		--INSERT INTO @sTempCompCreditRtn(RowID)  
		--	EXEC [spa].[SetOperateCompCredit] @sCompCreditXml,'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT,@pErrMsg OUTPUT;

		UPDATE s SET wCapitalTemp = 0
			FROM  @sOperateTranDtl AS s;
	END --end 要求加彩并得到确认

	--要求離場並得到確認
	IF(@sStatusOperate = '10' AND @sStatusPlace = '2')
	BEGIN
		UPDATE s SET wStatus = '3' 
			FROM [dbo].[eOperateTran] AS s WHERE RowID = @sOperateTranRID;
	END --end 要求離場並得到確認

	-- 營運管理暫時不需要處理 eOperateCompCredit ---------------------
	--要求取消並得到確認
	--Update eOperateCompCredit 
	--eOperateCompCredit已經暫時不需要處理了
	--IF(@sStatusOperate = '9' AND @sStatusPlace = '2')
	--BEGIN
	--	DECLARE @sHeaderCapitalHKD numeric(18, 4);

	--	--Lang
	--	SELECT @sLangRefNo =  @pLangXML.value('(/*/*/@*[local-name()=''wRefNo''])[1]' , 'nvarchar(50)'); 
	--	SELECT @sLangCancel = @pLangXML.value('(/*/*/@*[local-name()=''txtCancel''])[1]' , 'nvarchar(50)'); 


	--	SELECT @sHeaderRefNo = wRefNo, @sHeaderCapitalHKD = wCapitalHKD  FROM eOperateTran WHERE RowID = @sOperateTranRID;

	--	--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
	--	INSERT INTO @sCompTable(wOperateCompRID, wRatio)
	--		SELECT wOperateCompRID, wRatio
	--			FROM [dbo].[eOperateTranComp] WHERE wOperateTranRID = @sOperateTranRID AND wOperateTranDtlRID = @pOperateTranDtlRID;

	--	INSERT INTO @sCreditTable(RowID, wOperateCompRID, wCreditBal, wCreditBalHKD, wStatus,wTmpCredit)
	--		SELECT c.RowID, c.wOperateCompRID, c.wCreditBal, c.wCreditBalHKD, c.wStatus,
	--			(ISNULL(@sHeaderCapitalHKD, 0) * s.wRatio / 100 * 3 )
	--			FROM [dbo].[eOperateCompCredit] AS c INNER JOIN
	--				  @sCompTable AS s ON s.wOperateCompRID = c.wOperateCompRID
	--			WHERE c.wStatus = 'O';
		
	--	UPDATE [dbo].[eOperateCompCredit] SET wStatus = 'C' WHERE RowID IN(SELECT RowID FROM @sCreditTable);
		

	--	SELECT @sCompCreditXml = 
	--			(SELECT 
	--				wOperateCompRID = c.wOperateCompRID,
	--				wPeriodCodeIn = op.wPeriodCodeIn,
	--				wDate = op.wDate,
 --                   wCurDateTime = op.wCurDateTime,
 --                   wCredit = c.wTmpCredit,
 --                   wCreditBal = c.wTmpCredit + c.wCreditBal,
 --                   wStatus = 'O',
 --                   wCurrCode = 'HKD',
 --                   wFxRate = 1,
 --                   wCreditHKD = c.wTmpCredit,
 --                   wCreditBalHKD = c.wTmpCredit + ISNULL(c.wCreditBalHKD, 0),
 --                   wUpdBy = @pUpdBy,
 --                   wUpdDt = op.wUpdDt,
 --                   wRemark = @sLangRefNo + ':' + @sHeaderRefNo + '-' + @sLangCancel
	--				FROM @sCreditTable AS c LEFT OUTER JOIN
	--					(SELECT TOP 1 * FROM @sOperateTranDtl) AS op ON 1 = 1						
	--			    FOR XML RAW('Record'),ROOT('DataSet'));

	--	EXEC [spa].[SetOperateCompCredit] @sCompCreditXml,'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT,@pErrMsg OUTPUT;
	--END --end 要求取消並得到確認

	--TranLog Org
	SELECT @sOpTranDtlXmlOrg = 
		(SELECT * 
			FROM [dbo].[eOperateTranDtl] 
			WHERE RowID IN(SELECT RowID FROM @sOperateTranDtl)
			FOR XML RAW('Record'), ROOT('DataSet'));

	--Update
	--轉碼數和上下數不可修改 2017-03-09
	UPDATE u SET --wRolling = o.wRolling,
				 --wWinLoss = o.wWinLoss,
				 wStatusPlace = o.wStatusPlace,
				 wStatusOperate = o.wStatusOperate,
				 wUpdDt = o.wUpdDt,
				 wUpdBy = o.wUpdBy,
				 wCapital = o.wCapital,
				 wCapitalTempSMS = o.wCapitalTempSMS,
				 wCapitalTempSMSStr = o.wCapitalTempSMSStr,
				 wCapitalTemp = o.wCapitalTemp,
				 u.wTotCapitalTempSMS = o.wTotCapitalTempSMS
				 --u.wRemark = o.wRemark
	   FROM [dbo].[eOperateTranDtl] AS u  INNER JOIN
			@sOperateTranDtl AS o ON u.RowID = o.RowID;

    --轉碼數和上下數不可修改 2017-03-09
	UPDATE otds
		set wCapital = otd.wCapital,
			--wRolling = otd.wRolling,
			--wWinLoss = otd.wWinLoss,
			wMutiplyPercentage = otd.wMutiplyPercentage,
			wCapitalTempSMSStr = otd.wCapitalTempSMSStr,
			--wRemark = otd.wRemark,
			wUpdBy = otd.wUpdBy,
			wUpdDt = GETDATE()
		FROM eOperateTranDtlSection	 AS otds INNER JOIN 
			dbo.eOperateTranDtl otd on otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = otd.wLastSectionNo INNER JOIN
			@sOperateTranDtl AS o ON otd.RowID = o.RowID; 

	  

	--TranLog
	SELECT @sOpTranDtlXmlNew = 
		(SELECT * 
			FROM [dbo].[eOperateTranDtl] 
			WHERE RowID IN(SELECT RowID FROM @sOperateTranDtl)
			FOR XML RAW('Record'), ROOT('DataSet'));
	
	EXEC [spa].[ProcessTranLog] 'eOperateTranDtl', NULL, 'U', @sOpTranDtlXmlNew, @sOpTranDtlXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;


	--Return
	--SELECT TOP 1 RowID, wSeqNo, wAgentCodeIn, wSendAgentSMS, wIntroducer
	--		FROM @sOperateTranDtl;
	SELECT RowID, wSeqNo, wAgentCodeIn, wSendAgentSMS, wIntroducer, wLastSectionNo 
	FROM dbo.eOperateTranDtl
	WHERE RowID = @pOperateTranDtlRID
	
	------- update TranSection Begin
		
	--修改佔成後的確認
	IF (@sStatusOperate = '7' )
	BEGIN
		
		IF ( SELECT COUNT(0) FROM dbo.eOperateTranSectionTemp  AS temp
				INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = otd.wLastSectionNo		
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND temp.wStatusPlace = 1 ) > 0 
		BEGIN

			IF  @sStatusPlace = '2' 
			BEGIN 
		       
	   			DECLARE @sOperateTranDtlRID bigint ,@sCompNo int ,@sCurrentSectionNo int , @sXMLOperateTranCompLst XML,
						@sCurrentSectionRolling NUMERIC(18,4) ,@sCurrentSectionWinLoss NUMERIC(18,4) ,@sNextCapitalTemp NUMERIC(18,4) ,@sNextCapitalTempRemark NVARCHAR(2000) ,
						@sCurrentSectionRemark NVARCHAR(2000), @sNextRemark NVARCHAR(2000),@sIntroduceRemark NVARCHAR(2000),
						@sNextOnTableCapitalAmt NUMERIC(18,4) ,@sGunterPassword VARCHAR(30) ,@sDefaultMainCompNo int ,@sSettleShift CHAR(1) ,@sUpdBy bigint ,
						@sLastSectionNo INT , @sOpenAmountStr NVARCHAR(1000) 

				SELECT 
						@sCompNo = temp.wCompNo
						,@sOperateTranDtlRID = wOperateTranDtlRID
						,@sXMLOperateTranCompLst = wXMLOperateTranCompLst
						,@sCurrentSectionNo = wCurrentSectionNo
						,@sCurrentSectionRolling = wCurrentSectionRolling
						,@sCurrentSectionWinLoss = wCurrentSectionWinLoss
						,@sCurrentSectionRemark = wCurrentSectionRemark
						,@sNextCapitalTemp = wNextCapitalTemp
						,@sNextCapitalTempRemark = wNextCapitalTempRemark
						,@sNextOnTableCapitalAmt = wNextOnTableCapitalAmt
						,@sNextRemark = wNextRemark
						,@sIntroduceRemark = temp.wIntroduceRemark
						,@sGunterPassword = temp.wGunterPassword
						,@sOpenAmountStr = temp.wOpenAmountStr --開工金額 R#31279 2017-05-09
						,@sDefaultMainCompNo = wDefaultMainCompNo
						,@sSettleShift = wSettleShift
						,@sUpdBy = temp.wUpdBy
				FROM dbo.eOperateTranSectionTemp  AS temp
					INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = otd.wLastSectionNo		
				WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND temp.wStatusPlace = 1;
		
				EXEC [spa].[SetOperateTranSection]
						 @pCompNo = @sCompNo
						,@pOperateTranDtlRID = @sOperateTranDtlRID
						,@pXMLOperateTranCompLst = @sXMLOperateTranCompLst
						,@pCurrentSectionNo = @sCurrentSectionNo
						,@pCurrentSectionRolling = @sCurrentSectionRolling
						,@pCurrentSectionWinLoss = @sCurrentSectionWinLoss
						,@pCurrentSectionRemark = @sCurrentSectionRemark
						,@pNextCapitalTemp = @sNextCapitalTemp
						,@pNextCapitalTempRemark = @sNextCapitalTempRemark
						,@pNextOnTableCapitalAmt = @sNextOnTableCapitalAmt
						,@pNextRemark = @sNextRemark
						,@pIntroduceRemark = @sIntroduceRemark
						,@pGunterPassword = @sGunterPassword
						,@pOpenAmountStr = @sOpenAmountStr --開工金額 R#31279 2017-05-09
						,@pDefaultMainCompNo = @sDefaultMainCompNo
						,@pSettleShift = @sSettleShift
						,@pUpdBy = @sUpdBy
						,@pLastSectionNo = @sLastSectionNo OUTPUT
						,@pRtnCode = @pErrCode OUTPUT
						,@pErrMessage = @pErrMsg OUTPUT

				 IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
					BEGIN
						RAISERROR(@pErrMsg,16,1);
					END	

				UPDATE 	temp SET temp.wStatusPlace = @sStatusPlace,temp.wUpdBy = @pUpdBy ,temp.wUpdDt = GETDATE()
				FROM dbo.eOperateTranSectionTemp  AS temp
				INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = ( otd.wLastSectionNo - 1 )
				WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND temp.wStatusPlace = 1;

			END

			IF @pSetStatusPlace = 3
			BEGIN
				UPDATE 	temp SET temp.wStatusPlace = @sStatusPlace,temp.wUpdBy = @pUpdBy ,temp.wUpdDt = GETDATE()
					FROM dbo.eOperateTranSectionTemp  AS temp
					INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = otd.wLastSectionNo		
				WHERE wOperateTranDtlRID = @pOperateTranDtlRID;
			END
		END
       

	END
	-------update TranSection End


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
	        @sErrMessageLog NVARCHAR(4000)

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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
	    -- Write Log
	    EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH