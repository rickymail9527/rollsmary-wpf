SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplicationPreloadData]
(   
	  @pAgentCodeIn VARCHAR(14),
	  @pSubRecType VARCHAR(30),
	  @pSubType VARCHAR(30),
	  @pCurrCode VARCHAR(3)
)
AS
BEGIN
SET NOCOUNT ON

	DECLARE @sAgentCreditResult TABLE(
		wRowNum INT,
		RowID BIGINT,
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wCurDateTime DATETIME2, 
		wAgentCodeIn VARCHAR(14), 
		wType VARCHAR(10), 
		wCreditAmt NUMERIC(18, 4), 
		wCashLoanAmt NUMERIC(18, 4),
		wCapitalAmt NUMERIC(18, 4),
		wCreditCapitalAmt NUMERIC(18, 4),
		wCreditCapitalPresetAmt NUMERIC(18, 4),
		wMthInterestAmt NUMERIC(18, 4),
		wStoreCashChip NUMERIC(18, 4),
		wMasterCasinoCreditAmt NUMERIC(18, 4),
		wGuarantorCodeIn VARCHAR(14), 
		wCreateDate DATE, wRemark NVARCHAR(500), 
		wStatus CHAR(1), 
		wUpdBy BIGINT, wUpdDt DATETIME2, wURemark VARCHAR(20),
		wCreditAmtYellow NUMERIC(18, 4), wCreditAmtForeign NUMERIC(18, 4), 
		wAgentCode VARCHAR(14), wCName NVARCHAR(50), wEName NVARCHAR(40), 
		wAllLevelAgentCodeIn VARCHAR(200), wLineGrp NVARCHAR(10), wViewGrp NVARCHAR(10), 
		wIsDirectCreditAcc CHAR(1),
		wUserCName NVARCHAR(30), wAgentCode_Display NVARCHAR(30),
		wCreditForeign_Type VARCHAR(2), wCreditYellow_Type VARCHAR(2),
		wCreditAmtDiff NUMERIC(18, 4), wCapitalAmtDiff NUMERIC(18, 4), wMthInterestAmtDiff NUMERIC(18, 4), wCreditCapitalAmtDiff NUMERIC(18, 4), wMasterCasinoCreditAmtDiff NUMERIC(18, 4),
		wCashLoanAmtDiff NUMERIC(18, 4), wCreditAmtYellowDiff NUMERIC(18, 4), wCreditAmtForeignDiff NUMERIC(18, 4),
		wURemarkDiff NUMERIC(18, 4), wCreditYellow_TypeDiff NUMERIC(18, 4), wCreditForeign_TypeDiff NUMERIC(18, 4),
		wIOUContractNo NVARCHAR(50), wAuthBy BIGINT,
		wLocationGrp VARCHAR(15), wCurrCode VARCHAR(3), 
		wExpiryDateTime DATETIME2, wForeignCapitalAmt NUMERIC(18, 4), wForeignCapitalAmtDiff NUMERIC(18, 4),
		wCreditDay INT,wPercent NUMERIC(18, 4),wShareDate DATE, wCreditExpiryDate DATE, wExtGrpCreditAmt NUMERIC(18, 4), wExtGrpCreditAmtDiff NUMERIC(18, 4),
		wCentralCreditUpdBy BIGINT,
		wCentralCreditUpdDt DATETIME2,
		wCreditPresetAmt NUMERIC(18, 4),
		wPokerCreditAmt NUMERIC(18, 4),
		wPokerCreditAmtDiff NUMERIC(18, 4),
		wPokerPropsCreditAmt NUMERIC(18, 4),
		wPokerProsCreditAmtDiff NUMERIC(18, 4),
		wPokerPropsUnlimit CHAR(1),
		wRecordCount INT
	)
	INSERT INTO @sAgentCreditResult
	EXEC [RollsMary].[spq].[GetAgentCredit] @pCompNo = 0,                              -- int
	                                        @pCageCodeIn = '',                         -- varchar(14)
	                                        @pAgentCodeIn = @pAgentCodeIn,                        -- varchar(14)
	                                        @pCurrCode = @pCurrCode,                           -- varchar(3)
	                                        @pIsShowHistory = 0,                    -- bit
	                                        @pIsShowOne = 1,                        -- bit
	                                        @pIsDirectCreditAcc = 0,                -- bit
	                                        @pCurDateTimeFrom = NULL, -- datetime2(7)
	                                        @pCurDateTimeTo = NULL,   -- datetime2(7)
	                                        @pIsShowAllCredit = 1,                  -- bit
	                                        @pIsShowUCredit = 0,                    -- bit
	                                        @pIsShowUCredit_Share = 0,              -- bit
	                                        @pIsShowShareCredit = 0,                -- bit
	                                        @pIsShowForeignCapital = 0,             -- bit
	                                        @pIsShowMthInt = 0,                     -- bit
	                                        @pIsShowCashLoan = 0,                   -- bit
	                                        @pIsShowYellowCredit = 0,               -- bit
	                                        @pIsShowForeignCredit = 0,              -- bit
	                                        @pLineGrp = N'',                           -- nvarchar(10)
	                                        @pSort = NULL,                               -- varchar(20)
	                                        @pPageNum = 1,                             -- int
	                                        @pPageSize = 2147483647                    -- int
	
	SELECT
		SUM(
		CASE @pSubRecType
			WHEN 'CREDIT_LONG_APP'
			THEN
				CASE @pSubType 
					WHEN 'CIOU' THEN CASE WHEN wURemark LIKE '%CIOU%' THEN wCreditCapitalAmt - wCreditCapitalPresetAmt ELSE 0 END
					WHEN 'IOU' THEN CASE WHEN wURemark NOT LIKE '%CIOU%' THEN wCreditCapitalAmt - wCreditCapitalPresetAmt ELSE 0 END
					WHEN 'CREDIT' THEN wCreditAmt
					WHEN 'POKER' THEN wPokerCreditAmt
					WHEN 'FOREIGN' THEN wCreditAmtForeign
					WHEN 'OPERATE' THEN wCreditAmtYellow
					ELSE 0
				END
			ELSE
				wCreditCapitalPresetAmt
		END)
		AS CreditAmt
	FROM 
		@sAgentCreditResult

END
GO
