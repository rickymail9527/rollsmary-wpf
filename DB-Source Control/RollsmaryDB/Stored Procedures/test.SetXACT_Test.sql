SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetXACT_Test]
(  
	-- exec test.SetXACT_Test -1
	@pRtnCode	int =-1 output
)
AS 
BEGIN
	-- SET XACT_ABORT ON will cause the transaction to be uncommittable
	-- when the constraint violation occurs. 
		SET XACT_ABORT ON;
		DECLARE @sBeginTranCount BIGINT
		SET @sBeginTranCount=@@trancount
		DECLARE 
    	@sDocHandleRollTranDtl			INT ,
		@pVwRollTranDtlXML XML
		
		set @pVwRollTranDtlXML =N'<DataSet><Record RowID="0" wCompNo="10" wCageCodeIn="1000000001" wTranNo="" wSeqNo="1" wDate="2016-03-09" wShift="2" wRollDateTime="2016-03-17" wCashType="N" wChipCode="HKD" wRolling="5000000.0000" wDailyBal="0" wMthBal="0" wRemark="[345組 7123張鈞於星際 日期:2016-03-17 16:20 即出:500萬]轉碼轉入" wSetType="KEY" wUpdBy="1000000000" wUpdDt="2016-03-17" wPrtPage="1" wPrtRow="1" wPeriodCodeIn="10_201603_00" wTableType="" wCurrCode="HKD" wCardCode="" wFxRate="1.000000" wCounter="1" wAgentStaffName="" wAgentCodeIn="2300021527" wCName="四季巿場部客即出" wLineGrp="X" wCageCName="星際" wCashAmt="5000000.0000" wCapitalAmt="0" wIOUAmt="0" wCIOUAmt="0" wOperateRefNo="" wSettleInstantTranNo="10_20160309_003324" wRefNoBPlay="" wPlayType="" wIsMthInterestRoll="N" wIsLocalCapital="N"/></DataSet>'
	
		begin try	
			EXEC sp_xml_preparedocument @sDocHandleRollTranDtl OUTPUT, @pVwRollTranDtlXML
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
				wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), 
				wCIOUAmt NUMERIC(18,4), wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), 
				wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wUpdCName NVARCHAR(30), 
				wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
				wSettleInstantTranNo VARCHAR(20), wIsMthInterestRoll char(1), wIsLocalCapital char(1), wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 4),
				wTelbSessionID BIGINT, wCustType char(1), wPlayType VARCHAR(50)
		)
		end try
		begin catch
			SELECT 'TESET',
				 ERROR_NUMBER() AS ErrorNumber
				,ERROR_SEVERITY() AS ErrorSeverity
				,ERROR_STATE() AS ErrorState
				,ERROR_LINE () AS ErrorLine
				,ERROR_PROCEDURE() AS ErrorProcedure
				,ERROR_MESSAGE() AS ErrorMessage;
		end catch
		BEGIN TRY 
		  IF @sBeginTranCount = 0 
				BEGIN TRANSACTION;
				-- A FOREIGN KEY constraint exists on this table. This 
				-- statement will generate a constraint violation error.
		
		
	
		 --begin try
		 -- --Update d set wcompno='abc' FROM mDevice d
		 -- --WHERE RowID = 1;
		 --end try
		 --begin catch
		 --end catch

		 DECLARE @sRecipients VARCHAR(MAX) = ''
		 DECLARE @sSubject NVARCHAR(100)
		 DECLARE @sMessage NVARCHAR(MAX)
		 BEGIN TRY 
			
			Set @sSubject = N'Testing'
			Set @sMessage = N'TEST ABC'
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
			@subject = @sSubject,
			@body = @sMessage,
			@body_format = 'TEXT';
			
			/*
			DECLARE @sMemRecipients VARCHAR(MAX) = ''
			DECLARE @sMemSubject NVARCHAR(100)
			DECLARE @sMemMessage NVARCHAR(MAX)
			set @sMemRecipients=N'swmembership.mo@suncity-group.com'
			set @sMemSubject =N'星際 - 345組 7224 - 入場提示'
			set @sMemMessage=	N'進場： 星際
			戶口： (345組 7224) 四季巿場部客即出
			時間： 2016-03-17 15:52:15'

			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sMemRecipients,
						@subject = @sMemSubject,
						@body = @sMemMessage,
						@body_format = 'TEXT';

			*/
		 END TRY
		 BEGIN CATCH    
		  print 'error'
		 END CATCH


		 select 'ABC'
			-- If the DELETE statement succeeds, commit the transaction.
			IF @sBeginTranCount = 0 AND @@trancount > 0
			begin
				select 'commt'
				COMMIT TRANSACTION;
			end
			set @pRtnCode=1
		END TRY
		BEGIN CATCH
			set @pRtnCode =-1
			

			SELECT 
				 ERROR_NUMBER() AS ErrorNumber
				,ERROR_SEVERITY() AS ErrorSeverity
				,ERROR_STATE() AS ErrorState
				,ERROR_LINE () AS ErrorLine
				,ERROR_PROCEDURE() AS ErrorProcedure
				,ERROR_MESSAGE() AS ErrorMessage;

			-- Test XACT_STATE:
				-- If 1, the transaction is committable.
				-- If -1, the transaction is uncommittable and should 
				--     be rolled back.
				-- XACT_STATE = 0 means that there is no transaction and
				--     a commit or rollback operation would generate an error.

			-- Test whether the transaction is uncommittable.
			IF (XACT_STATE()) = -1
			BEGIN
				PRINT
					N'The transaction is in an uncommittable state.' +
					'Rolling back transaction.'
				IF @sBeginTranCount = 0 AND @@trancount > 0				
					ROLLBACK TRANSACTION;
			END;

			-- Test whether the transaction is committable.
			IF (XACT_STATE()) = 1
			BEGIN
				PRINT
					N'The transaction is committable.' +
					'Committing transaction.'
				COMMIT TRANSACTION;   
			END;
	END CATCH;
	IF OBJECT_ID('tempdb..#sVwRollTranDtl') IS NOT NULL 
		DROP TABLE #sVwRollTranDtl	
END
GO
