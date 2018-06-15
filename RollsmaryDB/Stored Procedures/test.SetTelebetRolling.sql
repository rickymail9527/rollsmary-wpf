SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetTelebetRolling] (
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64),
	@pSessionID BIGINT,
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	/*
	EXEC [test].[SetTelebetRolling] 
		@pMainCompNo = 10, -- int
		@pMainCageCodeIn = '1000000001', -- varchar(14)
		@pMainCounter = '1', -- varchar(2)
		@pNonceToken = '', -- varchar(64)
		@pSessionID = 25828, -- bigint
		@pUpdBy = 1000000001, -- bigint
		@pErrCode = 0, -- int
		@pErrMsg = N'' -- nvarchar(200)
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

				DECLARE @sTotCnt INT = 0, @sCurCnt INT = 0
				DECLARE @sCurrCode VARCHAR(3), @sRatio NUMERIC(18, 4)
				DECLARE @sCompNo int, @sCageCodeIn VARCHAR(14)
				DECLARE @sCurDateTime DATETIME2 = dbo.fnUTC8Now()
				DECLARE @sYearMth VARCHAR(6) 
				DECLARE @sAgentCodeIn VARCHAR(14)

				DECLARE 
				@sCommRate_C  NUMERIC(18, 4),
				@sCommRate_S  NUMERIC(18, 4),
				@sCommRate_I  NUMERIC(18, 4),
				@sCommRate_CI NUMERIC(18, 4),
				@sCommRate_MI NUMERIC(18, 4)

				DECLARE 
				@sRatio_C  NUMERIC(18, 4),
				@sRatio_S  NUMERIC(18, 4),
				@sRatio_I  NUMERIC(18, 4),
				@sRatio_CI NUMERIC(18, 4),
				@sRatio_MI NUMERIC(18, 4)

				DECLARE 
				@sRolling  NUMERIC(18, 4),
				@sRolling_C  NUMERIC(18, 4),
				@sRolling_S  NUMERIC(18, 4),
				@sRolling_I  NUMERIC(18, 4),
				@sRolling_CI NUMERIC(18, 4),
				@sRolling_MI NUMERIC(18, 4)

				DECLARE @sTempTable TABLE (
					RowNum BIGINT,
					RowID BIGINT,
					wCompNo INT,
					wCageCodeIn VARCHAR(14),
					wSessionID BIGINT,
					wRolling NUMERIC(18, 4),
					wRatio_C NUMERIC(18, 4),
					wRatio_S NUMERIC(18, 4),
					wRatio_I NUMERIC(18, 4),
					wRatio_CI NUMERIC(18, 4),
					wRatio_MI NUMERIC(18, 4),
					wRolling_C NUMERIC(18, 4),
					wRolling_S NUMERIC(18, 4),
					wRolling_I NUMERIC(18, 4),
					wRolling_CI NUMERIC(18, 4),
					wRolling_MI NUMERIC(18, 4),
					wCommission NUMERIC(18, 4)
				)
				
				DECLARE @sRtnTable TABLE (
					wCompNo INT ,
					wCageCodeIn VARCHAR(14) ,
					wCurDateTime DATETIME2(7) ,
					wType VARCHAR(20) ,
					wSessionID BIGINT ,
					wYearMth VARCHAR(6) ,
					wAgentCodeIn VARCHAR(14) ,
					wSettleCurrCode VARCHAR(3) ,
					wRollTypeCode VARCHAR(10) ,
					wRollingAmt NUMERIC(18, 4) ,
					wCommRate NUMERIC(18, 4) ,
					wDrinkRate NUMERIC(18, 4) ,
					wSettleCommission NUMERIC(18, 4) ,
					wSettleDrink NUMERIC(18, 4) ,
					wSettleInstantTranNo VARCHAR(20)
				)

				SELECT @sTotCnt = COUNT(1),
					@sCurrCode = MAX(ett.wCurrCode),
					@sRatio = MAX(ett.wRatio),
					@sAgentCodeIn = MAX(ett.wAgentCodeIn)
				FROM dbo.eTelebetTranCheckOut ettieb
				INNER JOIN dbo.eTelebetTran ett
					ON ett.wSessionID = ettieb.wSessionID
				WHERE ettieb.wSessionID = @pSessionID

				INSERT INTO @sTempTable
						( RowNum ,
						  RowID ,
						  wCompNo ,
						  wCageCodeIn ,
						  wRolling ,
						  wRatio_C ,
						  wRatio_S ,
						  wRatio_I ,
						  wRatio_CI ,
						  wRatio_MI ,
						  wRolling_C ,
						  wRolling_S ,
						  wRolling_I ,
						  wRolling_CI ,
						  wRolling_MI ,
						  wCommission,
						  wSessionID
						)
				SELECT ROW_NUMBER() OVER (ORDER BY RowID),
					ettieb.RowID,
					ettieb.wCompNo,
					ettieb.wCageCodeIn,
					ettieb.wRolling,
					(ettieb.wCapital_C / ettieb.wCapital),
					(ettieb.wCapital_S / ettieb.wCapital),
					(ettieb.wCapital_I / ettieb.wCapital),
					(ettieb.wCapital_CI / ettieb.wCapital),
					(ettieb.wCapital_MI / ettieb.wCapital),
					ROUND(ettieb.wRolling * (ettieb.wCapital_C / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_S / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_I / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_CI / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_MI / ettieb.wCapital), -4),
					0,
					@pSessionID
				FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wSessionID = @pSessionID
	
				WHILE (@sCurCnt < @sTotCnt)
				BEGIN
					SET @sCurCnt += 1

					SELECT @sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sRatio_C = wRatio_C,
						@sRatio_S = wRatio_S,
						@sRatio_I = wRatio_I,
						@sRatio_CI = wRatio_CI,
						@sRatio_MI = wRatio_MI,
						@sRolling = wRolling,
						@sRolling_C = wRolling_C,
						@sRolling_S = wRolling_S,
						@sRolling_I = wRolling_I,
						@sRolling_CI = wRolling_CI,
						@sRolling_MI = wRolling_MI
					FROM @sTempTable
					WHERE RowNum = @sCurCnt

					if round(@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI - @sRolling, 0) > 0 begin
						if @sRatio_C > 0.1 begin
							set @sRolling_C = @sRolling - (@sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_S > 0.1 begin
							set @sRolling_S = @sRolling - (@sRolling_C + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_I > 0.1 begin
							set @sRolling_I = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_CI > 0.1 begin
							set @sRolling_CI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_MI)
						END
						else if @sRatio_MI > 0.1 begin
							set @sRolling_MI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI)
						end
					end
					else if round(@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI - @sRolling, 0) < 0 begin
						if @sRatio_I > 0.1 begin
							set @sRolling_I = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_CI > 0.1 begin
							set @sRolling_CI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_MI)
						end
						else if @sRatio_C > 0.1 begin
							set @sRolling_C = @sRolling - (@sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_S > 0.1 begin
							set @sRolling_S = @sRolling - (@sRolling_C + @sRolling_I + @sRolling_CI + @sRolling_MI)
						END
						else if @sRatio_MI > 0.1 begin
							set @sRolling_MI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI)
						end
					END
	
					SELECT 
						@sCommRate_C = SUM(CASE WHEN (mbps.wCapitalType = 'C') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_S = SUM(CASE WHEN (mbps.wCapitalType = 'S') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_I = SUM(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_CI =SUM(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_MI =SUM(CASE WHEN (mbps.wCapitalType = 'M') THEN mbps.wCommRate / 100 ELSE 0 END)
					FROM dbo.mBPlaySet mbps
					WHERE mbps.wCompNo = @sCompNo
						AND mbps.wPlayType = 'TEL'
						AND mbps.wCurrCode = @sCurrCode
						AND mbps.wExpireDate IS NULL
						AND mbps.wAgentRatio = @sRatio
					GROUP BY mbps.wCompNo

					SET @sCommRate_C = ISNULL(@sCommRate_C, 0)
					SET @sCommRate_S  = ISNULL(@sCommRate_S , 0)
					SET @sCommRate_I  = ISNULL(@sCommRate_I , 0)
					SET @sCommRate_CI = ISNULL(@sCommRate_CI, 0)
					SET @sCommRate_MI = ISNULL(@sCommRate_MI, 0)

					SELECT TOP 1 @sYearMth = msp.wYear + msp.wMonth
					FROM dbo.eCompShift ecs
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wCompNo = ecs.wCompNo
							AND msp.wCageCodeIn = ecs.wCageCodeIn
							AND ecs.wDate BETWEEN msp.wStartDate AND msp.wEndDate
					WHERE ecs.wCompNo = @sCompNo
						AND ecs.wCageCodeIn = @sCageCodeIn
						AND ecs.wComplete = 0
		
					--SELECT @sCompNo, @sCurrCode, @sRatio, @sRolling_C, @sCommRate_C,@sRolling_S * @sCommRate_S,@sRolling_I,@sCommRate_I,@sRolling_CI, @sCommRate_CI,@sRolling_MI, @sCommRate_MI

					INSERT INTO @sRtnTable
					        ( wCompNo ,
					          wCageCodeIn ,
					          wCurDateTime ,
					          wType ,
					          wSessionID ,
					          wYearMth ,
					          wAgentCodeIn ,
					          wSettleCurrCode ,
					          wRollTypeCode ,
					          wRollingAmt ,
					          wCommRate ,
					          wDrinkRate ,
					          wSettleCommission ,
					          wSettleDrink ,
					          wSettleInstantTranNo
					        )
					VALUES  ( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_CHECKOUT' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @sYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'C' , -- wRollTypeCode - varchar(10)
					          @sRolling_C , -- wRollingAmt - numeric
					          @sCommRate_C , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_C * @sCommRate_C) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_CHECKOUT' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @sYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'S' , -- wRollTypeCode - varchar(10)
					          @sRolling_S , -- wRollingAmt - numeric
					          @sCommRate_S , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_S * @sCommRate_S) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_CHECKOUT' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @sYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'I' , -- wRollTypeCode - varchar(10)
					          @sRolling_I , -- wRollingAmt - numeric
					          @sCommRate_I , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_I * @sCommRate_I) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_CHECKOUT' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @sYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'CI' , -- wRollTypeCode - varchar(10)
					          @sRolling_CI , -- wRollingAmt - numeric
					          @sCommRate_CI , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_CI * @sCommRate_CI) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_CHECKOUT' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @sYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'MI' , -- wRollTypeCode - varchar(10)
					          @sRolling_MI , -- wRollingAmt - numeric
					          @sCommRate_MI , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_MI * @sCommRate_MI) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        )
		

		SELECt * FROM @sRtnTable
END
END
GO
