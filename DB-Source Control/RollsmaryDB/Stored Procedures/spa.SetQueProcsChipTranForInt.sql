SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsChipTranForInt] (
	/*
		Remark: OP#38520,凍結存款現金回贈處理, Job去gen前有一日的數據到eChipTranForInt等table，為了存款回贈的處理

		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)

		EXEC [spa].[SetQueProcsChipTranForInt] NULL, '1000050268', 0, @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode AS pErrCode, @sErrMsg AS pErrMsg
	*/
	@pDate					DATE,
	@pAgentCodeIn			VARCHAR(14),
	@pTestMode				INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sThisTableName							VARCHAR(50) = 'eQueProcs', -- For RowID
			@sBeginTranCount						INT = 0,
			@sTableRecCount							INT = 0,
			@sMainCompNo							INT = 95,
			@sRowID									BIGINT,

			@sMinRecalDate						    DATE = '2020-04-30', --最小的Recal時間,因為2020-04-30之前的數據第一次上Live的時候，這個月開始才需要計算司警凍結存款單
			@sFromDateTime							DATETIME2(7), --開始時間
			@sToDateTime							DATETIME2(7) --結束時間
		
	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	CREATE TABLE #sSetQueProcsChipTranForInt_AgentList(
		wRowNum BIGINT PRIMARY KEY IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wSpParam VARCHAR(MAX)
	)
	CREATE INDEX index_key ON #sSetQueProcsChipTranForInt_AgentList(wAgentCodeIn)

	CREATE TABLE #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs(
		wAgentCodeIn VARCHAR(14),
		wStatus VARCHAR(1)
	)
	CREATE INDEX index_key ON #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs(wAgentCodeIn)

	BEGIN TRY
		--不傳日期的話，拿前一天
		IF @pDate IS NULL
		BEGIN
			SET @pDate = DATEADD(DAY,-1,GETDATE())
		END

		SET @sFromDateTime = @pDate
		SET @sToDateTime = DATEADD(DAY,1,@pDate) 

		--方便到時check是否有run到job
		INSERT INTO SUNERP_Log.dbo.SpLog
		(
			NounceToken,
			SpName,
			SpParam,
			TestMode
		)
		VALUES
		(
			'',            -- NounceToken - varchar(50)
			OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
			CONCAT('@pDate=', CONVERT(Date,@pDate),',','@pAgentCodeIn=',@pAgentCodeIn),           -- SpParam - nvarchar(max)
			0              -- TestMode - int
		)

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		IF @pDate < @sMinRecalDate 
		BEGIN
			SET @pErrCode = 999;
			SET @pErrMsg = CONCAT('FromDateTime Can Not Recal Before ',FORMAT(@pDate,'yyyy-MM-dd'))
			RAISERROR(@pErrMsg,16,1)
		END

		INSERT INTO #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs
		(
		    wAgentCodeIn,
		    wStatus
		)
		SELECT qp.wAgentCodeIn, qp.wStatus
		FROM dbo.eChipTranForIntQueProcs qp
		WHERE qp.wDate = @pDate AND
			  (qp.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '' OR qp.wAgentCodeIn = '') --判斷qp.wAgentCodeIn = ''是因為每一日都會insert一條空白的，已經完成的記錄，為之後判斷要不要再insert

		;WITH cteAgentList AS(
			SELECT ect.wAgentCodeIn
			FROM dbo.eChipTran ect
			WHERE ect.wType = 'B' AND
				  ect.wCashChip <> 0 AND
			      (ect.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
				  (ect.wCurDateTime >= @sFromDateTime) AND
				  (ect.wCurDateTime < @sToDateTime OR @sToDateTime IS NULL) AND
				  ect.wAgentCodeIn <> ''
			  
			UNION
		
			SELECT ect.wAgentCodeIn
			FROM dbo.eCapitalTran ect 
			WHERE ect.wType = 'H' AND
				  ect.wIsInterest = 'Y' AND
				  ect.wAmount <> 0 AND 
				  (ect.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
				  (ect.wCurDateTime >= @sFromDateTime) AND
				  (ect.wCurDateTime < @sToDateTime OR @sToDateTime IS NULL) AND
				  ect.wAgentCodeIn <> ''
		)
		INSERT INTO #sSetQueProcsChipTranForInt_AgentList
		(
		    wAgentCodeIn,
			wSpParam
		)
		SELECT cal.wAgentCodeIn,
			   '@pAgentCodeIn=''' + cal.wAgentCodeIn + '''' + 
			   ', @pDate=''' + CONVERT(VARCHAR(10), @pDate, 120) + '''' + 
			   ', @pFromDateTime=NULL' +
			   ', @pTestMode=0' +
			   ', @pErrCode=@pErrCode OUTPUT' +
               ', @pErrMsg=@pErrMsg OUTPUT'
		FROM cteAgentList cal
		GROUP BY cal.wAgentCodeIn

		IF EXISTS(SELECT 1 FROM #sSetQueProcsChipTranForInt_AgentList)
		BEGIN
			IF EXISTS(SELECT 1
				      FROM #sSetQueProcsChipTranForInt_AgentList al
					  INNER JOIN #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs qp ON qp.wAgentCodeIn = al.wAgentCodeIn
					  WHERE qp.wStatus = 'C')
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'Exists Records Status Is Completed';
				RAISERROR(@pErrMsg,16,1)
			END

			INSERT INTO dbo.eChipTranForIntQueProcs
			(
			    wAgentCodeIn,
			    wDate,
			    wStatus,
			    wNotExistFixRateList,
			    wErrMsg
			)
			SELECT al.wAgentCodeIn,
				   @pDate,
				   'O',
				   N'',
				   N''
			FROM #sSetQueProcsChipTranForInt_AgentList al
			LEFT JOIN #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs qp ON qp.wAgentCodeIn = al.wAgentCodeIn 
			WHERE qp.wAgentCodeIn IS NULL --不存在的才Insert

			SELECT @sTableRecCount = COUNT(1)
			FROM #sSetQueProcsChipTranForInt_AgentList al

			EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
									@pTableName = @sThisTableName,                 -- varchar(50)
									@pRecNum = @sTableRecCount,                     -- bigint
									@pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

			INSERT INTO dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			SELECT al.wRowNum + @sRowID,
				   @sMainCompNo,
				   'RECAL_CHIPTRAN_FOR_INT',
				   'util.RecalChipTranForInt',
				   al.wSpParam,
				   'O',
				   dbo.fnUTC8Now(),
				   1000000000,
				   dbo.fnUTC8Now(),
				   1000000000,
				   NULL,
				   5
			FROM #sSetQueProcsChipTranForInt_AgentList al
		END
		
		IF NOT EXISTS(SELECT 1 
						FROM #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs qp
						WHERE qp.wAgentCodeIn = '')
		BEGIN
			--insert一條完成的記錄，為了之後計算存款回贈的時候可以判斷到有insert了
			INSERT INTO dbo.eChipTranForIntQueProcs
			(
				wAgentCodeIn,
				wDate,
				wStatus,
				wNotExistFixRateList,
				wErrMsg
			)
			VALUES
			(   '',        -- wAgentCodeIn - varchar(14)
				@pDate, -- wDate - date
				'C',        -- wStatus - varchar(1)
				N'',       -- wNotExistFixRateList - nvarchar(max)
				N''        -- wErrMsg - nvarchar(max)
				)
		END



		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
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
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END 

	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sSetQueProcsChipTranForInt_AgentList') IS NOT NULL
		DROP TABLE #sSetQueProcsChipTranForInt_AgentList

	IF OBJECT_ID('tempdb..#sSetQueProcsChipTranForInt_ChipTranForIntQueProcs') IS NOT NULL
		DROP TABLE #sSetQueProcsChipTranForInt_ChipTranForIntQueProcs
		

	
END
GO
