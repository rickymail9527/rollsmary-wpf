SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCredit]
(
	@pCompNo int,
	@pCageCodeIn varchar(14),
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3),
	@pIsShowHistory bit,
	@pIsShowOne bit,
	@pIsDirectCreditAcc bit,
	@pCurDateTimeFrom datetime2,
	@pCurDateTimeTo datetime2,
	@pIsShowAllCredit bit,
	@pIsShowUCredit bit,
	@pIsShowUCredit_Share bit,
	@pIsShowShareCredit bit,
	@pIsShowForeignCapital bit,
	@pIsShowMthInt bit,
	@pIsShowCashLoan bit,
	@pIsShowYellowCredit bit,
	@pIsShowForeignCredit bit,
	@pLineGrp nvarchar(10),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS INT,
			@dNow		AS DATE;

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @dNow = dbo.fnUTC8Now();

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@dNow)

	--DECLARE @sUseArch2 VARCHAR(1)
	--SELECT @sUseArch2 = dbo.fnGetUseArch(@pCurDateTimeFrom)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCreditTranPreset VARCHAR(1),
				@sUseArchCreditTran VARCHAR(1);

		SET @sTable = 'eCreditTranPreset';
		SET @sDateTime = @dNow;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCreditTranPreset OUTPUT;	--varchar(1)

		SET @sTable = 'eCreditTran';
		SET @sDateTime = @pCurDateTimeFrom;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchCreditTran OUTPUT;	--varchar(1)

	;WITH cteAllCreditTranPreset AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark, wUpdBy
		FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark, wUpdBy 
		FROM arch.vwCreditTranPreset AS vctp WITH (nolock) WHERE @sUseArchCreditTranPreset = 'Y'
	), cteCreditTranPreset AS (
		SELECT 
			ectt.wAgentCodeIn,
			ectt.wCurrCode,
			ectt.wStatus,
			ectt.wCreditStartDate,
			ectt.wCreditEndDate,
			ectt.wCreditCapitalAmt,
			ectt.wURemark 
		FROM cteAllCreditTranPreset ectt
		LEFT JOIN dbo.mUsr AS p
			ON p.RowID = ectt.wUpdBy
		WHERE 
			@dNow BETWEEN ectt.wCreditStartDate AND ectt.wCreditEndDate
			AND ectt.wStatus = 'A'
	),
	cteAllCreditTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
		wMthInterestAmt, wMasterCasinoCreditAmt, wGuarantorCodeIn, wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark,
		wCreditAmtYellow, wCreditAmtForeign, wCreditForeign_Type, wCreditYellow_Type, wCreditAmtDiff, wCapitalAmtDiff, 
		wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, 
		wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wCreditDay,
		wPercent,wShareDate,wCreditExpiryDate,wExtGrpCreditAmt,wExtGrpCreditAmtDiff, ect.wCentralCreditUpdBy, ect.wCentralCreditUpdDt, ect.wCreditPresetAmt,
		ect.wPokerCreditAmt, ect.wPokerCreditAmtDiff,ect.wPokerPropsCreditAmt,ect.wPokerProsCreditAmtDiff,ect.wPokerPropsUnlimit
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
		wMthInterestAmt, wMasterCasinoCreditAmt, wGuarantorCodeIn, wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark,
		wCreditAmtYellow, wCreditAmtForeign, wCreditForeign_Type, wCreditYellow_Type, wCreditAmtDiff, wCapitalAmtDiff, 
		wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, 
		wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wCreditDay,
		wPercent,wShareDate,wCreditExpiryDate,wExtGrpCreditAmt,wExtGrpCreditAmtDiff, vct.wCentralCreditUpdBy, vct.wCentralCreditUpdDt, vct.wCreditPresetAmt,
		wPokerCreditAmt, wPokerCreditAmtDiff,wPokerPropsCreditAmt,wPokerProsCreditAmtDiff,wPokerPropsUnlimit
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE @sUseArchCreditTran = 'Y'
	),
	tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wAgentCode)
			ELSE 
				ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC) --CREDITDTL
			END AS wRowNum,
					ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wCurDateTime, ct.wAgentCodeIn, ct.wType, 
					ct.wCreditAmt, wCashLoanAmt = isnull(ct.wCashLoanAmt,0),
					ct.wCapitalAmt, --ISNULL(agBal.wCapitalAmt,0) AS wCapitalAmtGrp,
					ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt,
					ISNULL(cctp.wCreditCapitalAmt,0) AS wCreditCapitalPresetAmt,
					ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,
					--ISNULL(agBal.wMthInterestAmt,0) AS wMthInterestAmt,
					ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
					ISNULL(ct.wMasterCasinoCreditAmt,0) as wMasterCasinoCreditAmt,
					ct.wGuarantorCodeIn, 
					ct.wCreateDate, ct.wRemark, ct.wStatus, ct.wUpdBy, ct.wUpdDt, ct.wURemark,
					ct.wCreditAmtYellow, ct.wCreditAmtForeign, 
					a.wAgentCode, a.wCName, a.wEName, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wIsDirectCreditAcc,
					u.wCName AS wUserCName, a.wAgentCode_Display,
					ct.wCreditForeign_Type, ct.wCreditYellow_Type,
					ct.wCreditAmtDiff, ct.wCapitalAmtDiff, ct.wMthInterestAmtDiff, ct.wCreditCapitalAmtDiff, ct.wMasterCasinoCreditAmtDiff,
					ct.wCashLoanAmtDiff, ct.wCreditAmtYellowDiff, ct.wCreditAmtForeignDiff,
					ct.wURemarkDiff, ct.wCreditYellow_TypeDiff, ct.wCreditForeign_TypeDiff,
					ct.wIOUContractNo, ct.wAuthBy,
					ct.wLocationGrp, ct.wCurrCode, ct.wExpiryDateTime, ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt, ISNULL(ct.wForeignCapitalAmtDiff,0) AS wForeignCapitalAmtDiff,
					ct.wCreditDay,ct.wPercent,ct.wShareDate,ct.wCreditExpiryDate,ct.wExtGrpCreditAmt,ct.wExtGrpCreditAmtDiff,
					ct.wCentralCreditUpdBy,
					ct.wCentralCreditUpdDt,
					ct.wCreditPresetAmt,
					ct.wPokerCreditAmt,
					ct.wPokerCreditAmtDiff,
					ct.wPokerPropsCreditAmt,
					ct.wPokerProsCreditAmtDiff,
					ct.wPokerPropsUnlimit
	FROM
		cteAllCreditTran ct
	INNER JOIN
		mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN cteCreditTranPreset cctp
		ON cctp.wAgentCodeIn = ct.wAgentCodeIn
		AND cctp.wCurrCode = ct.wCurrCode
	LEFT join 
	  (select wAgentCodeIn,sum(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) as wStoreCashChip,
	  sum(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) as wMthInterestAmt,
	  sum(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) as wCapitalAmt,sum(wYellowAmt * ISNULL(mcp.wFxRate, 1)) as wYellowAmt
      from mAgentBal ma
	  LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) mcp
			ON ma.wCurrCode = mcp.wCurr
	   group by wAgentCodeIn)
       agBal on ct.wAgentCodeIn = agBal.wAgentCodeIn 
	WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
			AND (@pIsShowHistory = 1 OR ct.wStatus = 'O')
			AND (ISNULL(@pCurrCode, '') = '' OR ct.wCurrCode = @pCurrCode)
			AND (ISNULL(@pAgentCodeIn,'')='' OR (@pIsShowOne = 0 AND wAllLevelAgentCodeIn LIKE ('%' +@pAgentCodeIn + '%')) OR (@pIsShowOne = 1 AND ct.wAgentCodeIn=@pAgentCodeIn))
			AND (@pIsDirectCreditAcc = 0 OR wIsDirectCreditAcc = 'Y')
			AND (@pCurDateTimeFrom IS NULL OR wCurDateTime>= @pCurDateTimeFrom)
			AND (@pCurDateTimeTo IS NULL OR wCurDateTime<= @pCurDateTimeTo)
			AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)
			AND (@pIsShowAllCredit = 1 
					OR (@pIsShowUCredit = 1 AND wCreditAmt<>0) 
					OR (@pIsShowUCredit_Share = 1 AND ct.wCreditCapitalAmt<>0)
					OR (@pIsShowShareCredit = 1 AND ct.wCapitalAmt<>0)
					OR (@pIsShowForeignCapital = 1 AND wForeignCapitalAmt<>0)
					OR (@pIsShowMthInt = 1 AND ct.wMthInterestAmt<>0)
					OR (@pIsShowCashLoan = 1 AND wCashLoanAmt<>0)
					OR (@pIsShowYellowCredit = 1 AND wCreditAmtYellow<>0)
					OR (@pIsShowForeignCredit = 1 AND wCreditAmtForeign<>0)
				)
			AND (ISNULL(@pCageCodeIn, '') = '' OR @pCageCodeIn = ct.wCageCodeIn)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
	ORDER BY wRowNum
	OFFSET (@pPageNum - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY; 
END

GO
