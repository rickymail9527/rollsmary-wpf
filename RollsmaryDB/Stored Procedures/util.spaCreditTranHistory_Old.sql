SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spaCreditTranHistory_Old]
	/*
		No Use, 未test
	*/
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pConfirmUpdate nvarchar(1) = 'N', 
	@pAgentCodeIn nvarchar(18)

	/*
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000),
				@vNow datetime = getdate()

		EXEC	@return_value = util.[spaCreditTranHistory]
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
			
				@pConfirmUpdate = 'Y',
				@pAgentCodeIn = ''

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value

		GO
	*/


AS 

SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN


	declare @vProc nvarchar(50) = 'util.spaCreditTranHistory'
	declare @sUpdateCount INT
    declare @sCTRowNo bigint
	--DECLARE @sCaplitalHKD NUMERIC(18,4),@sCaplitalCNY NUMERIC(18,4),@sMthInterestAmt NUMERIC(18,4)
	
	CREATE TABLE #sAmt
	(
		wCompNo	 INT, 
		wOrgDate DATETIME2,
		wCurDateTime DATETIME2,
		wAgentCodeIn VARCHAR(14),
		wType CHAR(1),
		wTranType CHAR(2),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC (18,4),
		wUpdBy BIGINT
	)

	CREATE TABLE #sLoopAmt
	(
		wRowID BIGINT,
		wCompNo	 INT,
		wOrgDate DATETIME2,
		wCurDateTime DATETIME2,
		wAgentCodeIn VARCHAR(14),
		wType CHAR(1),
		wTranType CHAR(2),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC (18,4),
		wUpdBy BIGINT
		UNIQUE Clustered (wRowID)
	)
	CREATE TABLE #sLoopAgent
	(
		wRowID BIGINT,
		wAgentCodeIn VARCHAR(14)
		UNIQUE Clustered (wRowID)
	)

	DECLARE @sCapitalAmtHKD			NUMERIC(18,4),
			@sCapitalAmtCNY			NUMERIC(18,4),
			@sMthInterestAmtHKD		NUMERIC(18,4),
			@sMthInterestAmtCNY		NUMERIC(18,4),
			@sShareDateHKD			DATE,
			@sShareDateCNY			DATE,
			@sCompNo				INT,
			@sOrgDate				DATETIME2,
			@sCurDateTime			DATETIME2,
			@sAgentCodeIn			VARCHAR(14),
			@sType					CHAR(1),
			@sTranType				CHAR(2),
			@sCurrCode				VARCHAR(3),
			@sAmount				NUMERIC (18,4),
			@sUpdBy					BIGINT,
			@sUpdDt					DATETIME2,
			@sLoopAgentCount		INT,
			@sLoopAgentStart		INT,
			@sLoopAmtCount			INT,
			@sLoopAmtStart			INT

	 INSERT INTO #sAmt
	 SELECT wCompNo,wOrgDate ,wCurDateTime ,wAgentCodeIn ,	wType,wTranType ,wCurrCode ,wAmount,wUpdBy
	 FROM dbo.eCapitalTran 
	 WHERE 
		(wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') 
	
	AND 
		(wType = 'M')
	AND 
		(wCurrCode = 'HKD' OR wCurrCode = 'CNY')

	 INSERT INTO #sAmt
	 SELECT wCompNo,wOrgDate ,wCurDateTime ,wAgentCodeIn ,	wType,wTranType ,wCurrCode ,wAmount,wUpdBy
	 FROM dbo.eCapitalTran 
	 WHERE 
		(wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') 
	
	AND 
		(wType = 'S' OR wType = 'C' )
	AND 
		(wCurrCode = 'HKD' OR wCurrCode = 'CNY')
	AND	
		(CONVERT(DATE,wOrgDate) <= CONVERT(DATE,dbo.fnUTC8Now()))

	--SELECT * FROM #sAmt
	INSERT INTO #sLoopAgent
	SELECT ROW_NUMBER() OVER(ORDER BY wAgentCodeIn) AS wRowID,wAgentCodeIn FROM #sAmt GROUP BY wAgentCodeIn
	
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				
			if @pConfirmUpdate = 'Y'  BEGIN
				declare @sContext_info varbinary(128)
				SET @sContext_info = cast('skipTableLog' as varbinary(128))
				SET Context_info @sContext_info		


				SELECT @sLoopAgentCount = COUNT(*) FROM #sLoopAgent
				SET @sLoopAgentStart = 1
				
				WHILE @sLoopAgentStart <= @sLoopAgentCount 
				BEGIN
					
					SELECT @sAgentCodeIn = wAgentCodeIn FROM #sLoopAgent WHERE wRowID = @sLoopAgentStart
					
						UPDATE dbo.eCreditTran SET 	
							wCapitalAmt = 0,
							wCapitalAmtDiff = 0,
							wForeignCapitalAmt = 0,
							wForeignCapitalAmtDiff = 0,
							wMthInterestAmt = 0,
							wMthInterestAmtDiff = 0,
							wShareDate = NULL
						WHERE wAgentCodeIn = @sAgentCodeIn
						

						;WITH cte AS 
						(SELECT ROW_NUMBER() OVER (PARTITION BY wCurrCode, wCurDateTime 
                                       ORDER BY ( SELECT 0)) RN
							FROM   eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn)
						DELETE FROM cte
						WHERE  RN > 1

						TRUNCATE TABLE #sLoopAmt
						INSERT INTO #sLoopAmt
						        ( wRowID ,
								  wCompNo,
						          wOrgDate ,
						          wCurDateTime ,
						          wAgentCodeIn ,
						          wType ,
						          wTranType ,
						          wCurrCode ,
						          wAmount,
								  wUpdBy
						        )
						SELECT ROW_NUMBER() OVER(ORDER BY CASE WHEN wType = 'M' THEN wCurDateTime ELSE wOrgDate END ) AS wRowID,* FROM #sAmt WHERE wAgentCodeIn = @sAgentCodeIn
						
						SET @sCapitalAmtHKD = 0
						SET @sCapitalAmtCNY = 0
						SET @sMthInterestAmtHKD = 0
						SET @sMthInterestAmtCNY = 0
						SET @sShareDateHKD		= NULL 
						SET	@sShareDateCNY		= NULL
						SELECT @sLoopAmtCount = COUNT(*) FROM #sLoopAmt
						SET @sLoopAmtStart = 1
						WHILE @sLoopAmtStart <= @sLoopAmtCount 
						BEGIN
							
							SELECT
									@sCompNo = wCompNo,
									@sOrgDate = wOrgDate,
									@sCurDateTime = wCurDateTime,
									@sType	= wType,
									@sTranType	= wTranType,
									@sCurrCode	= wCurrCode,
									@sAmount	= wAmount * CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END ,
									@sUpdBy		= wUpdBy,
									@sUpdDt		= CASE WHEN wType = 'M' THEN wCurDateTime ELSE wOrgDate END 
							FROM #sLoopAmt WHERE wRowID = @sLoopAmtStart

						

							IF @sType  = 'M' BEGIN
								IF @sCurrCode = 'CNY' BEGIN
									SET @sMthInterestAmtCNY = @sMthInterestAmtCNY + @sAmount
								END 
								ELSE BEGIN
									SET @sMthInterestAmtHKD = @sMthInterestAmtHKD + @sAmount
								END 
							
							END

							IF @sType  = 'S' BEGIN
								IF @sCapitalAmtHKD = 0 BEGIN
									SET @sShareDateHKD = 
										CASE WHEN  DATEPART(DAY,@sUpdDt) <= 2 THEN	
											@sUpdDt 
										ELSE 
										CAST(YEAR(DATEADD(MONTH,1,@sUpdDt)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sUpdDt)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' 
										END
								END
								SET @sCapitalAmtHKD = @sCapitalAmtHKD + @sAmount
								IF @sCapitalAmtHKD = 0 BEGIN
									SET @sShareDateHKD = NULL
								END
							END

							IF @sType  = 'C' BEGIN
								IF @sCapitalAmtCNY = 0 BEGIN
									SET @sShareDateCNY = 
										CASE WHEN  DATEPART(DAY,@sUpdDt) <= 2 THEN 
											@sUpdDt 
										ELSE 
											CAST(YEAR(DATEADD(MONTH,1,@sUpdDt)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sUpdDt)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' 
										END
								END
								SET @sCapitalAmtCNY = @sCapitalAmtCNY + @sAmount
								IF @sCapitalAmtCNY = 0 BEGIN
									SET @sShareDateCNY = NULL
								END
							END

							IF @sType  = 'M' BEGIN
								IF @sCurrCode = 'CNY' BEGIN
									UPDATE dbo.eCreditTran SET	wMthInterestAmt = @sMthInterestAmtCNY,
																wCapitalAmt =CASE WHEN @sCurrCode = 'HKD' THEN  @sCapitalAmtHKD ELSE 0 END,
																wForeignCapitalAmt = CASE WHEN @sCurrCode  = 'CNY' THEN  @sCapitalAmtCNY ELSE 0 END,
																wShareDate = @sShareDateCNY 
												WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime >= @sUpdDt
								END 
								ELSE BEGIN
									UPDATE dbo.eCreditTran SET	wMthInterestAmt = @sMthInterestAmtHKD,
																wCapitalAmt = CASE WHEN @sCurrCode = 'HKD' THEN  @sCapitalAmtHKD ELSE 0 END,
																wForeignCapitalAmt = CASE WHEN @sCurrCode  = 'CNY' THEN  @sCapitalAmtCNY ELSE 0 END,
																wShareDate = @sShareDateHKD 
												WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime >= @sUpdDt
								END 
							
							END
							
							IF @sType  = 'S' BEGIN
									UPDATE dbo.eCreditTran SET	wCapitalAmt = CASE WHEN @sCurrCode = 'HKD' THEN  @sCapitalAmtHKD ELSE 0 END,
																wMthInterestAmt = @sMthInterestAmtHKD,wForeignCapitalAmt = CASE WHEN @sCurrCode  = 'CNY' THEN  @sCapitalAmtCNY ELSE 0 END,
																wShareDate = @sShareDateHKD 
												WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime >= @sUpdDt
							END
							
							IF @sType  = 'C' BEGIN
									UPDATE dbo.eCreditTran SET	wCapitalAmt = CASE WHEN @sCurrCode = 'HKD' THEN  @sCapitalAmtHKD ELSE 0 END,
																wMthInterestAmt = @sMthInterestAmtCNY,wForeignCapitalAmt = CASE WHEN @sCurrCode  = 'CNY' THEN  @sCapitalAmtCNY ELSE 0 END,
																wShareDate = @sShareDateCNY 
												WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime >= @sUpdDt
							END
							
								DELETE dbo.eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime = @sUpdDt						
								SET @sAmount = @sAmount * CASE WHEN @sTranType = 'CS' THEN 1 ELSE -1 END


								IF (SELECT COUNT(*) FROM dbo.eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode ) = 0 BEGIN
									EXEC spa.GetRowId @sCompNo, 'eCreditTran', @sCTRowNo output 
							
									INSERT INTO dbo.eCreditTran
									( RowID ,
									  wCompNo ,
									  wCageCodeIn ,
									  wCurDateTime ,
									  wAgentCodeIn ,
									  wType ,
									  wCreditDay ,
									  wCreditAmt ,
									  wCapitalAmt ,
									  wMthInterestAmt ,
									  wPercent ,
									  wGuarantorCodeIn ,
									  wCreateDate ,
									  wRemark ,
									  wUpdBy ,
									  wUpdDt ,
									  wCreditCapitalAmt ,
									  wStatus ,
									  wURemark ,
									  wMasterCasinoCreditAmt ,
									  wCashLoanAmt ,
									  wCreditAmtYellow ,
									  wCreditAmtForeign ,
									  wCreditYellow_Type ,
									  wCreditForeign_Type ,
									  wCreditAmtDiff ,
									  wCapitalAmtDiff ,
									  wMthInterestAmtDiff ,
									  wCreditCapitalAmtDiff ,
									  wMasterCasinoCreditAmtDiff ,
									  wCashLoanAmtDiff ,
									  wCreditAmtYellowDiff ,
									  wCreditAmtForeignDiff ,
									  wURemarkDiff ,
									  wCreditYellow_TypeDiff ,
									  wCreditForeign_TypeDiff ,
									  wIOUContractNo ,
									  wAuthBy ,
									  wLocationGrp ,
									  wCurrCode ,
									  wExpiryDateTime ,
									  wForeignCapitalAmt ,
									  wForeignCapitalAmtDiff ,
									  wFxRate,
									  wCreditExpiryDate,
									  wShareDate
									)
				
									SELECT  @sCTRowNo,@sCompNo,CAST(@sCompNo AS VARCHAR(2)) + '00000001', @sUpdDt, @sAgentCodeIn, ISNULL(ec.wType,'LONGTERM') ,
										  ISNULL(ec.wCreditDay,15) ,
										  ISNULL(ec.wCreditAmt,0) ,
										  CASE WHEN @sType = 'S'  THEN @sCapitalAmtHKD ELSE 0 END ,
										  CASE WHEN @sType = 'M'  THEN CASE WHEN wCurrCode = 'HKD' THEN @sMthInterestAmtHKD ELSE @sMthInterestAmtCNY END  ELSE 0 END   ,
										  ISNULL(ec.wPercent,0) ,
										  ISNULL(ec.wGuarantorCodeIn,ma.wUpLvlAgentCodeIn) ,
										  ISNULL(ec.wCreateDate,CONVERT(DATE,@sUpdDt)) ,
										  ISNULL(ec.wRemark,'')  + '(ADJ)' ,
										  @sUpdBy ,
										  @sUpdDt ,
										  ISNULL(ec.wCreditCapitalAmt,0) ,
										  'O' ,
										  ISNULL(ec.wURemark,'') ,
										  ISNULL(ec.wMasterCasinoCreditAmt,0) ,
										  ISNULL(ec.wCashLoanAmt,0) ,
										  ISNULL(ec.wCreditAmtYellow,0) ,
										  ISNULL(ec.wCreditAmtForeign,0) ,
										  ISNULL(ec.wCreditYellow_Type ,''),
										  ISNULL(ec.wCreditForeign_Type,'') ,
										  ISNULL(ec.wCreditAmtDiff,0) ,
										  CASE WHEN @sType = 'S'  THEN @sAmount  ELSE 0 END   ,
										  CASE WHEN @sType = 'M'  THEN @sAmount  ELSE 0 END   ,
										  ISNULL(ec.wCreditCapitalAmtDiff,0) ,
										  ISNULL(ec.wMasterCasinoCreditAmtDiff,0) ,
										  ISNULL(ec.wCashLoanAmtDiff,0) ,
										  ISNULL(ec.wCreditAmtYellowDiff ,0),
										  ISNULL(ec.wCreditAmtForeignDiff,0) ,
										  ec.wURemarkDiff ,
										  ec.wCreditYellow_TypeDiff ,
										  ec.wCreditForeign_TypeDiff ,
										  ec.wIOUContractNo ,
										  ec.wAuthBy ,
										  ISNULL(ec.wLocationGrp,'mac01') ,
										  @sCurrCode,
										  ec.wExpiryDateTime ,
										  CASE WHEN @sType = 'C'  THEN @sCapitalAmtCNY  ELSE 0 END   ,
										  CASE WHEN @sType = 'C'  THEN @sAmount  ELSE 0 END   ,
										  ec.wFxRate,
										  ec.wCreditExpiryDate,
										  CASE WHEN @sCurrCode = 'HKD' THEN @sShareDateHKD ELSE @sShareDateCNY END 
									from dbo.mAgent ma 
									LEFT JOIN dbo.eCreditTran ec ON ma.wAgentCodeIn = ec.wAgentCodeIn
									WHERE ma.wType = 'AGENT' AND ma.wAgentCodeIn = @sAgentCodeIn
								--update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy

							END 
							ELSE BEGIN								

								UPDATE dbo.eCreditTran SET wStatus = 'C' WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime <= @sUpdDt
							
								EXEC spa.GetRowId @sCompNo, 'eCreditTran', @sCTRowNo output
							
							
								INSERT TOP (1) into dbo.eCreditTran
										( RowID ,
										  wCompNo ,
										  wCageCodeIn ,
										  wCurDateTime ,
										  wAgentCodeIn ,
										  wType ,
										  wCreditDay ,
										  wCreditAmt ,
										  wCapitalAmt ,
										  wMthInterestAmt ,
										  wPercent ,
										  wGuarantorCodeIn ,
										  wCreateDate ,
										  wRemark ,
										  wUpdBy ,
										  wUpdDt ,
										  wCreditCapitalAmt ,
										  wStatus ,
										  wURemark ,
										  wMasterCasinoCreditAmt ,
										  wCashLoanAmt ,
										  wCreditAmtYellow ,
										  wCreditAmtForeign ,
										  wCreditYellow_Type ,
										  wCreditForeign_Type ,
										  wCreditAmtDiff ,
										  wCapitalAmtDiff ,
										  wMthInterestAmtDiff ,
										  wCreditCapitalAmtDiff ,
										  wMasterCasinoCreditAmtDiff ,
										  wCashLoanAmtDiff ,
										  wCreditAmtYellowDiff ,
										  wCreditAmtForeignDiff ,
										  wURemarkDiff ,
										  wCreditYellow_TypeDiff ,
										  wCreditForeign_TypeDiff ,
										  wIOUContractNo ,
										  wAuthBy ,
										  wLocationGrp ,
										  wCurrCode ,
										  wExpiryDateTime ,
										  wForeignCapitalAmt ,
										  wForeignCapitalAmtDiff ,
										  wFxRate,
										  wCreditExpiryDate,
										  wShareDate
										)
				
								SELECT  @sCTRowNo,@sCompNo,CAST(@sCompNo AS VARCHAR(2)) + '00000001', @sUpdDt, @sAgentCodeIn, ISNULL(ec.wType,'LONGTERM') ,
											ISNULL(ec.wCreditDay,15) ,
											ISNULL(ec.wCreditAmt,0) ,
											@sCapitalAmtHKD ,
											CASE WHEN wCurrCode = 'HKD' THEN @sMthInterestAmtHKD ELSE @sMthInterestAmtCNY END,
											ISNULL(ec.wPercent,0) ,
											ISNULL(ec.wGuarantorCodeIn,ma.wUpLvlAgentCodeIn) ,
											ISNULL(ec.wCreateDate,CONVERT(DATE,@sUpdDt)) ,
											ISNULL(ec.wRemark,'')  + '(ADJ)' ,
											@sUpdBy ,
											@sUpdDt ,
											ISNULL(ec.wCreditCapitalAmt,0) ,
											'C' ,
											ISNULL(ec.wURemark,'') ,
											ISNULL(ec.wMasterCasinoCreditAmt,0) ,
											ISNULL(ec.wCashLoanAmt,0) ,
											ISNULL(ec.wCreditAmtYellow,0) ,
											ISNULL(ec.wCreditAmtForeign,0) ,
											ISNULL(ec.wCreditYellow_Type ,''),
											ISNULL(ec.wCreditForeign_Type,'') ,
											ISNULL(ec.wCreditAmtDiff,0) ,
											CASE WHEN @sType = 'S'  THEN @sAmount  ELSE wCapitalAmtDiff END   ,
											CASE WHEN @sType = 'M'  THEN @sAmount  ELSE wMthInterestAmtDiff END   ,
											ISNULL(ec.wCreditCapitalAmtDiff,0) ,
											ISNULL(ec.wMasterCasinoCreditAmtDiff,0) ,
											ISNULL(ec.wCashLoanAmtDiff,0) ,
											ISNULL(ec.wCreditAmtYellowDiff ,0),
											ISNULL(ec.wCreditAmtForeignDiff,0) ,
											ec.wURemarkDiff ,
											ec.wCreditYellow_TypeDiff ,
											ec.wCreditForeign_TypeDiff ,
											ec.wIOUContractNo ,
											ec.wAuthBy ,
											ISNULL(ec.wLocationGrp,'mac01') ,
											@sCurrCode,
											ec.wExpiryDateTime ,
											@sCapitalAmtCNY  ,
											CASE WHEN @sType = 'C'  THEN @sAmount  ELSE wForeignCapitalAmtDiff END   ,
											ec.wFxRate,
											ec.wCreditExpiryDate,
											CASE WHEN @sCurrCode = 'HKD' THEN @sShareDateHKD ELSE @sShareDateCNY END 
									from dbo.mAgent ma 
									INNER JOIN dbo.eCreditTran ec ON ma.wAgentCodeIn = ec.wAgentCodeIn AND wCurrCode  = @sCurrCode
									WHERE ma.wType = 'AGENT' AND ma.wAgentCodeIn = @sAgentCodeIn AND wCurDateTime <= @sUpdDt
									ORDER BY wCurDateTime DESC 
								
									IF (SELECT COUNT(*) FROM eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime > @sUpdDt  ) = 0 BEGIN 

										UPDATE dbo.eCreditTran SET wStatus = 'O' WHERE RowID = @sCTRowNo
									END 
							--update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy

							END
							
							SET @sLoopAmtStart = @sLoopAmtStart + 1
						END 

						SET @sLoopAgentStart = @sLoopAgentStart + 1
				END 			
			
			end
			 set @pRtnCode = 0
			SET @pErrMessage = 'OK'
		COMMIT


		END TRY
		BEGIN CATCH			
			ROLLBACK
			
			set @pRtnCode = -1
			SET @pErrMessage = ERROR_MESSAGE()
			RETURN -1
		END CATCH			
		
	--end -- end of interest generation process

	
	
	IF OBJECT_ID('tempdb..#sAmt') IS NOT NULL
		DROP TABLE #sAmt
	IF OBJECT_ID('tempdb..#sLoopAmt') IS NOT NULL
		DROP TABLE #sLoopAmt
	IF OBJECT_ID('tempdb..#sLoopAgent') IS NOT NULL
		DROP TABLE #sLoopAgent

END




GO
