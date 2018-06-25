SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetMonthEndCreditAmountHKD](
/*
	Remark: 取得去掉臨時額的批額HKD
   select  dbo.fnGetMonthEndCreditAmountHKD('1000010226','201801','2018-01-9 19:53:47.5769070')
      select  dbo.fnGetMonthEndCreditAmountHKD('1000010180','201801','2018-01-9 19:53:47.5769070')
	        select  dbo.fnGetMonthEndCreditAmountHKD('1000010180','201601','2016-01-9 19:53:47.5769070')
*/
	@pAgentCodeIn		AS VARCHAR(14),  
	@pYearMonth			AS VARCHAR(6),  
	@pMonthEndDateTime	AS	DATETIME2  
)
RETURNS DECIMAL(18,4)
AS
BEGIN
	/*股本 wCapitalAmt
	月息: wMthInterestAmt
	信貸額: wCreditAmt
	U可簽額: wCreditCapitalAmt
	個人借貸:wCashLoanAmt*/
	DECLARE @sCurrCode varchar(3),
			@sTotalMonthEndCreditAmountHKD DECIMAL(18,4) = 0,
			@sMonthEndCreditAmountHKD DECIMAL(18,4),--減去臨時額的 @sCreditAllAmt - @sPresetCreditAmtHKD
			@sCreditAllAmtHKD DECIMAL(18,4) = 0, --未除臨時額度
			@sPresetCnt  INT,
			@sPresetCreditAmtHKD DECIMAL(18,4),
			@sIndex INT = 0,
			@sTotalCurrCnt INT = 0;

	DECLARE @sCurrCodeList TABLE
		(
		  wIndex INT IDENTITY(1, 1) ,
		  wCurrCode VARCHAR(3)
		)

		INSERT INTO @sCurrCodeList(wCurrCode)
		SELECT wCurrCode FROM dbo.eCreditTran WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'O' GROUP BY wCurrCode--AND wStatus = 'O';

		SELECT @sTotalCurrCnt = COUNT(1)  FROM @sCurrCodeList;
		--RETURN;

		WHILE (@sIndex < @sTotalCurrCnt)
		BEGIN
			SET @sIndex = @sIndex + 1;
			SET @sMonthEndCreditAmountHKD = 0;
			SET  @sCreditAllAmtHKD = 0;
			SELECT @sCurrCode = wCurrCode FROM @sCurrCodeList WHERE wIndex = @sIndex;
			--PRINT(@sCurrCode)
		   SELECT @sPresetCnt = COUNT(1) FROM dbo.eCreditTranPreset ectp WHERE wAgentCodeIn = @pAgentCodeIn AND ectp.wCurrCode = @sCurrCode AND ectp.wStatus IN('A','D')  AND wCreditStartDate >= CAST(@pMonthEndDateTime AS DATE) AND wCreditEndDate <= CAST(@pMonthEndDateTime AS DATE);
			--PRINT(@sPresetCnt)
		   IF @sPresetCnt > 0
		   BEGIN
				SELECT @sPresetCreditAmtHKD = SUM(curr.wFxRate * ectp.wCreditCapitalAmt ) 
						FROM dbo.eCreditTranPreset AS ectp LEFT OUTER JOIN
						   dbo.fnGetCurrList('', 'HKD', @pYearMonth, '', '') AS curr ON ectp.wCurrCode = curr.wCurr
						WHERE wAgentCodeIn = @pAgentCodeIn  AND  ectp.wCurrCode = @sCurrCode AND ectp.wStatus   IN('A','D') AND wCreditStartDate >= CAST(@pMonthEndDateTime AS DATE) AND wCreditEndDate <= CAST(@pMonthEndDateTime AS DATE);


			  WITH cteAllCreditTran AS (
				SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCapitalAmt,wForeignCapitalAmt, wMthInterestAmt, wCreditCapitalAmt, wCashLoanAmt,  wURemark, wCurrCode, ect.wCurDateTime
				FROM dbo.eCreditTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCapitalAmt,wForeignCapitalAmt, wMthInterestAmt, wCreditCapitalAmt, wCashLoanAmt,  wURemark, wCurrCode,wCurDateTime 
				FROM arch.vwCreditTran AS vct WITH (nolock)
			   )
				SELECT  TOP 1 @sCreditAllAmtHKD = curr.wFxRate * (ISNULL(ect.wCreditAmt,0) +  ISNULL(ect.wCapitalAmt,0) + ISNULL(wForeignCapitalAmt,0) + ISNULL(ect.wMthInterestAmt,0) 
							+ ISNULL(ect.wCreditCapitalAmt,0) +  ISNULL(ect.wCashLoanAmt,0) ) 
					FROM cteAllCreditTran AS ect LEFT JOIN
						   dbo.fnGetCurrList('', 'HKD', @pYearMonth, '', '') AS curr ON ect.wCurrCode = curr.wCurr
					WHERE ect.wAgentCodeIn = @pAgentCodeIn AND  ect.wCurrCode = @sCurrCode AND ect.wCurDateTime <= @pMonthEndDateTime ORDER BY ect.wCurDateTime DESC;

				SELECT @sMonthEndCreditAmountHKD = ISNULL(@sCreditAllAmtHKD,0) - ISNULL(@sPresetCreditAmtHKD,0)
		   END
		   ELSE
		   BEGIN
	
			   WITH cteAllCreditTran AS (
					SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCapitalAmt,wForeignCapitalAmt, wMthInterestAmt, wCreditCapitalAmt, wCashLoanAmt,  wURemark, wCurrCode, ect.wCurDateTime
					FROM dbo.eCreditTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCapitalAmt,wForeignCapitalAmt, wMthInterestAmt, wCreditCapitalAmt, wCashLoanAmt, wURemark, wCurrCode,wCurDateTime 
					FROM arch.vwCreditTran AS vct WITH (nolock) 
				),
				cteCreditTran AS(
				   SELECT  ect.* 
						  FROM cteAllCreditTran ect LEFT JOIN
								dbo.eCreditTranPreset ectp ON  (ectp.wCreditPresetEndRID IS NULL AND ect.RowID = ectp.wCreditTranRefRID )  LEFT JOIN
								dbo.eCreditTranPreset ectp2 ON  ectp2.wCreditPresetEndRID IS NOT NULL AND ectp2.wCurrCode = @sCurrCode AND ectp2.wCreditTranRefRID<=ect.RowID AND ectp2.wCreditPresetEndRID >=ect.RowID
							WHERE ectp.RowID IS NULL AND ectp2.RowID IS null AND ect.wAgentCodeIn = @pAgentCodeIn  AND  ect.wCurrCode = @sCurrCode  AND ect.wCurDateTime <= @pMonthEndDateTime 
				)
				SELECT TOP 1 @sMonthEndCreditAmountHKD = curr.wFxRate * (ISNULL(ect.wCreditAmt,0) +  ISNULL(ect.wCapitalAmt,0) + ISNULL(ect.wForeignCapitalAmt,0) + ISNULL(ect.wMthInterestAmt,0) 
							+ ISNULL(ect.wCreditCapitalAmt,0) + ISNULL(ect.wCashLoanAmt,0) )  
						FROM cteCreditTran AS ect LEFT JOIN
							  dbo.fnGetCurrList('', 'HKD', @pYearMonth, '', '') AS curr ON ect.wCurrCode = curr.wCurr
						ORDER BY ect.wCurDateTime DESC;

			END
					--PRINT @sMonthEndCreditAmountHKD;
			SET @sTotalMonthEndCreditAmountHKD  = @sTotalMonthEndCreditAmountHKD +  @sMonthEndCreditAmountHKD;

		END	

		RETURN @sTotalMonthEndCreditAmountHKD

END
GO
