SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ERollTranRecordInsertXML_OP_SysRetryProcess]
(
	/*
		版面:		轉碼管理->新增轉碼記錄 ;帳房轉碼->保存
		Remark:							@ERollTranRecordInsertXML function
	*/

	@pVwRollTranDtlXML		XML,
	@pOperateTranDtlXML		XML = NULL,
	@pRollTranDtlRID		BIGINT ,
	@pNewTran				INT, -- 從[spa].[eRollTranRecordInsertXML_OP] 返回
	@pRowCompNo				INT=10,	
	@pRtnCode		INT = 0 OUTPUT,
	@pErrMessage		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0
		

	
	DECLARE @OperateTranDtl TABLE
	(
		RowID BIGINT,
		wRefNo VARCHAR(20)
	)
	
	--SELECT * FROM @OperateTranDtl ; RETURN	
				
	SET @sBeginTranCount = @@trancount;
	SELECT @pRtnCode = 0, @pErrMessage = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
			
		DECLARE	@sInBackDayInsert AS BIT  = 0 , @sSeqNo INT;

		declare @RowID bigint,
				@wCompNo int,
				@wCageCodeIn varchar(14),
				@wTranNo varchar(14),
				@wSeqNo int,
				@wDate datetime,
				@wShift char(1),
				@wRollDateTime datetime,
				@wCashType varchar(5),
				@wRolling NUMERIC(22,4),
				@wDailyBal NUMERIC(22,4),
				@wMthBal NUMERIC(22,4),
				@wCageDailyBal numeric(22,4),
				@wCageMthBal numeric(22,4),
				@wRemark nvarchar(100),
				@wSetType varchar(5),
				@wUpdBy bigint,
				@wUpdDt datetime,
				@wPrtPage int,
				@wPrtRow int,
				@wCardCode nvarchar(5),
				@wPeriodCodeIn varchar(14),
				@wYear VARCHAR(4),
				@wMonth VARCHAR(2),
				@wCurrCode varchar(3),
				@wFxRate	NUMERIC(12,6),
				@wChipCode varchar(10),
				@wCounter varchar(2),
				@wRollTranRolling NUMERIC(22,4),
				@wAgentCodeIn varchar(14),
				@wAgentCode nvarchar(20),
				@wCName nvarchar(30),
				@wCageCName nvarchar(30),
				@wCashAmt NUMERIC(18,4),
				@wCapitalAmt NUMERIC(18,4),
				@wIOUAmt NUMERIC(18,4),
				@wCIOUAmt NUMERIC(18,4),
				@wMIOUAmt NUMERIC(18,4),
				@wCashRatioAmt NUMERIC(18,4),
				@wCapitalRatioAmt NUMERIC(18,4),
				@wIOURatioAmt NUMERIC(18,4),
				@wCIOURatioAmt NUMERIC(18,4),
				@wMIORatioAmt NUMERIC(18,4),
				@wCashRatio NUMERIC(18,4),
				@wCapitalRatio NUMERIC(18,4),
				@wIOURatio NUMERIC(18,4),
				@wCIOURatio NUMERIC(18,4),
				@wMIORatio NUMERIC(18,4),
				@wUpdCName nvarchar(30),
				@wIOURefNo varchar(15),
				@wAgentStaffName nvarchar(15),
				@wRefNoOperate VARCHAR(200),
				@wRefNoForeign VARCHAR(200),
				@wRefNoBPlay VARCHAR(200),
				@wSettleInstantTranNo varchar(20),
				@wIsMthInterestRoll char(1),
				@wIsLocalCapital char(1),
				@wFxRateChip NUMERIC(12, 6),
				@wRollingHKD NUMERIC(22, 4),
				@wTelbSessionID BIGINT,
				@wCustType char(1),
				@wPlayType varchar(10),
				@wRollSource VARCHAR(15)

		DECLARE 
			@sDocHandleRollTranDtl			INT
		DECLARE 
			@sDocHandleOperateTranDtl			INT
					
		set @wUpdDt = getdate();
				  
		EXEC sp_xml_preparedocument @sDocHandleRollTranDtl OUTPUT, @pVwRollTranDtlXML
					
		set @pErrMessage = '(Prepare XML)'
							
		SELECT
			*
		INTO
			#sVwRollTranDtl
		FROM OPENXML (@sDocHandleRollTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, wDate DATETIME, 
			wShift CHAR(1), wRollDateTime DATETIME2, wCashType VARCHAR(5), wRolling NUMERIC(22,4), wDailyBal NUMERIC(22,4), 
			wMthBal NUMERIC(22,4), wRemark NVARCHAR(100), wSetType VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME2, 
			wPrtPage INT, wPrtRow INT, wYear CHAR(4), wMonth CHAR(2), wIOURefNo VARCHAR(50), 
			wCardCode NVARCHAR(5), wPeriodCodeIn VARCHAR(14), wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wChipCode VARCHAR(10), wCounter VARCHAR(2), 
			wAgentStaffName NVARCHAR(50), wRollTranRolling NUMERIC(22,4), wAgentCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), 
			wAgentCode_Old NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wCName NVARCHAR(30), 
			wAgentCode_Display NVARCHAR(30), wLineGrp NVARCHAR(10), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), 
			wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), 

			wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), wCIOUAmt NUMERIC(18,4), wMIOUAmt NUMERIC(18,4),
			wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), wMIORatioAmt NUMERIC(18,4),
			wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wMIORatio NUMERIC(18,4),

			wUpdCName NVARCHAR(30), wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
			wSettleInstantTranNo VARCHAR(20), wIsMthInterestRoll char(1), wIsLocalCapital char(1), wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 4),
			wTelbSessionID BIGINT, wCustType char(1), wPlayType VARCHAR(50), wRollSource VARCHAR(15)
		)
		set @pErrMessage = '(XML Done)'
					
		declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, 
			wSetType, wYear, wMonth, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, wCurrCode, wChipCode, wCounter, wRollTranRolling, wAgentCodeIn, wAgentCode, wCName, wCageCName, 
			wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, ISNULL(wMIOUAmt,0),
			wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, ISNULL(wMIORatioAmt,0),
			wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, ISNULL(wMIORatio,0),
			wUpdCName, wIOURefNo,wAgentStaffName, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wSettleInstantTranNo, 
			wIsMthInterestRoll, wIsLocalCapital, wFxRateChip, wRollingHKD,wTelbSessionID, wCustType, wPlayType, wRollSource, wFxRate
		from #sVwRollTranDtl Order by wRollDateTime;
					
		open vRecCursor
		fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wTranNo,@wSeqNo,@wDate,@wShift,@wRollDateTime,@wCashType,@wRolling,@wDailyBal,@wMthBal,@wRemark,
			@wSetType, @wYear, @wMonth,@wUpdBy,@wUpdDt,@wPrtPage,@wPrtRow,@wCardCode,@wPeriodCodeIn,@wCurrCode,@wChipCode, @wCounter,@wRollTranRolling,@wAgentCodeIn,@wAgentCode,@wCName,@wCageCName,
			@wCashAmt,@wCapitalAmt,@wIOUAmt,@wCIOUAmt,@wMIOUAmt,
			@wCashRatioAmt,@wCapitalRatioAmt,@wIOURatioAmt,@wCIOURatioAmt,@wMIORatioAmt,
			@wCashRatio,@wCapitalRatio,@wIOURatio,@wCIOURatio,@wMIORatio,
			@wUpdCName, @wIOURefNo,@wAgentStaffName,@wRefNoOperate,@wRefNoForeign, @wRefNoBPlay, @wSettleInstantTranNo,@wIsMthInterestRoll,
			@wIsLocalCapital, @wFxRateChip, @wRollingHKD,@wTelbSessionID,@wCustType, @wPlayType, @wRollSource, @wFxRate
		close vRecCursor
		deallocate vRecCursor
		set @pErrMessage = '(SET VALUE)'
					
					
		EXEC sp_xml_preparedocument @sDocHandleOperateTranDtl OUTPUT, @pOperateTranDtlXML
		INSERT INTO @OperateTranDtl
		SELECT 
			RowID,wRefNo
		FROM OPENXML(@sDocHandleOperateTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wRefNo VARCHAR(20)
		)
		EXEC sp_xml_removedocument @sDocHandleOperateTranDtl
					
		set @pErrMessage = '(OPDB Data Loaded)'

		-- Operate Checking ----------------------------------------------------------------------------------------
		IF ISNULL(@wRefNoOperate, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
			DECLARE @sCntInvalidOperateRefNo INT = 0
			SELECT
				@sCntInvalidOperateRefNo = COUNT(*)
			FROM
				dbo.fnSplit(@wRefNoOperate, ',') refno
			LEFT JOIN
				@OperateTranDtl AS otd ON otd.wRefNo = refno.item
			WHERE
				otd.RowID IS NULL

			IF @sCntInvalidOperateRefNo > 0 BEGIN
				set @pRtnCode = 5
				set @pErrMessage = N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
				RAISERROR (@pErrMessage, 11, 1)
			END									
		END
		
		IF @pNewTran = 1 BEGIN
			SET @sSeqNo = 1
		END
		ELSE BEGIN
			SET @sSeqNo = ISNULL((SELECT MAX(wSeqNo) FROM eRollTranDtl WHERE wTranNo = @wTranNo),0) + 1;
		END
			
		IF ISNULL(@wRefNoOperate, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
			-- Check Any Changes
			DECLARE @sOriginalOperateRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalOperateRefNo = Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1)
			From(Select distinct ST2.wTranNo, 
					(Select ST1.wOperateTranRefNo + ',' AS [text()]
					From (SELECT DISTINCT wTranNo, wOperateTranRefNo FROM dbo.eRollTranDtlOperate) ST1
					Where ST1.wTranNo = ST2.wTranNo
					ORDER BY ST1.wTranNo
				For XML PATH ('')) [wOperateRefNo]
			From 
				dbo.eRollTranDtlOperate ST2) Main where wTranNo = @wTranNo
																
			IF @sOriginalOperateRefNo != @wRefNoOperate BEGIN
				-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
				SELECT
					@sCntInvalidOperateRefNo = COUNT(*)
				FROM
					dbo.fnSplit(@wRefNoOperate, ',') refno
				INNER JOIN
					@OperateTranDtl AS otd ON otd.wRefNo = refno.item --AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
					eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wOperateTranDtlRID = otd.RowID
																		
				IF @sCntInvalidOperateRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
					RAISERROR (@pErrMessage, 11, 1)
				END
																
				DELETE eRollTranDtlOperate WHERE wTranNo = @wTranNo
																
				INSERT INTO 
					dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
					@wTranNo, @pRollTranDtlRID, ot.wRefNo, ot.RowID, @wUpdBy, @wUpdDt
				FROM 
					@OperateTranDtl ot
				INNER JOIN
					(SELECT DISTINCT item FROM dbo.fnSplit(@wRefNoOperate, ',')) AS refNo ON ot.wRefNo = refNo.item
				--INNER JOIN
				--	eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
				--WHERE
				--	otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')

				--  更新場面相關的客人上下數的wOperateType = 'OP'
				/*
				IF (ISNULL(@wRefNoOperate, '') != '') BEGIN
					UPDATE eCustWinLossTran SET wOperateType = 'OP' WHERE wRollTranNo = @wTranNo AND wOperateType != 'OP'
				END
				*/
			END
		END

		IF @pNewTran = 1 BEGIN      
			UPDATE [dbo].[eRollTran] SET wRefNoOperate = @wRefNoOperate WHERE wTranNo=@wTranNo
		END

		SET @pRtnCode = 0
		SET @pErrMessage = 'OK'
		---------------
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

		IF ISNULL(@pRtnCode, 0) = 0 BEGIN
			SET @pRtnCode = 999;
		END
		SET @pErrMessage = CONCAT(@pErrMessage, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pRowCompNo, @wCompNo, @sProcedureName, @pErrMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sVwRollTranDtl') IS NOT NULL
	DROP TABLE #sVwRollTranDtl

END


GO
