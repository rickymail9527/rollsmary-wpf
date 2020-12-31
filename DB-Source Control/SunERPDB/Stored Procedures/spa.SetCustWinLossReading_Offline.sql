SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetCustWinLossReading_Offline]
(/*
	版面：IPad抄錶


*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eCustWinLossReading', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sNow					DATETIME2 = dbo.fnUTC8Now(),
		@sLoopStart				INT = 1 
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE @sCustWinLossTranRIDTable TABLE(
	    wRowNum BIGINT,
		wCustWinLossTranRID BIGINT
	)

	DECLARE @sCustWinLossReading TABLE(
		wRowNum BIGINT,
	    RowID BIGINT,
		wCustWinLossTranRID BIGINT
	)

	--For VS DBML/EDMX
	--SELECT * FROM @sReturnRowID; RETURN;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustWinLossDtlReading
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCustWinLossTranRID, wSeqNo), 
	    *
	INTO
	    #sDataSet_SetCustWinLossDtlReading
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCustWinLossTranRID BIGINT, wSeqNo INT, wCurDateTime DATETIME2, wTableCodeIn VARCHAR(14), wBanker_NN NUMERIC(18,4), wBanker_Cash NUMERIC(18,4), 
		wPlayer_NN NUMERIC(18,4), wPlayer_Cash NUMERIC(18,4), wBankerPair_NN NUMERIC(18,4), wBankerPair_Cash NUMERIC(18,4), wPlayerPair_NN NUMERIC(18,4), wPlayerPair_Cash NUMERIC(18,4), 
		wTie_NN NUMERIC(18,4), wTie_Cash NUMERIC(18,4), wIn_NN NUMERIC(18,4), wIn_Cash NUMERIC(18,4), wOut_NN NUMERIC(18,4), wOut_Cash NUMERIC(18,4), wTableAmt_NN NUMERIC(18,4), wTableAmt_Cash NUMERIC(18,4), 
		wWinLoss_NN NUMERIC(18,4), wWinLoss_Cash NUMERIC(18,4), wRolling_NN NUMERIC(18,4), wRolling_Cash NUMERIC(18,4), 
		wIsCapital CHAR(1), wCustWinLossRemarkRID BIGINT, wCustWinLossRemarkVoidRID BIGINT,wFortuneNum INT,
		wUpdBy BIGINT, wUpdDt DATETIME2, wAmtType VARCHAR(10), wStatus VARCHAR(1), RecordState VARCHAR(1)
	)
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
  		 
	              
			
		--這部分是原先只有插入操作的時候的代碼
		--UPDATE #sDataSet_SetCustWinLossDtlReading SET RowID = 0;
		--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustWinLossDtlReading
		--WHILE @sRuningIndex <= @sRecCount BEGIN
		--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
		--	UPDATE #sDataSet_SetCustWinLossDtlReading SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					
				
		--	DECLARE @sCustWinLossTranRID BIGINT,
		--			@sTableCodeIn varchar(15),
		--			@sPreSeqNo int , -- 前一條SeqNo
		--			@sIsAddCapital CHAR(1), --是否加彩
		--			@sRolling  NUMERIC(18, 4), --Rolling目前只有泥碼
		--			@sTotalRolling_NN NUMERIC(18, 4), --SUM全部wIsCapital = 'Y'的wRolling（泥）
		--			@sTotalRolling_Cash NUMERIC(18, 4),--SUM全部wIsCapital = 'Y'的wRolling（現金）
		--			@sPreTableAmt_NN  NUMERIC(18, 4),--前一條的枱面數NN
		--			@sPreTableAmt_Cash NUMERIC(18, 4), --前一條的枱面數Cash
		--			@sTableAmt_NN NUMERIC(18, 4), --枱面數（泥）
		--			@sTableAmt_Cash NUMERIC(18, 4), --枱面數（現金）
		--			@sWinLoss_NN  NUMERIC(18, 4),  --WinLoss（泥）
		--			@sWinLoss_Cash NUMERIC(18, 4); --WinLoss（現金）
			
		--	--從XML取得關鍵Field(wCustWinLossTranRID,wRolling,wIsAddCapital)
		--	SELECT @sCustWinLossTranRID = wCustWinLossTranRID, @sRolling = wRolling_NN ,@sIsAddCapital = wIsCapital,@sTableCodeIn = wTableCodeIn  FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sRuningIndex;
		--	IF ISNULL(@sTableCodeIn,'') = ''
		--	BEGIN
		--		SELECT @sTableCodeIn = wTableCodeIn FROM [dbo].[eCustWinLossTran] WHERE RowID = @sCustWinLossTranRID;
		--	END

		--	--前一條的枱面數
		--	IF (SELECT COUNT(*) FROM [dbo].[eCustWinLossReading] WHERE wCustWinLossTranRID = @sCustWinLossTranRID) > 0 BEGIN
		--		SELECT @sPreSeqNo = MAX(wSeqNo)  FROM [dbo].[eCustWinLossReading] WHERE wCustWinLossTranRID = @sCustWinLossTranRID;
		--		SELECT TOP 1 @sPreTableAmt_NN  = wTableAmt_NN, 
		--						@sPreTableAmt_Cash = wTableAmt_Cash 
		--			FROM [dbo].[eCustWinLossReading] 
		--			WHERE wCustWinLossTranRID = @sCustWinLossTranRID AND wSeqNo = @sPreSeqNo ORDER BY  wUpdDt DESC;
		--	END ELSE 
		--	BEGIN
		--		SET @sPreSeqNo = 0;
		--		SET @sPreTableAmt_NN = @sRolling;
		--		SET @sPreTableAmt_Cash = 0;
		--	END 

--      		--枱面數（泥） = 前一條的枱面數(泥) + 庄(泥) + 閒(泥) + 庄對(泥) + 閒對(泥) + 和(泥) - OUT(泥) + IN(泥) + Rolling
		--	--枱面數（現金,wIsCapital = 'Y'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金)  
		--	--枱面數（現金,wIsCapital = 'N'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金) - Rolling
		--	SELECT @sTableAmt_NN = CASE WHEN @sPreSeqNo = 0 THEN 0 ELSE ISNULL(@sPreTableAmt_NN,0) END + 
		--							ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
		--							ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) + ISNULL(@sRolling,0),
		--			@sTableAmt_Cash = CASE WHEN @sPreSeqNo = 0 THEN 0 ELSE ISNULL(@sPreTableAmt_Cash,0) END + 
		--								ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
		--								ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) - (CASE WHEN @sIsAddCapital = 'Y' THEN 0 ELSE ISNULL(@sRolling,0) END)
		--		FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sRuningIndex; 

		--	--SUM全部wIsCapital = 'Y'的wRolling（泥
		--	--SUM全部wIsCapital = 'Y'的wRolling（現金）
		--	SELECT @sTotalRolling_NN = SUM(ISNULL(wRolling_NN,0)), 
		--			@sTotalRolling_Cash = SUM(ISNULL(wRolling_Cash,0)) 
		--		FROM [dbo].[eCustWinLossReading] 
		--		WHERE wCustWinLossTranRID = @sCustWinLossTranRID AND wIsCapital = 'Y';
		
		--	--還要加本次未寫入的
		--	IF @sIsAddCapital = 'Y'
		--	BEGIN
		--		SELECT @sTotalRolling_NN =  ISNULL(@sTotalRolling_NN,0) + ISNULL(wRolling_NN,0),
		--				@sTotalRolling_Cash = ISNULL(@sTotalRolling_Cash,0) + ISNULL(wRolling_Cash,0)
		--			FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sRuningIndex; 
		--	END 

		--	/*
		--		本金 = 所有wIsCapital = 'Y'的轉碼數
		--		WinLoss = 前一條的枱面數 + 庄 + 閒 + 庄對 + 閒對 + 和 - OUT + IN - 本金
		--	*/
		--	SELECT @sWinLoss_NN = ISNULL(@sPreTableAmt_NN,0) + ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
		--							ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) - ISNULL(@sTotalRolling_NN,0), 
		--				@sWinLoss_Cash =ISNULL(@sPreTableAmt_Cash,0) + ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
		--							ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) -ISNULL(@sTotalRolling_Cash,0) 
		--			FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sRuningIndex; 
		--	--寫入Record
		--	INSERT INTO 
		--		[dbo].[eCustWinLossReading] 
		--		(
		--			RowID, wCustWinLossTranRID, wSeqNo, wCurDateTime, wTableCodeIn, wBanker_NN, wBanker_Cash, 
		--			wPlayer_NN, wPlayer_Cash, wBankerPair_NN, wBankerPair_Cash, wPlayerPair_NN, wPlayerPair_Cash, 
		--			wTie_NN, wTie_Cash, wIn_NN, wIn_Cash, wOut_NN, wOut_Cash, wTableAmt_NN, wTableAmt_Cash, 
		--			wWinLoss_NN, wWinLoss_Cash, wRolling_NN, wRolling_Cash, wIsCapital, wCustWinLossRemarkRID, 
		--			wCustWinLossRemarkVoidRID,wFortuneNum,wUpdBy, wUpdDt)
					
		--	SELECT
	--          	-- Can use dbo.fnGetAllFieldNameInTable('eCustWinLossDtlReading','','N','N','N','') to get below string
		--		RowID, 
		--		wCustWinLossTranRID, 
		--		ISNULL(@sPreSeqNo,0) + 1,
		--		ISNULL(wCurDateTime,GETDATE()), 
		--		ISNULL(@sTableCodeIn,0),
		--		wBanker_NN, 
		--		wBanker_Cash, 
		--		wPlayer_NN, 
		--		wPlayer_Cash, 
		--		wBankerPair_NN, 
		--		wBankerPair_Cash, 
		--		wPlayerPair_NN, 
		--		wPlayerPair_Cash, 
		--		wTie_NN, 
		--		wTie_Cash, 
		--		wIn_NN, 
		--		wIn_Cash, 
		--		wOut_NN, 
		--		wOut_Cash, 
		--		@sTableAmt_NN , 
		--		@sTableAmt_Cash, 
		--		@sWinLoss_NN, 
		--		@sWinLoss_Cash, 
		--		wRolling_NN, 
		--		wRolling_Cash, 
		--		wIsCapital, 
		--		wCustWinLossRemarkRID, 
		--		wCustWinLossRemarkVoidRID,
		--		ISNULL(wFortuneNum,0),
		--		wUpdBy, 
		--		GETDATE()
		--	FROM
		--		#sDataSet_SetCustWinLossDtlReading
		--		WHERE wRowNum = @sRuningIndex;


	--          SET @sRuningIndex = @sRuningIndex + 1;
		--END  --END Loop WHILE @sRuningIndex <= @sRecCount 	

		DECLARE @sCustWinLossTranRID BIGINT,
					--@sRowID BIGINT,
					@sTableCodeIn VARCHAR(14),
					@sPreSeqNo INT , -- 前一條SeqNo
					@sIsAddCapital CHAR(1), --是否加彩
					@sRolling  NUMERIC(18, 4), --Rolling目前只有泥碼
					@sTotalRolling_NN NUMERIC(18, 4), --SUM全部wIsCapital = 'Y'的wRolling（泥）
					@sTotalRolling_Cash NUMERIC(18, 4),--SUM全部wIsCapital = 'Y'的wRolling（現金）
					@sPreTableAmt_NN  NUMERIC(18, 4),--前一條的枱面數NN
					@sPreTableAmt_Cash NUMERIC(18, 4), --前一條的枱面數Cash
					@sTableAmt_NN NUMERIC(18, 4), --枱面數（泥）
					@sTableAmt_Cash NUMERIC(18, 4), --枱面數（現金）
					@sWinLoss_NN  NUMERIC(18, 4),  --WinLoss（泥）
					@sWinLoss_Cash NUMERIC(18, 4), --WinLoss（現金）
					@sMinRowID BIGINT, --最小的wSeqNo對應的RowID,這個是用來判斷是否有前面枱數的
					@sMinDelSeqNo INT, --刪除的數據中最小的wSeqNo，這個將決定從哪裡重新開始算
					@sCurSeqNo INT, --當前的wSeqNo
					@sUpdBy BIGINT --经手人

		--存在新增修改和刪除同時有的時候
		SET @sLoopStart = 1

        WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                    FROM   #sDataSet_SetCustWinLossDtlReading
                                ) )
            BEGIN
                IF ( SELECT RecordState
                        FROM   #sDataSet_SetCustWinLossDtlReading
                        WHERE  wRowNum = @sLoopStart
                    ) = 'I'
                    BEGIN
						    
						--從XML取得關鍵Field(wCustWinLossTranRID,wRolling,wIsAddCapital)
						SELECT @sCustWinLossTranRID = wCustWinLossTranRID, @sRolling = wRolling_NN ,@sIsAddCapital = wIsCapital,@sTableCodeIn = wTableCodeIn  FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sLoopStart;
						IF ISNULL(@sTableCodeIn,'') = ''
						BEGIN
							SELECT @sTableCodeIn = wTableCodeIn FROM RollsMary.[dbo].[eCustWinLossTran] WHERE RowID = @sCustWinLossTranRID;
						END

						--先獲取到@sPreSeqNo
						IF (SELECT COUNT(*) FROM RollsMary.[dbo].[eCustWinLossReading] WHERE wCustWinLossTranRID = @sCustWinLossTranRID) > 0 BEGIN
							SELECT @sPreSeqNo = MAX(wSeqNo)  FROM RollsMary.[dbo].[eCustWinLossReading] WHERE wCustWinLossTranRID = @sCustWinLossTranRID;
							--如果不存在刪除的情況下，直接就算出wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash相關的條件
							IF(SELECT COUNT(*) FROM #sDataSet_SetCustWinLossDtlReading WHERE RecordState = 'D') = 0 BEGIN
								SELECT TOP 1 @sPreTableAmt_NN  = wTableAmt_NN, 
											@sPreTableAmt_Cash = wTableAmt_Cash 
								FROM RollsMary.[dbo].[eCustWinLossReading] 
								WHERE wCustWinLossTranRID = @sCustWinLossTranRID AND wSeqNo = @sPreSeqNo AND wStatus = 'A' ORDER BY  wUpdDt DESC;
							END
						END ELSE 
						BEGIN
							SET @sPreSeqNo = 0;
							SET @sPreTableAmt_NN = @sRolling;
							SET @sPreTableAmt_Cash = 0;
						END
							
						--如果不存在刪除的情況下，直接就算出wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash相關的條件，然後插入數據
						IF(SELECT COUNT(*) FROM #sDataSet_SetCustWinLossDtlReading WHERE RecordState = 'D') = 0 BEGIN
							--枱面數（泥） = 前一條的枱面數(泥) + 庄(泥) + 閒(泥) + 庄對(泥) + 閒對(泥) + 和(泥) - OUT(泥) + IN(泥) + Rolling
							--枱面數（現金,wIsCapital = 'Y'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金)  
							--枱面數（現金,wIsCapital = 'N'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金) - Rolling
							SELECT @sTableAmt_NN = CASE WHEN @sPreSeqNo = 0 THEN 0 ELSE ISNULL(@sPreTableAmt_NN,0) END + 
													ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
													ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) + ISNULL(@sRolling,0),
									@sTableAmt_Cash = CASE WHEN @sPreSeqNo = 0 THEN 0 ELSE ISNULL(@sPreTableAmt_Cash,0) END + 
														ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
														ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) - (CASE WHEN @sIsAddCapital = 'Y' THEN 0 ELSE ISNULL(@sRolling,0) END)
								FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sLoopStart; 

							--SUM全部wIsCapital = 'Y'的wRolling（泥）
							--SUM全部wIsCapital = 'Y'的wRolling（現金）
							SELECT @sTotalRolling_NN = SUM(ISNULL(wRolling_NN,0)), 
									@sTotalRolling_Cash = SUM(ISNULL(wRolling_Cash,0)) 
								FROM RollsMary.[dbo].[eCustWinLossReading] 
								WHERE wCustWinLossTranRID = @sCustWinLossTranRID AND wIsCapital = 'Y' AND wStatus = 'A';
		
							--還要加本次未寫入的
							IF @sIsAddCapital = 'Y'
							BEGIN
								SELECT @sTotalRolling_NN =  ISNULL(@sTotalRolling_NN,0) + ISNULL(wRolling_NN,0),
										@sTotalRolling_Cash = ISNULL(@sTotalRolling_Cash,0) + ISNULL(wRolling_Cash,0)
									FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sLoopStart; 
							END 

							/*
								本金 = 所有wIsCapital = 'Y'的轉碼數
								WinLoss = 前一條的枱面數 + 庄 + 閒 + 庄對 + 閒對 + 和 - OUT + IN - 本金
							*/
							SELECT @sWinLoss_NN = ISNULL(@sPreTableAmt_NN,0) + ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
													ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) - ISNULL(@sTotalRolling_NN,0), 
										@sWinLoss_Cash =ISNULL(@sPreTableAmt_Cash,0) + ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
													ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) -ISNULL(@sTotalRolling_Cash,0) 
									FROM  #sDataSet_SetCustWinLossDtlReading WHERE wRowNum = @sLoopStart; 
						END ELSE
						BEGIN
							SET @sTableAmt_NN = 0
							SET @sTableAmt_Cash = 0
							SET @sWinLoss_NN = 0
							SET @sWinLoss_Cash = 0
						END

						--先插入wTableAmt_NN,wTableAmt_Cash,wWinLoss_NN,wWinLoss_Cash都為0的數據
						EXEC RollsMary.spa.GetRowID_Offline @pMainCompNo, @sThisTableName,
                            @sRowID OUTPUT

						UPDATE #sDataSet_SetCustWinLossDtlReading SET RowID = @sRowID WHERE wRowNum = @sLoopStart 

                        INSERT  INTO RollsMary.[dbo].[eCustWinLossReading]
                            ( RowID, wCustWinLossTranRID, wSeqNo, wCurDateTime, wTableCodeIn, wBanker_NN, wBanker_Cash, 
								wPlayer_NN, wPlayer_Cash, wBankerPair_NN, wBankerPair_Cash, wPlayerPair_NN, wPlayerPair_Cash, 
								wTie_NN, wTie_Cash, wIn_NN, wIn_Cash, wOut_NN, wOut_Cash, wTableAmt_NN, wTableAmt_Cash, 
								wWinLoss_NN, wWinLoss_Cash, wRolling_NN, wRolling_Cash, wIsCapital, wCustWinLossRemarkRID, 
								wUpdBy, wUpdDt, wCustWinLossRemarkVoidRID, wFortuneNum, wAmtType, wStatus
					        )
                        SELECT
	            			-- Can use dbo.fnGetAllFieldNameInTable('eCustWinLossDtlReading','','N','N','N','') to get below string
							RowID, wCustWinLossTranRID, ISNULL(@sPreSeqNo,0) + 1, ISNULL(wCurDateTime,GETDATE()), ISNULL(@sTableCodeIn,0),
							wBanker_NN, wBanker_Cash, wPlayer_NN, wPlayer_Cash, wBankerPair_NN, wBankerPair_Cash, wPlayerPair_NN, 
							wPlayerPair_Cash, wTie_NN, wTie_Cash, wIn_NN, wIn_Cash, wOut_NN, wOut_Cash, @sTableAmt_NN , @sTableAmt_Cash, 
							@sWinLoss_NN, @sWinLoss_Cash, wRolling_NN, wRolling_Cash, wIsCapital, wCustWinLossRemarkRID, wUpdBy, GETDATE(),
							wCustWinLossRemarkVoidRID, ISNULL(wFortuneNum,0), ISNULL(wAmtType,''), ISNULL(wStatus,'A')
						FROM
							#sDataSet_SetCustWinLossDtlReading
						WHERE   wRowNum = @sLoopStart
                    END
                ELSE
                    IF ( SELECT RecordState
                            FROM   #sDataSet_SetCustWinLossDtlReading
                            WHERE  wRowNum = @sLoopStart
                        ) = 'U'
                        BEGIN
							UPDATE 
								ct
							SET
								-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','Y','tmp') to get below string
								wTableCodeIn = tmp.wTableCodeIn, 
								wBanker_NN = tmp.wBanker_NN, 
								wBanker_Cash = tmp.wBanker_Cash, 
								wPlayer_NN = tmp.wPlayer_NN, 
								wPlayer_Cash = tmp.wPlayer_Cash, 
								wBankerPair_NN = tmp.wBankerPair_NN, 
								wBankerPair_Cash = tmp.wBankerPair_Cash, 
								wPlayerPair_NN = tmp.wPlayerPair_NN, 
								wPlayerPair_Cash = tmp.wPlayerPair_Cash, 
								wTie_NN = tmp.wTie_NN, 
								wTie_Cash = tmp.wTie_Cash, 
								wIn_NN = tmp.wIn_NN, 
								wIn_Cash = tmp.wIn_Cash, 
								wOut_NN = tmp.wOut_NN, 
								wOut_Cash = tmp.wOut_Cash, 
								wTableAmt_NN = tmp.wTableAmt_NN, 
								wTableAmt_Cash = tmp.wTableAmt_Cash, 
								wWinLoss_NN = tmp.wWinLoss_NN, 
								wWinLoss_Cash = tmp.wWinLoss_Cash, 
								wRolling_NN = tmp.wRolling_NN, 
								wRolling_Cash = tmp.wRolling_Cash, 
								wIsCapital = tmp.wIsCapital,
								wCustWinLossRemarkVoidRID = tmp.wCustWinLossRemarkVoidRID,
								wFortuneNum = tmp.wFortuneNum,
								wUpdBy = tmp.wUpdBy, 
								wUpdDt = @sNow,
								wAmtType = tmp.wAmtType,
								wStatus = tmp.wStatus
							FROM
								RollsMary.[dbo].[eCustWinLossReading]  ct 
							INNER JOIN
								#sDataSet_SetCustWinLossDtlReading tmp ON tmp.wRowNum = @sLoopStart
                                                            AND ct.RowID = tmp.RowID
                        END
                    ELSE
                        IF ( SELECT RecordState
                                FROM   #sDataSet_SetCustWinLossDtlReading
                                WHERE  wRowNum = @sLoopStart
                            ) = 'D'
                            BEGIN
                                UPDATE ecwlr
								SET ecwlr.wStatus = 'D', ecwlr.wUpdBy = tmp.wUpdBy, ecwlr.wUpdDt = GETDATE()
                                FROM    RollsMary.[dbo].[eCustWinLossReading] ecwlr
                                        INNER JOIN #sDataSet_SetCustWinLossDtlReading tmp ON tmp.wRowNum = @sLoopStart
                                                            AND ecwlr.RowID = tmp.RowID
                            END						
                SET @sLoopStart = @sLoopStart + 1
            END

		--如果存在刪除數據的情況，就需要從刪除最小的wSeqNo重新開始算wTableAmt_NN,wTableAmt_Cash,wWinLoss_NN,wWinLoss_Cash
        IF(SELECT COUNT(*) FROM #sDataSet_SetCustWinLossDtlReading WHERE RecordState = 'D') > 0 BEGIN	
			--找出所有的wCustWinLossTranRID
			INSERT INTO @sCustWinLossTranRIDTable
					( 
						wRowNum, 
						wCustWinLossTranRID
						)
			SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wCustWinLossTranRID), wCustWinLossTranRID
			FROM #sDataSet_SetCustWinLossDtlReading
			GROUP BY wCustWinLossTranRID

			SET @sRuningIndex = 1
			SELECT @sRecCount = COUNT(*) FROM @sCustWinLossTranRIDTable
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT TOP 1 @sMinRowID = RowID
				FROM RollsMary.[dbo].[eCustWinLossReading] cwlr
				INNER JOIN @sCustWinLossTranRIDTable cwltr ON cwltr.wRowNum = @sRuningIndex AND cwlr.wCustWinLossTranRID = cwltr.wCustWinLossTranRID
				WHERE cwlr.wStatus = 'A'
				ORDER BY cwlr.wSeqNo,cwlr.wUpdDt 

				SELECT @sMinDelSeqNo = MIN(wSeqNo)
				FROM #sDataSet_SetCustWinLossDtlReading cwldr
				INNER JOIN @sCustWinLossTranRIDTable cwltr ON cwltr.wRowNum = @sRuningIndex AND cwldr.wCustWinLossTranRID = cwltr.wCustWinLossTranRID
				WHERE cwldr.RecordState = 'D'

				--先清空臨時表的數據
				DELETE FROM @sCustWinLossReading

				--找出wStatus = 'A' and wSeqNo > @sMinDelSeqNo數據
				INSERT INTO @sCustWinLossReading(wRowNum,RowID,wCustWinLossTranRID)
				SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY cwlr.wCustWinLossTranRID, cwlr.wSeqNo, cwlr.wUpdDt), cwlr.RowID,
						cwlr.wCustWinLossTranRID
				FROM RollsMary.[dbo].[eCustWinLossReading] cwlr
				INNER JOIN @sCustWinLossTranRIDTable cwltr ON cwltr.wRowNum = @sRuningIndex AND cwlr.wCustWinLossTranRID = cwltr.wCustWinLossTranRID
				WHERE cwlr.wStatus = 'A' AND cwlr.wSeqNo > @sMinDelSeqNo

				SET @sLoopStart = 1
				WHILE ( @sLoopStart <= (SELECT COUNT(*) FROM @sCustWinLossReading)) BEGIN

					--從XML取得關鍵Field(wCustWinLossTranRID,wRolling,wIsAddCapital)
					SELECT @sRowID = ecwlr.RowID, @sCustWinLossTranRID = ecwlr.wCustWinLossTranRID, @sRolling = ecwlr.wRolling_NN,
							@sIsAddCapital = ecwlr.wIsCapital, @sCurSeqNo = ecwlr.wSeqNo
					FROM RollsMary.[dbo].[eCustWinLossReading] ecwlr
					INNER JOIN @sCustWinLossReading cwlr ON cwlr.RowID = ecwlr.RowID
					WHERE cwlr.wRowNum = @sLoopStart;

					--前一條的枱面數
					IF @sMinRowID <> @sRowID BEGIN
						SELECT TOP 1 @sPreTableAmt_NN  = ecwlr.wTableAmt_NN, 
										@sPreTableAmt_Cash = ecwlr.wTableAmt_Cash 
							FROM RollsMary.[dbo].[eCustWinLossReading] ecwlr
							WHERE ecwlr.wCustWinLossTranRID = @sCustWinLossTranRID AND
									ecwlr.wStatus = 'A' AND
									ecwlr.wSeqNo < @sCurSeqNo
							ORDER BY ecwlr.wSeqNo DESC, ecwlr.wUpdDt DESC
					END ELSE 
					BEGIN
						SET @sPreTableAmt_NN = @sRolling;
						SET @sPreTableAmt_Cash = 0;
					END
					
					--枱面數（泥） = 前一條的枱面數(泥) + 庄(泥) + 閒(泥) + 庄對(泥) + 閒對(泥) + 和(泥) - OUT(泥) + IN(泥) + Rolling
					--枱面數（現金,wIsCapital = 'Y'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金)  
					--枱面數（現金,wIsCapital = 'N'時） = 前一條的枱面數(現金) + 庄(現金) + 閒(現金) + 庄對(現金) + 閒對(現金) + 和(現金) - OUT(現金) + IN(現金) - Rolling
					SELECT @sTableAmt_NN = CASE WHEN @sMinRowID = @sRowID THEN 0 ELSE ISNULL(@sPreTableAmt_NN,0) END + 
											ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
											ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) + ISNULL(@sRolling,0),
							@sTableAmt_Cash = CASE WHEN @sMinRowID = @sRowID THEN 0 ELSE ISNULL(@sPreTableAmt_Cash,0) END + 
												ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
												ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) - (CASE WHEN @sIsAddCapital = 'Y' THEN 0 ELSE ISNULL(@sRolling,0) END)
						FROM  RollsMary.[dbo].[eCustWinLossReading] WHERE RowID = @sRowID; 

					--SUM全部wIsCapital = 'Y'的wRolling（泥）
					--SUM全部wIsCapital = 'Y'的wRolling（現金）
					SELECT @sTotalRolling_NN = SUM(ISNULL(wRolling_NN,0)), 
							@sTotalRolling_Cash = SUM(ISNULL(wRolling_Cash,0)) 
						FROM  RollsMary.[dbo].[eCustWinLossReading]
		                WHERE wCustWinLossTranRID = @sCustWinLossTranRID AND 
								wIsCapital = 'Y' AND
								wStatus = 'A' AND
								wSeqNo < @sCurSeqNo

					--還要加本次未寫入的
					IF @sIsAddCapital = 'Y'
					BEGIN
						SELECT @sTotalRolling_NN =  ISNULL(@sTotalRolling_NN,0) + ISNULL(wRolling_NN,0),
								@sTotalRolling_Cash = ISNULL(@sTotalRolling_Cash,0) + ISNULL(wRolling_Cash,0)
							FROM  RollsMary.[dbo].[eCustWinLossReading] WHERE RowID = @sRowID; 
					END 

					/*
						本金 = 所有wIsCapital = 'Y'的轉碼數
						WinLoss = 前一條的枱面數 + 庄 + 閒 + 庄對 + 閒對 + 和 - OUT + IN - 本金
					*/
					SELECT @sWinLoss_NN = ISNULL(@sPreTableAmt_NN,0) + ISNULL(wBanker_NN,0) + ISNULL(wPlayer_NN,0) + ISNULL(wBankerPair_NN,0) + ISNULL(wPlayerPair_NN,0) + 
											ISNULL(wTie_NN,0) - ISNULL(wOut_NN,0) + ISNULL(wIn_NN,0) - ISNULL(@sTotalRolling_NN,0), 
								@sWinLoss_Cash =ISNULL(@sPreTableAmt_Cash,0) + ISNULL(wBanker_Cash,0) + ISNULL(wPlayer_Cash,0) + ISNULL(wBankerPair_Cash,0) + ISNULL(wPlayerPair_Cash,0) + 
											ISNULL(wTie_Cash,0) - ISNULL(wOut_Cash,0) + ISNULL(wIn_NN,0) -ISNULL(@sTotalRolling_Cash,0) 
							FROM RollsMary.[dbo].[eCustWinLossReading] WHERE RowID = @sRowID; 

					--獲取經手人
					SELECT TOP 1 @sUpdBy = wUpdBy
					FROM #sDataSet_SetCustWinLossDtlReading
					WHERE wCustWinLossTranRID = @sCustWinLossTranRID

					--Update table eCustWinLossReading 的 wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash
					UPDATE cwlr
					SET cwlr.wTableAmt_NN = @sTableAmt_NN, cwlr.wTableAmt_Cash = @sTableAmt_Cash,
						cwlr.wWinLoss_NN = @sWinLoss_NN, cwlr.wWinLoss_Cash = @sWinLoss_Cash,
						cwlr.wUpdBy = @sUpdBy, cwlr.wUpdDt = GETDATE()
					FROM RollsMary.[dbo].[eCustWinLossReading] cwlr
					WHERE cwlr.RowID = @sRowID;

					SET @sLoopStart = @sLoopStart + 1
				END
                
				SET @sRuningIndex = @sRuningIndex + 1;
			END
		END
			
		-- Return RowID affected
		IF @pRtnTable = 'Y' BEGIN
			SELECT
				@pRtnRowID = RowID
			FROM
	        	#sDataSet_SetCustWinLossDtlReading
				
			SELECT
	        	RowID = RowID
			FROM
	        	#sDataSet_SetCustWinLossDtlReading
		END
		ELSE
		BEGIN
			SELECT
				@pRtnRowID = RowID
			FROM
	        	#sDataSet_SetCustWinLossDtlReading
		END
	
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	    -- Write Log
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
