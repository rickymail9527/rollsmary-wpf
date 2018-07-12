SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** eTelebetTranCheckOut ****/
/*
	Sample:25832
	DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wZoneCD="D" wCompNo="34" wCageCodeIn="3400000001" wCurDateTime="2017-08-11" wType="DAY_END_SETTLE" wDate="2017-08-11" wYearMth="201708" 
	wSessionID="25828" wSeqNo="4" wCapital="50000.0000" wCapital_C="50000.0000" wCapital_S="0" wCapital_I="0" 
	wCapital_CI="0" wCapital_MI="0" wRolling="50000.0000" wTableCheckOutAmt="0" wWinLoss="-50000.0000" wHasBet="Y" 
	wHasFundIn="Y" wTips="0.0000" wPropsChipRollTranRid="34000000010074" 
	wWithdrawal_Capital="0.0000" wWithdrawal_Win="0.0000" />
	</DataSet>')

	EXEC [spa].[SetTelebetTranInfo_EasyBet] @xml,'2017-08-11','','I',0,'',@pErrCode output,@pErrMsg output

	SELECt @pErrCode, @pErrMsg 
*/
CREATE PROCEDURE [spa].[SetTelebetTranInfo_EasyBet] (
	@pXML XML,
	@pDate DATE,
	@pYearMth VARCHAR(6),
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTranInfo_EasyBet', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@dAgentCodeIn AS varchar(14),
		@dDate DATE,
		@dCompNo INT,
		@dCageCodeIn VARCHAR(14),
		@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	
	CREATE TABLE #tmpAgentList(
		wRowNum			INT,
		wAgentCodeIn	VARCHAR(14)
	);

	--DBML
	/*
	SELECT RowID FROM @sReturnRowID
	RETURN;
	--*/
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustExternalRollDtl
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_TelebetTranInfo_EasyBet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wZoneCD VARCHAR(5),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCurDateTime DATETIME2(7),
			wType VARCHAR(15),
			wDate DATE,
			wYearMth VARCHAR(6),
			wSessionID BIGINT,
			wSeqNo int,
			wCapital numeric(18, 4),
			wCapital_C numeric(18, 4),
			wCapital_S numeric(18, 4),
			wCapital_I numeric(18, 4),
			wCapital_CI numeric(18, 4),
			wCapital_MI numeric(18, 4),
			wRolling numeric(18, 4),
			wTableCheckOutAmt numeric(18, 4),
			wWinLoss numeric(18, 4),
			wHasBet CHAR(1),
			wHasFundIn CHAR(1),
			wTips numeric(18, 4),
			wPropsChipRollTranRid BIGINT,
			wWithdrawal_Capital numeric(18, 4),
			wWithdrawal_Win numeric(18, 4)
			)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I'
		BEGIN
			DECLARE @sYearMth VARCHAR(6)
			DECLARE @sType VARCHAR(15)

			-- Set RowID by Sequence
			UPDATE #sDataSet_TelebetTranInfo_EasyBet
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_TelebetTranInfo_EasyBet

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_TelebetTranInfo_EasyBet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			UPDATE dst
			SET dst.wCompNo = mtcs.wCompNo,
				dst.wCageCodeIn = mtcs.wCageCodeIn
			FROM #sDataSet_TelebetTranInfo_EasyBet dst
			LEFT JOIN dbo.mTelebetCompSet mtcs 
				ON mtcs.wZoneCD = dst.wZoneCD

			IF (@pYearMth = '')
			BEGIN
				SET @sType = 'DAY_END_SETTLE'

				DELETE ettieb 
				--SELECT * 
				FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wType = @sType
					AND wDate = @pDate

				SELECT @sYearMth = msp.wYear+msp.wMonth 
				FROM dbo.mSettlePeriod msp
				WHERE msp.wCompNo = 95
				AND @pDate BETWEEN msp.wStartDate AND msp.wEndDate
			END
			ELSE
			BEGIN
				SET @sType = 'MTH_END_SETTLE'

				DELETE ettieb 
				--SELECT * 
				FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wType = @sType
					AND wYearMth = @pYearMth
					
				SET @sYearMth = @pYearMth
			END

			INSERT INTO [dbo].[eTelebetTranInfo_EasyBet]
			        ( [RowID] ,
			          [wCompNo] ,
			          [wCageCodeIn] ,
			          [wCurDateTime] ,
					  [wType],
					  [wDate],
					  [wYearMth],
			          [wSessionID] ,
			          [wSeqNo] ,
			          [wCapital] ,
			          [wCapital_C] ,
			          [wCapital_S] ,
			          [wCapital_I] ,
			          [wCapital_CI] ,
			          [wCapital_MI] ,
			          [wRolling] ,
			          [wTableCheckOutAmt] ,
			          [wWinLoss] ,
					  [wHasBet],
					  [wHasFundIn],
			          [wTips],
					  [wPropsChipRollTranRid],
					  [wWithdrawal_Capital],
					  [wWithdrawal_Win]
			        )
			SELECT [RowID] ,
			    [wCompNo] ,
			    [wCageCodeIn] ,
			    dbo.fnUTC8Now() ,
				@sType,
				ISNULL(@pDate, dbo.fnUTC8Now()),
				ISNULL(@sYearMth, '201708'),
			    [wSessionID] ,
			    [wSeqNo] ,
			    [wCapital] ,
			    [wCapital_C] ,
			    [wCapital_S] ,
			    [wCapital_I] ,
			    [wCapital_CI] ,
			    [wCapital_MI] ,
			    [wRolling] ,
			    [wTableCheckOutAmt] ,
			    [wWinLoss] ,
				[wHasBet],
				[wHasFundIn],
			    [wTips],
				[wPropsChipRollTranRid],
				[wWithdrawal_Capital],
				[wWithdrawal_Win]
			FROM #sDataSet_TelebetTranInfo_EasyBet

			--OP#15685 殺數報表 - 好e投沒能正常反映上下數
			--Recal bal table after update day end info
			IF (@sType = 'DAY_END_SETTLE')
			BEGIN
				;WITH cteAgentList AS
				(
					SELECT 
						b.wAgentCodeIn
					FROM #sDataSet_TelebetTranInfo_EasyBet a
					inner join dbo.eTelebetTran AS b WITH (nolock)
						ON b.wSessionID = a.wSessionID
					GROUP BY b.wAgentCodeIn
				)
				INSERT INTO #tmpAgentList
				(
					wRowNum,
					wAgentCodeIn
				)
				SELECT ROW_NUMBER() OVER (
					ORDER BY wAgentCodeIn
					),
				wAgentCodeIn
				FROM cteAgentList
				
				SET @sRuningIndex = 1

				SELECT @sRecCount = COUNT(*)
				FROM #tmpAgentList

				WHILE @sRuningIndex <= @sRecCount BEGIN
					SELECT 
						@dAgentCodeIn = a.wAgentCodeIn, @dDate = ISNULL(@pDate, dbo.fnUTC8Now())
					FROM #tmpAgentList a
					WHERE 
						a.wRowNum=@sRuningIndex;

					IF (ISNULL(@dAgentCodeIn,'') != '')
					BEGIN
						EXEC spa.SetQueProcsRecalRollDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
							@pFmDate = @dDate, -- date
							@pToDate = @dDate, -- date
							@pCompNo = 0, -- int
							@pCageCodeIn = '' -- varchar(14)
					END

					SET @sRuningIndex = @sRuningIndex + 1;
				END
			END
		END

		-- Return RowID affected
		SELECT RowID = RowID
		FROM #sDataSet_TelebetTranInfo_EasyBet

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	
	IF OBJECT_ID('tempdb..#tmpAgentList') IS NOT NULL
	   DROP TABLE #tmpAgentList;
END
GO
