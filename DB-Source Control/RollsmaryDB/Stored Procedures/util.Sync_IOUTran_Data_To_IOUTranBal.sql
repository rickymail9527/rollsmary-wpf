SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_IOUTran_Data_To_IOUTranBal]
	--R#42350,OP#15488 IOU Running Balance table
	--Sync eIOUTran 和 eSpecialIOUTran的data to eIOUTranBal
	--每次Sync會清空dbo.eIOUTranBal的數據
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
			@sCntIOUTranBal INT,
			@sVoidXMLStr_IOUTranBal XML,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sAgentCodeIn VARCHAR(14),
			@sCurAmountHKD NUMERIC(18,4),
			@sCurTotIOUAmtHKD NUMERIC(18,4),
			@sErrCode INT,
			@sErrMsg NVARCHAR(MAX),
			@sFxRateIsNullCnt INT

	CREATE TABLE #sIOUTranData(
		wIndex BIGINT,
		RowID BIGINT,
		wCurDateTime DATETIME2(7),
		wDate DATE,
		wShift CHAR(1),
		wYearMth VARCHAR(6),
		wAgentCodeIn VARCHAR(14),
		wIOUType VARCHAR(5),
		wTranType VARCHAR(5),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4),
		wFxRate NUMERIC(12, 6),
		wAmountHKD NUMERIC(18, 4),
		wTotIOUAmtHKD NUMERIC(18, 4)
		CONSTRAINT pk_eIOUTranData PRIMARY KEY (wIndex) 
	);

	CREATE TABLE #sAgentCodeIn_TotIOUAmtHKD(
		wAgentCodeIn VARCHAR(14),
		wTotIOUAmtHKD NUMERIC(18, 4)
		CONSTRAINT pk_eAgentCodeIn_TotIOUAmtHKD PRIMARY KEY (wAgentCodeIn) 
	)

	SET @sBeginTranCount = @@trancount;
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		PRINT 'Begin Checking'
		;WITH cteIOUTranData AS(
			SELECT iou.RowID, iou.wCurDateTime, iou.wDate, iou.wShift, iou.wPeriodCodeIn, iou.wAgentCodeIn, 'IOU' AS wIOUType, iou.wTranType, iou.wCurrCode, iou.wAmount, iou.wFxRate, iou.wAmountHKD
			FROM dbo.eIOUTran iou WITH(NOLOCK)
			UNION
			SELECT siou.RowID, siou.wCurDateTime, siou.wDate, siou.wShift, siou.wPeriodCodeIn, siou.wAgentCodeIn, IIF(siou.wType IN ('Y','F'),siou.wType,'IOU') AS wIOUType, siou.wTranType, siou.wCurrCode, siou.wAmount, siou.wFxRate, siou.wAmountHKD
			FROM dbo.eSpecialIOUTran siou WITH(NOLOCK)
		)
		SELECT @sFxRateIsNullCnt = COUNT(1)
		FROM cteIOUTranData
		WHERE wFxRate IS NULL OR wCurrCode IS NULL

		IF(@sFxRateIsNullCnt > 0)
		BEGIN
			RAISERROR ('Checking Fail,Exist NULL wFxRate OR wCurrCode IN dbo.eIOUTran/dbo.eSpecialIOUTran', 16, 1);
		END
		PRINT 'End Checking'

		PRINT 'START'
		;WITH cteIOUTranData AS(
			SELECT iou.RowID, iou.wCurDateTime, iou.wDate, iou.wShift, iou.wPeriodCodeIn, iou.wAgentCodeIn, 'IOU' AS wIOUType, iou.wTranType, iou.wCurrCode, iou.wAmount, iou.wFxRate, iou.wAmountHKD
			FROM dbo.eIOUTran iou WITH(NOLOCK)
			UNION
			SELECT siou.RowID, siou.wCurDateTime, siou.wDate, siou.wShift, siou.wPeriodCodeIn, siou.wAgentCodeIn, IIF(siou.wType IN ('Y','F'),siou.wType,'IOU') AS wIOUType, siou.wTranType, siou.wCurrCode, siou.wAmount, siou.wFxRate, siou.wAmountHKD
			FROM dbo.eSpecialIOUTran siou WITH(NOLOCK)
		)

		INSERT INTO #sIOUTranData
				( wIndex ,
				  RowID ,
				  wCurDateTime ,
				  wDate ,
				  wShift ,
				  wYearMth ,
				  wAgentCodeIn ,
				  wIOUType ,
				  wTranType ,
				  wCurrCode ,
				  wAmount ,
				  wFxRate ,
				  wAmountHKD ,
				  wTotIOUAmtHKD
				)
		SELECT ROW_NUMBER() OVER(ORDER BY itd.wCurDateTime),itd.RowID, itd.wCurDateTime, itd.wDate, itd.wShift, msp.wYear + msp.wMonth, itd.wAgentCodeIn, itd.wIOUType,itd.wTranType, itd.wCurrCode, itd.wAmount, itd.wFxRate, itd.wAmountHKD, 0
		FROM cteIOUTranData itd
		INNER JOIN dbo.mSettlePeriod msp WITH(NOLOCK) ON msp.wPeriodCodeIn = itd.wPeriodCodeIn

		INSERT INTO #sAgentCodeIn_TotIOUAmtHKD( wAgentCodeIn, wTotIOUAmtHKD )
		SELECT itd.wAgentCodeIn, 0
		FROM #sIOUTranData itd
		GROUP BY itd.wAgentCodeIn

		SELECT @sCntIOUTranBal = COUNT(1) FROM [dbo].[eIOUTranBal] WITH (NOLOCK)

		SELECT 'Before Sync',@sCntIOUTranBal AS eIOUTranBal_Cnt
		PRINT 'Get Start COUNT'

		SELECT @sRecCount = COUNT(1) FROM #sIOUTranData
		WHILE @sRuningIndex <= @sRecCount
		BEGIN
			SELECT @sAgentCodeIn = itd.wAgentCodeIn, @sCurAmountHKD = IIF(itd.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO','PO'),ISNULL(itd.wAmountHKD,0),IIF(itd.wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR','PR'),ISNULL(itd.wAmountHKD,0) * (-1),0))
			FROM #sIOUTranData itd
			WHERE itd.wIndex = @sRuningIndex

			SELECT @sCurTotIOUAmtHKD = wTotIOUAmtHKD + @sCurAmountHKD
			FROM #sAgentCodeIn_TotIOUAmtHKD
			WHERE wAgentCodeIn = @sAgentCodeIn

			UPDATE itd
			SET itd.wTotIOUAmtHKD = @sCurTotIOUAmtHKD
			FROM #sIOUTranData itd
			WHERE itd.wIndex = @sRuningIndex

			UPDATE atia
			SET atia.wTotIOUAmtHKD = @sCurTotIOUAmtHKD
			FROM #sAgentCodeIn_TotIOUAmtHKD atia
			WHERE atia.wAgentCodeIn = @sAgentCodeIn 

			--PRINT(CONCAT('AgentCodeIn_wIndex:',@sRuningIndex, ' AgentCodeIn:',@sAgentCodeIn))

			SET @sRuningIndex = @sRuningIndex + 1;
		END


		ALTER TABLE [dbo].[eIOUTranBal] DISABLE TRIGGER ALL

		TRUNCATE TABLE [dbo].[eIOUTranBal]

		SELECT @sVoidXMLStr_IOUTranBal = (									
					SELECT 
					0 AS RowID
					,ds.wCurDateTime
					,ds.wDate
					,ds.wShift
					,ds.wYearMth
					,ds.wAgentCodeIn
					,ds.wIOUType 
					,ds.RowID AS wReferRid
					,ds.wTranType 
					,ds.wCurrCode 
					,ds.wAmount 
					,ds.wFxRate
					,ds.wTotIOUAmtHKD
					FROM #sIOUTranData ds
					FOR XML RAW('Record'), ROOT('DataSet') )
			
		EXEC spa.SetIOUTranBal @sVoidXMLStr_IOUTranBal,'I',0,'',@sErrCode output,@sErrMsg OUTPUT
		IF ISNULL(@sErrMsg,'') <> ''
		BEGIN
			RAISERROR(@sErrMsg,16,1);
		END

		ALTER TABLE [dbo].[eIOUTranBal] ENABLE TRIGGER ALL

		SELECT @sCntIOUTranBal = COUNT(1) FROM [dbo].[eIOUTranBal] WITH (NOLOCK)


		SELECT 'After Sync',@sCntIOUTranBal AS eIOUTranBal_Cnt
		PRINT 'Get End COUNT'

		PRINT 'END'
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


        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH


	IF OBJECT_ID('tempdb..#sIOUTranData') IS NOT NULL
			DROP TABLE #sIOUTranData;
	IF OBJECT_ID('tempdb..#sAgentCodeIn_TotIOUAmtHKD') IS NOT NULL
			DROP TABLE #sAgentCodeIn_TotIOUAmtHKD;

END
GO
