SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spaCalcCapitalAndMthInterest_Old]
	/*
		No Use, 未test
	*/
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pConfirmUpdate nvarchar(1) = 'N', 
	@pAgentCodeIn nvarchar(18),
	@pUpdBy bigint,
	@pUpdDt datetime


	/*
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000),
				@vNow datetime = getdate()

		EXEC	@return_value = util.[spaCalcCapitalAndMthInterest]
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
			
				@pConfirmUpdate = 'N',
				@pAgentCodeIn = '1000010180'

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value

		GO
	*/


AS 

SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN


	declare @vProc nvarchar(50) = 'util.spaCalcCapitalAndMthInterest'
	declare @sUpdateCount INT
    declare @sCTRowNo bigint
	--DECLARE @sCaplitalHKD NUMERIC(18,4),@sCaplitalCNY NUMERIC(18,4),@sMthInterestAmt NUMERIC(18,4)
	
	CREATE TABLE #Amt
	(
		wAgentCodeIn VARCHAR(14),
		wType CHAR(1),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC (18,4)
	)

	CREATE TABLE #UpdateTable
	(
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wFieldName VARCHAR(20),
		wAmt NUMERIC(18,4),
		wAmtNew NUMERIC(18,4)
	)

	CREATE TABLE #UpdateTableFinal
	(
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wAmtCapital NUMERIC(18,4),
		wAmtMonthlyInterest NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wIsUpdCapital VARCHAR(1),
		wIsUpdInterest VARCHAR(1)
	)

	INSERT INTO #Amt
	 SELECT wAgentCodeIn,wType,wCurrCode,  SUM(wAmount - wTotSetAmt) AS wAmount
	 FROM dbo.eCapitalTran 
	 WHERE 
		(wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') 
	
	AND 
		wStatus  = 'O'  AND(wType = 'M')
	AND wTranType = 'CS'
	GROUP BY wAgentCodeIn,wType,wCurrCode


	INSERT INTO #Amt
	 SELECT wAgentCodeIn,wType,wCurrCode,SUM(CASE WHEN wTranType  = 'CS' THEN 1 ELSE -1 END * wAmount) AS wAmount
	 FROM dbo.eCapitalTran 
	 WHERE 
		(wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') 
	
	AND 
		(wType = 'S' OR wType = 'C')
	
	GROUP BY wAgentCodeIn,wType,wCurrCode

	--SELECT * FROM #Amt
	INSERT INTO #UpdateTable
	(RowID ,wAgentCodeIn,wCurrCode ,wFieldName,wAmt,wAmtNew)
	SELECT RowID,ta.wAgentCodeIn,ta.wCurrCode,'CapitalAmt' AS FieldName, wCapitalAmt  AS wAmt,ta.wAmount AS wAmtNew 
	FROM   #Amt ta
	LEFT JOIN dbo.eCreditTran ec ON  ta.wAgentCodeIn = ec.wAgentCodeIn  AND wStatus = 'O' AND ec.wCurrCode = 'HKD'
	WHERE 
		 (ec.wAgentCodeIn IS NULL OR ec.wCapitalAmt != ta.wAmount)
	AND
	 ta.wType  = 'S' AND ta.wCurrCode = 'HKD'
	
	UNION 
	SELECT RowID,ta.wAgentCodeIn,ta.wCurrCode,'CapitalAmt' AS FieldName, wForeignCapitalAmt AS wAmt,ta.wAmount AS wAmtNew  
	FROM  #Amt ta
	LEFT JOIN dbo.eCreditTran ec ON ta.wAgentCodeIn = ec.wAgentCodeIn  AND wStatus = 'O' AND ec.wCurrCode = 'CNY'
	WHERE 
		 (ec.wAgentCodeIn IS NULL OR ec.wForeignCapitalAmt != ta.wAmount)
	AND ta.wType  = 'C' AND ta.wCurrCode = 'CNY'

	UNION 
	SELECT RowID,ta.wAgentCodeIn,ta.wCurrCode,'MthInterestAmt' AS FieldName, wMthInterestAmt  AS wAmt,ta.wAmount AS wAmtNew 
	FROM  #Amt ta
	LEFT JOIN dbo.eCreditTran ec ON ta.wAgentCodeIn = ec.wAgentCodeIn  AND wStatus = 'O' AND ta.wCurrCode = ec.wCurrCode
	WHERE 
		 (ec.wAgentCodeIn IS NULL OR ec.wMthInterestAmt != ta.wAmount)
	AND ta.wType  = 'M' 

	SELECT 	RowID ,	wAgentCodeIn,wCurrCode ,
			SUM(CASE WHEN wFieldName = 'CapitalAmt' THEN wAmtNew ELSE 0 END) AS wCapitalAmtNew, 
			SUM(CASE WHEN wFieldName = 'MthInterestAmt' THEN wAmtNew ELSE 0 END) AS wMthInterestAmtNew, 
			SUM(CASE WHEN wFieldName = 'CapitalAmt' THEN wAmt ELSE 0 END) AS wCapitalAmt, 
			SUM(CASE WHEN wFieldName = 'MthInterestAmt' THEN wAmt ELSE 0 END) AS wMthInterestAmt 
			FROM #UpdateTable WHERE wCurrCode = 'HKD' OR wCurrCode = 'CNY'
			GROUP BY RowID, wAgentCodeIn,wCurrCode
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				
			--INSERT INTO #UpdateTableFinal
			--(RowID,wAgentCodeIn,wAmtCapital,wAmtCapitalForeign,	wAmtMonthlyInterest,wCurrCode)
			--SELECT 	RowID ,	wAgentCodeIn ,0,wAmtNew, 0,'CNY' FROM #UpdateTable WHERE wFieldName = 'ForeignCapitalAmt'
			--GROUP BY RowID,wAgentCodeIn,wAmtNew
			INSERT INTO #UpdateTableFinal
			(RowID,wAgentCodeIn,wAmtCapital,wAmtMonthlyInterest,wCurrCode,wIsUpdCapital,wIsUpdInterest)
			SELECT 	RowID ,	wAgentCodeIn ,
			SUM(CASE WHEN wFieldName = 'CapitalAmt' THEN wAmtNew ELSE 0 END), 
			SUM(CASE WHEN wFieldName = 'MthInterestAmt' THEN wAmtNew ELSE 0 END),
			wCurrCode, 
			CASE WHEN SUM(CASE WHEN wFieldName = 'CapitalAmt' THEN wAmtNew ELSE 0 END) != SUM(CASE WHEN wFieldName = 'CapitalAmt' THEN wAmt ELSE 0 END) THEN 'Y' ELSE 'N' END ,
			CASE WHEN SUM(CASE WHEN wFieldName = 'MthInterestAmt' THEN wAmtNew ELSE 0 END) != SUM(CASE WHEN wFieldName = 'MthInterestAmt' THEN wAmt ELSE 0 END) THEN 'Y' ELSE 'N' END 
			
			FROM #UpdateTable
			WHERE wCurrCode = 'HKD' OR wCurrCode = 'CNY'
			GROUP BY RowID, wAgentCodeIn,wCurrCode

			--SELECT * FROM #UpdateTableFinal m 
			--RETURN

			set @sUpdateCount = (select count(*) from #UpdateTableFinal)
			if @pConfirmUpdate = 'Y' and @sUpdateCount > 0 begin

				exec dbo.spaGetRowID 10, 'eCreditTran', @sUpdateCount, @sCTRowNo output
				set @sCTRowNo -= @sUpdateCount 

				;with IntRec as (
					select (row_number() over (order by wAgentCodeIn)) as wRowId,RowID,wAgentCodeIn, wAmtCapital,wAmtMonthlyInterest,wCurrCode,wIsUpdCapital,wIsUpdInterest
						from #UpdateTableFinal )
				insert into dbo.eCreditTran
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
				          wFxRate
				        )
				
				select wRowId + @sCTRowNo, ISNULL(ec.wCompNo,10), ISNULL(ec.wCageCodeIn,'1000000001'), @pUpdDt, m.wAgentCodeIn, ISNULL(ec.wType,'LONGTERM') ,
				          ISNULL(ec.wCreditDay,15) ,
				          ISNULL(ec.wCreditAmt,0) ,
				          CASE WHEN m.wCurrCode  = 'HKD' THEN  CASE WHEN wIsUpdCapital = 'N' THEN ISNULL(wCapitalAmt,0) ELSE m.wAmtCapital END ELSE 0 END ,
				          CASE WHEN wIsUpdInterest = 'N' THEN ISNULL(wMthInterestAmt,0) ELSE m.wAmtMonthlyInterest END  ,
				          ISNULL(ec.wPercent,0) ,
				          ISNULL(ec.wGuarantorCodeIn,ma.wUpLvlAgentCodeIn) ,
				          ISNULL(ec.wCreateDate,CONVERT(DATE,@pUpdDt)) ,
				          ISNULL(ec.wRemark,'')  + '(ADJ)' ,
				          @pUpdBy ,
				          @pUpdDt ,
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
				          CASE WHEN m.wCurrCode  = 'HKD' THEN CASE WHEN wIsUpdCapital = 'Y' AND  m.wAmtCapital != ISNULL(wCapitalAmt,0) THEN ISNULL(wCapitalAmt,0) -  m.wAmtCapital  ELSE ISNULL(wCapitalAmtDiff,0) END ELSE 0 END,
				          CASE WHEN wIsUpdInterest = 'Y' AND  m.wAmtMonthlyInterest != ISNULL(ec.wMthInterestAmt,0) THEN ISNULL(ec.wMthInterestAmt,0) -  m.wAmtMonthlyInterest  ELSE ISNULL(wMthInterestAmtDiff,0) END , 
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
				          m.wCurrCode,
				          ec.wExpiryDateTime ,
				          CASE WHEN m.wCurrCode  != 'HKD' THEN CASE WHEN wIsUpdCapital = 'N' THEN ISNULL(ec.wForeignCapitalAmt,0) ELSE m.wAmtCapital END ELSE 0 END,
				           CASE WHEN m.wCurrCode  != 'HKD' THEN CASE WHEN wIsUpdCapital = 'Y' AND  m.wAmtCapital != ISNULL(ec.wForeignCapitalAmt,0) THEN ISNULL(ec.wForeignCapitalAmt,0) -  m.wAmtCapital  ELSE ISNULL(wForeignCapitalAmtDiff,0) END  ELSE 0 END,
				          ec.wFxRate
					from IntRec m
					INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = m.wAgentCodeIn
					LEFT JOIN dbo.eCreditTran ec ON m.RowID = ec.RowID
					WHERE ma.wType = 'AGENT'
				--update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy


				UPDATE ec SET wStatus = 'C',wUpdDt =  @pUpdDt,wUpdBy = @pUpdBy
				FROM dbo.eCreditTran ec INNER JOIN #UpdateTableFinal uf ON ec.RowID = uf.RowID
			
			end
			 set @pRtnCode = 0
			SET @pErrMessage = 'OK'
		COMMIT


		END TRY
		BEGIN CATCH			
			ROLLBACK
			RETURN -1
			set @pRtnCode = -1
			SET @pErrMessage = 'Error'
		END CATCH			
		
	--end -- end of interest generation process

	
	
	IF OBJECT_ID('tempdb..#taAgent') IS NOT NULL
		DROP TABLE #taAgent
	IF OBJECT_ID('tempdb..#taInterest') IS NOT NULL
		DROP TABLE #taInterest

END




GO
