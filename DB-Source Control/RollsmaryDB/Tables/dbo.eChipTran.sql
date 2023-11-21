CREATE TABLE [dbo].[eChipTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eChipTran__wComp__5614BF03] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wCage__37D1C5B3] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eChipTran__wCurD__35E7E693] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wShif__57FD0775] DEFAULT (''),
[wOrgDate] [datetime2] NOT NULL,
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wCoun__58F12BAE] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wTran__59E54FE7] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wAgen__5AD97420] DEFAULT (''),
[wDepositor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__eChipTran__wDepo__5BCD9859] DEFAULT (''),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wChip__5CC1BC92] DEFAULT (''),
[wCashChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTran__wCash__5DB5E0CB] DEFAULT ((0)),
[wNNChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTran__wNNCh__5EAA0504] DEFAULT ((0)),
[wCashChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wCash__5F9E293D] DEFAULT ((0)),
[wNNChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wNNCh__60924D76] DEFAULT ((0)),
[wStoreType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wStor__618671AF] DEFAULT (''),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wType__627A95E8] DEFAULT (''),
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wRema__636EBA21] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastSettleDate] [date] NULL,
[wTotSetAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipTran_wTotSetAmt] DEFAULT ((0)),
[wTotSetAmt_NN] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wTotS__65570293] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrtPage] [int] NULL CONSTRAINT [DF__eChipTran__wPrtP__664B26CC] DEFAULT ((0)),
[wPrtRow] [int] NULL CONSTRAINT [DF__eChipTran__wPrtR__673F4B05] DEFAULT ((0)),
[wLinkRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eChipTran__wUpdD__36DC0ACC] DEFAULT ([dbo].[fnUTC8Now]()),
[wGrpTotAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wGrpT__68336F3E] DEFAULT ((0)),
[wIsInternal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsIn__69279377] DEFAULT ('N'),
[wIsInterest] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsIn__6A1BB7B0] DEFAULT ('N'),
[wInterestYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wInte__6B0FDBE9] DEFAULT (''),
[wAuthBy] [bigint] NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wIOUR__6C040022] DEFAULT (''),
[wGuidType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wMonthlyRowID] [bigint] NULL,
[wToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsTr__6CF8245B] DEFAULT ('N'),
[wLocGrpTotAmt_Cash] [numeric] (18, 4) NULL,
[wTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wTotA__220D6D1D] DEFAULT ((0)),
[wGrpTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wGrpT__23019156] DEFAULT ((0)),
[wLocTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wLocT__24E9D9C8] DEFAULT ((0)),
[wTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wTotA__25DDFE01] DEFAULT ((0)),
[wGrpTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wGrpT__26D2223A] DEFAULT ((0)),
[wLocTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran__wLocT__27C64673] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:	Clifford
-- update the running balance of each comp and whole corp
-- =============================================
CREATE TRIGGER [dbo].[treChipTranInsert] ON [dbo].[eChipTran]
WITH EXECUTE AS CALLER
INSTEAD OF INSERT
AS
BEGIN
	SET NOCOUNT ON;
	
	declare @RowID bigint, @wCompNo int, @wCageCodeIn VARCHAR(14), @wCounter VARCHAR(2), @wAgentCodeIn varchar(14), @wCashChip NUMERIC(18, 4), @wTranType varchar(2), 
		@wType varchar(10), @wCurDateTime datetime2(7), @wCurrCode VARCHAR(3), @wStoreType VARCHAR(10), @wLineGrp nvarchar(10), @wDate DATE, @wShift CHAR(1)
	
	DECLARE 
	@wTotSetAmt_Cash NUMERIC(18, 4) = 0
	,@wGrpTotSetAmt_Cash NUMERIC(18, 4) = 0
	,@wLocGrpTotSetAmt_Cash NUMERIC(18, 4) = 0

	,@wTotAmt_Store NUMERIC(18, 4) = 0
	,@wGrpTotAmt_Store NUMERIC(18, 4) = 0
	,@wLocTotAmt_Store NUMERIC(18, 4) = 0

	,@wTotAmt_Win NUMERIC(18, 4) = 0
	,@wGrpTotAmt_Win NUMERIC(18, 4) = 0
	,@wLocTotAmt_Win NUMERIC(18, 4) = 0

	declare @sCashChipTranAmt NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Discount NUMERIC(18, 4) = 0	--交易碼

	,@sCashChipTranAmt_Store_C NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store_CC NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store_CH NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_W NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_R NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_C NUMERIC(18, 4) = 0
	
	,@sCashChipTranAmt_Store_C_N NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store_CC_N NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store_CH_N NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_W_N NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_R_N NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win_C_N NUMERIC(18, 4) = 0
	

	declare @sContext_info varbinary(128), @sNow datetime2(7) = getdate(),@wLocationGrp VARCHAR(15)

	set @sContext_info = CONTEXT_INFO()

	IF EXISTS(SELECT 1 FROM inserted WHERE wType = 'I' AND ISNULL(wRefNo, '') = '') BEGIN
    	RAISERROR('treChipTranInsert: ChipTran.wType=''I'', but empty RefNo', 16, 1);
    END
    
	select * into #Inserted from Inserted 

	--update Inserted lineGrp if the comp have this agent line grp counter
	UPDATE i
	SET
		wLineGrp = ma.wLineGrp
	FROM #Inserted i
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = i.wAgentCodeIn
	INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = i.wCompNo AND mclg.wCageCodeIn = i.wCageCodeIn AND mclg.wLineGrp = ma.wLineGrp
	WHERE mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
    
    -- Make sure mAgentBal has related Records
    INSERT INTO 
    	mAgentBal(wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wMthInterestAmt, wCapitalAmt, wFreezeAmt, wYellowAmt, wOperateAmt, wHoldChipAmt, wLineGrp)
    SELECT
    	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, 0, 0, 0, 0, 0, 0, ISNULL(ct.wLineGrp,'')
	FROM
    	#Inserted ct
    LEFT JOIN
    	mAgentBal ab
	ON ct.wAgentCodeIn = ab.wAgentCodeIn
		AND ct.wCompNo = ab.wCompNo
		AND ct.wCageCodeIn = ab.wCageCodeIn
		AND ct.wCounter = ab.wCounter
		AND ct.wCurrCode = ab.wCurrCode
		AND ISNULL(ct.wLineGrp, '') = ISNULL(ab.wLineGrp, '')
    WHERE
    	ab.wAgentCodeIn IS NULL
    GROUP BY
    	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, ct.wLineGrp
        
    -- 存單
    IF EXISTS(SELECT 1 FROM #Inserted WHERE wType = 'I') BEGIN
    	WITH cteThisTranBal AS (
        	SELECT
            	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, wAmount = SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END), ct.wLineGrp
            FROM
            	#Inserted ct
            WHERE
            	ct.wType = 'I'
            GROUP BY
            	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, ct.wLineGrp
        )
    
		UPDATE
        	ab
        SET
        	wStoreChip = ab.wStoreChip + bal.wAmount
        FROM
        	cteThisTranBal bal
        INNER JOIN
        	mAgentBal ab
		ON bal.wAgentCodeIn = ab.wAgentCodeIn
			AND bal.wCompNo = ab.wCompNo
			AND bal.wCageCodeIn = ab.wCageCodeIn
			AND bal.wCounter = ab.wCounter
			AND bal.wCurrCode = ab.wCurrCode
			AND ISNULL(bal.wLineGrp, '') = ISNULL(ab.wLineGrp, '')
        WHERE
        	ISNULL(bal.wAmount, 0) != 0		
    END
    
    -- 存卡
	declare cuTemp cursor for
		select RowID, wCompNo, wCageCodeIn, wCounter, wAgentCodeIn, wCashChip, wTranType, wType, wCurDateTime, wCurrCode, ISNULL(wStoreType,'STORE_C'), wLineGrp, wDate, wShift
			from #Inserted 
			where wType = 'B'
			order by wCurDateTime 

	open cuTemp
	fetch from cuTemp into @RowID, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wCashChip, @wTranType, @wType, @wCurDateTime, @wCurrCode, @wStoreType, @wLineGrp, @wDate, @wShift
	while @@FETCH_STATUS = 0 BEGIN
		SELECT @wLocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @wCompNo
		
		-- New Code need test
		
		SELECT 
		@wTotSetAmt_Cash = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wStoreCashChip ELSE 0 END)
		,@wTotAmt_Store = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wChip_Store ELSE 0 END)
		,@wTotAmt_Win = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wChip_Win ELSE 0 END)
		

		,@wLocGrpTotSetAmt_Cash = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wStoreCashChip ELSE 0 END)
		,@wLocTotAmt_Store = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wChip_Store ELSE 0 END)
		,@wLocTotAmt_Win = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wChip_Win ELSE 0 END) 

		,@wGrpTotSetAmt_Cash = SUM(wStoreCashChip)
		,@wGrpTotAmt_Store = SUM(wChip_Store)
		,@wGrpTotAmt_Win = SUM(wChip_Win)
		FROM mAgentBal mab
		INNER JOIN mCompany mc
			ON mab.wCompNo = mc.wCompNo
		WHERE wAgentCodeIn = @wAgentCodeIn
			AND mab.wCurrCode = @wCurrCode
			AND mab.wLineGrp = ISNULL(wLineGrp,'')


		SET @wTotSetAmt_Cash = ROUND(@wTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'CHIP_DIS' THEN 0 ELSE 1 END,4)  --交易碼獨立

		SET @wTotAmt_Store = ROUND(@wTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 
																														 WHEN @wStoreType = 'STORE_CC'THEN 1 
																														 WHEN @wStoreType = 'STORE_CH' THEN 1 
																														 WHEN @wStoreType = 'WIN_R' THEN 1

																														 WHEN @wStoreType = 'STORE_C_N' THEN 1 
																														 WHEN @wStoreType = 'STORE_CC_N'THEN 1 
																														 WHEN @wStoreType = 'STORE_CH_N' THEN 1 
																														 WHEN @wStoreType = 'WIN_R_N' THEN 1
																														 ELSE 0 END,4)
		SET @wTotAmt_Win = ROUND(@wTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 																													 
																													 WHEN @wStoreType = 'WIN_C'THEN 1

																													 WHEN @wStoreType = 'WIN_N' THEN 1 																													 
																													 WHEN @wStoreType = 'WIN_C_N'THEN 1 
																													 ELSE 0 END,4)
		
		SET @wGrpTotSetAmt_Cash = ROUND(@wGrpTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'CHIP_DIS' THEN 0 ELSE 1 END,4) --交易碼獨立
		SET @wGrpTotAmt_Store = ROUND(@wGrpTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 
																															   WHEN @wStoreType = 'STORE_CC' THEN 1
																															   WHEN @wStoreType = 'STORE_CH' THEN 1 
																															   WHEN @wStoreType = 'WIN_R' THEN 1

																															   WHEN @wStoreType = 'STORE_C_N' THEN 1 
																															   WHEN @wStoreType = 'STORE_CC_N' THEN 1
																															   WHEN @wStoreType = 'STORE_CH_N' THEN 1 
																															   WHEN @wStoreType = 'WIN_R_N' THEN 1 
																															   ELSE 0 END,4)
		SET @wGrpTotAmt_Win = ROUND(@wGrpTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 																														   
																														   WHEN @wStoreType = 'WIN_C' THEN 1

																														   WHEN @wStoreType = 'WIN_N' THEN 1 																														   
																														   WHEN @wStoreType = 'WIN_C_N' THEN 1 
																														   ELSE 0 END,4)

		SET @wLocGrpTotSetAmt_Cash = ROUND(@wLocGrpTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'CHIP_DIS' THEN 0 ELSE 1 END,4) --交易碼獨立
		SET @wLocTotAmt_Store = ROUND(@wLocTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 
																															   WHEN @wStoreType = 'STORE_CC' THEN 1 
																															   WHEN @wStoreType = 'STORE_CH' THEN 1 
																															   WHEN @wStoreType = 'WIN_R' THEN 1

																															   WHEN @wStoreType = 'STORE_C_N' THEN 1 
																															   WHEN @wStoreType = 'STORE_CC_N' THEN 1 
																															   WHEN @wStoreType = 'STORE_CH_N' THEN 1 
																															   WHEN @wStoreType = 'WIN_R_N' THEN 1
																															   ELSE 0 END,4)
		SET @wLocTotAmt_Win = ROUND(@wLocTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 																														     
																														   WHEN @wStoreType = 'WIN_C'THEN 1

																														   WHEN @wStoreType = 'WIN_N' THEN 1 																														     
																														   WHEN @wStoreType = 'WIN_C_N'THEN 1 
																														   ELSE 0 END,4)
		
		------------------------------------------------------------------------------------------

		UPDATE #Inserted
		SET wTotSetAmt_Cash = @wTotSetAmt_Cash
			,wGrpTotAmt_Cash = @wGrpTotSetAmt_Cash
			,wLocGrpTotAmt_Cash = @wLocGrpTotSetAmt_Cash

			,wTotAmt_Store = @wTotAmt_Store
			,wGrpTotAmt_Store = @wGrpTotAmt_Store
			,wLocTotAmt_Store = @wLocTotAmt_Store

			,wTotAmt_Win = @wTotAmt_Win
			,wGrpTotAmt_Win = @wGrpTotAmt_Win
			,wLocTotAmt_Win = @wLocTotAmt_Win			
		WHERE RowID = @RowID
 

		if @wType = 'B' begin
			DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
			DECLARE @sRtnCodeLog INT;
			DECLARE @sErrMessageLog NVARCHAR(MAX)		
			begin try
				set @sCashChipTranAmt = (case when @wTranType='CS' then 1 else -1 END) * @wCashChip * CASE WHEN @wStoreType = 'CHIP_DIS' THEN 0 ELSE 1 END --交易碼 唔計總存卡數
				--SET @sCashChipTranAmt_Store = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END 
				--SET @sCashChipTranAmt_Win = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END  
				SET @sCashChipTranAmt_Store_C = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END  
				SET @sCashChipTranAmt_Store_CC = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_CC' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Store_CH = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_CH' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_W = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_R = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN_R' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_C = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN_C' THEN 1 ELSE 0 END
				
				SET @sCashChipTranAmt_Store_C_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C_N' THEN 1 ELSE 0 END  
				SET @sCashChipTranAmt_Store_CC_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_CC_N' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Store_CH_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_CH_N' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_W_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN_N' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_R_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN_R_N' THEN 1 ELSE 0 END
				SET @sCashChipTranAmt_Win_C_N = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN_C_N' THEN 1 ELSE 0 END

				SET @sCashChipTranAmt_Discount = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'CHIP_DIS' THEN 1 ELSE 0 END

				SET @sCashChipTranAmt_Store = @sCashChipTranAmt_Store_C + @sCashChipTranAmt_Store_CC + @sCashChipTranAmt_Store_CH + @sCashChipTranAmt_Win_R +
											@sCashChipTranAmt_Store_C_N + @sCashChipTranAmt_Store_CC_N + @sCashChipTranAmt_Store_CH_N + @sCashChipTranAmt_Win_R_N;
				SET @sCashChipTranAmt_Win = @sCashChipTranAmt_Win_W + @sCashChipTranAmt_Win_C +
											@sCashChipTranAmt_Win_W_N + @sCashChipTranAmt_Win_C_N;

				if not exists (select wAgentCodeIn from mAgentBal where wAgentCodeIn = @wAgentCodeIn and wCompNo=@wCompNo AND wCageCodeIn=@wCageCodeIn AND wCounter=@wCounter and wCurrCode=@wCurrCode ) begin

					Insert into mAgentBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wStoreCashChip, wCurrCode, wChip_Store, wChip_Win, 
										wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win,
										wChip_S_Cash_New, wChip_S_CashChip_New, wChip_S_Cheque_New, wChip_W_Remittance_New, wChip_W_Comm_New, wChip_W_Win_New,wChip_Discount) 
					VALUES (@wAgentCodeIn, @wCompNo, @wCageCodeIn, @wCounter, @sCashChipTranAmt, @wCurrCode, @sCashChipTranAmt_Store, @sCashChipTranAmt_Win, 
										@sCashChipTranAmt_Store_C, @sCashChipTranAmt_Store_CC, @sCashChipTranAmt_Store_CH,@sCashChipTranAmt_Win_R, @sCashChipTranAmt_Win_C, @sCashChipTranAmt_Win_W,
										@sCashChipTranAmt_Store_C_N, @sCashChipTranAmt_Store_CC_N, @sCashChipTranAmt_Store_CH_N,@sCashChipTranAmt_Win_R_N, @sCashChipTranAmt_Win_C_N, @sCashChipTranAmt_Win_W_N,@sCashChipTranAmt_Discount)
						
				end
				else begin
					update mAgentBal 
					set wStoreCashChip += @sCashChipTranAmt
						,wChip_Store += @sCashChipTranAmt_Store
						,wChip_Win += @sCashChipTranAmt_Win
						
						,wChip_S_Cash +=@sCashChipTranAmt_Store_C
						,wChip_S_CashChip +=@sCashChipTranAmt_Store_CC
						,wChip_S_Cheque +=@sCashChipTranAmt_Store_CH
						,wChip_W_Win +=@sCashChipTranAmt_Win_W
						,wChip_W_Remittance +=@sCashChipTranAmt_Win_R
						,wChip_W_Comm +=@sCashChipTranAmt_Win_C

						,wChip_S_Cash_New +=@sCashChipTranAmt_Store_C_N
						,wChip_S_CashChip_New +=@sCashChipTranAmt_Store_CC_N
						,wChip_S_Cheque_New +=@sCashChipTranAmt_Store_CH_N
						,wChip_W_Win_New +=@sCashChipTranAmt_Win_W_N
						,wChip_W_Remittance_New +=@sCashChipTranAmt_Win_R_N
						,wChip_W_Comm_New +=@sCashChipTranAmt_Win_C_N

						,wChip_Discount += @sCashChipTranAmt_Discount

						where wAgentCodeIn = @wAgentCodeIn and wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter and wCurrCode = @wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')

						
				END
                
				--Update mAgentBalDtl
				IF (SELECT COUNT(1) FROM dbo.mCurrency mc
				LEFT JOIN dbo.mAgentBalDtl mabd
				ON mc.wCurrCode = mabd.wCurrCode
				AND mabd.wAgentCodeIn = @wAgentCodeIn
				WHERE mabd.wAgentCodeIn IS NULL) > 0
				BEGIN
					
					INSERT INTO dbo.mAgentBalDtl
					(
					    wAgentCodeIn,
					    wCurDateTime,
					    wCurrCode,
					    wSCC_Bal_before,
					    wSCC_Bal_after,
					    wBal
					)
					SELECT @wAgentCodeIn AS wAgentCodeIn,
					'2020-07-10 00:00:00.0000000' AS wCurDateTime,
					mc.wCurrCode AS wCurrCode,
					0 AS wSCC_Bal_before,
					0 AS wSCC_Bal_after,
					0 AS wBal
					FROM dbo.mCurrency mc
					LEFT JOIN dbo.mAgentBalDtl mabd
					ON mc.wCurrCode = mabd.wCurrCode
					AND mabd.wAgentCodeIn = @wAgentCodeIn
					WHERE mabd.wAgentCodeIn IS NULL

				END
				
				;WITH ctea AS (
					SELECT mab.wAgentCodeIn, mab.wCurrCode, 
						SUM(mab.wStoreCashChip) AS wBal,  
						SUM(mab.wChip_S_Cash + mab.wChip_S_CashChip + mab.wChip_S_Cheque + mab.wChip_W_Comm + mab.wChip_W_Remittance + mab.wChip_W_Win) AS wSCC_Bal_Before,
						SUM(mab.wChip_S_Cash_New + mab.wChip_S_CashChip_New + mab.wChip_S_Cheque_New + mab.wChip_W_Comm_New + mab.wChip_W_Remittance_New + mab.wChip_W_Win_New) AS wSCC_Bal_After
					FROM dbo.mAgentBal mab 
					WHERE mab.wAgentCodeIn = @wAgentCodeIn 
					GROUP BY mab.wAgentCodeIn, mab.wCurrCode
				)

				UPDATE dtl SET
                dtl.wCurDateTime = @sNow,
				dtl.wSCC_Bal_before = a.wSCC_Bal_Before,
				dtl.wSCC_Bal_after = a.wSCC_Bal_After,
				dtl.wBal = a.wBal
				FROM mAgentBalDtl dtl
				INNER JOIN ctea a
				ON dtl.wAgentCodeIn = a.wAgentCodeIn
				AND dtl.wCurrCode = a.wCurrCode
				WHERE dtl.wSCC_Bal_before <> a.wSCC_Bal_Before
				OR dtl.wSCC_Bal_after <> a.wSCC_Bal_After
				OR dtl.wBal <> a.wBal

			end try
			begin catch				
				set @vLogInfo = 
						'<AgentCodeIn:' + fns.ToString(@wAgentCodeIn) + '>'
						+ '<CompNo:' + fns.ToString(@wCompNo) + '>'
						+ '<Error:'+ isnull(cast(ERROR_NUMBER() as nvarchar),'') +':'+ isnull(ERROR_MESSAGE(),'') +'>'	
				SELECT @sProc = OBJECT_NAME(@@PROCID)
				exec spa.WriteErrorLog @wCompNo, @wCompNo, @sProc, @vLogInfo, @sRtnCodeLog output, @sErrMessageLog output
			end catch
		end
        
		------OP#37985, 存卡和司警凍結存款單的時候需要記錄running bal，為了計算 存款回贈
		--IF @wType = 'B'
		--BEGIN
		--	DECLARE @sForIntXML XML,
		--			@sForIntErrCode INT,
		--			@sForIntErrMsg NVARCHAR(200)

		--	SET @sForIntXML = (
		--		SELECT @wAgentCodeIn AS wAgentCodeIn,
		--			   @wCompNo AS wCompNo,
		--			   @wCageCodeIn AS wCageCodeIn,
		--			   @wCurDateTime AS wCurDateTime,
		--			   @wDate AS wDate,
		--			   @wShift AS wShift,
		--			   @wTranType AS wTranType,
		--			   'eChipTran' AS wRefTableName,
		--			   @RowID AS wRefRID,
		--			   @wCashChip AS wRefOrgAmt,
		--			   @wCurrCode AS wRefCurrCode
		--		FROM #Inserted ct
		--		FOR XML RAW('Record'), ROOT('DataSet')
		--	);

		--	EXEC spa.SetProcessChipTranForInt @pXML = @sForIntXML,                 -- xml
		--									  @pMainCompNo = @wCompNo,             -- int
		--									  @pTestMode = 0,               -- int
		--									  @pErrCode = @sForIntErrCode OUTPUT, -- int
		--									  @pErrMsg = @sForIntErrMsg OUTPUT    -- nvarchar(200)
		--END
		

		fetch from cuTemp into @RowID, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wCashChip, @wTranType, @wType, @wCurDateTime, @wCurrCode, @wStoreType, @wLineGrp, @wDate, @wShift
	end
	
	insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, 
			wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, wLastSettleDate, 
			wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, 
			wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, 
			wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win)

    select
    	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, 
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, ISNULL(wStoreType,'STORE_C'), wType, wSysRemark, wRemark, wStatus, wLastSettleDate, 
		wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, 
		wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, 
		wToken, ISNULL(wIsTransfer, 'N'),wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win
    FROM #Inserted

	close cuTemp
	deallocate cuTemp
END


GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treChipTranLog] ON [dbo].[eChipTran]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eChipTran] ADD CONSTRAINT [PK__eChipTra__FFEE7450815EAF5F] PRIMARY KEY NONCLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran02] ON [dbo].[eChipTran] ([wAgentCodeIn]) INCLUDE ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran05] ON [dbo].[eChipTran] ([wAgentCodeIn], [wSettleInstantTranNo]) INCLUDE ([wCashChip], [wCompNo])
GO
CREATE CLUSTERED INDEX [PI_eChipTran01] ON [dbo].[eChipTran] ([wCompNo])
GO
CREATE NONCLUSTERED INDEX [eChipTran_idx] ON [dbo].[eChipTran] ([wCompNo], [wCageCodeIn], [wType])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran07] ON [dbo].[eChipTran] ([wCompNo], [wTranType], [wType], [wStatus]) INCLUDE ([wAgentCodeIn], [wCashChip], [wCurrCode], [wNNChip], [wTotSetAmt_Cash], [wTotSetAmt_NN])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran04] ON [dbo].[eChipTran] ([wCurDateTime])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran06] ON [dbo].[eChipTran] ([wDate]) INCLUDE ([wAgentCodeIn], [wCashChip], [wCompNo], [wCurDateTime], [wCustomerRid], [wNNChip], [wRemark], [wShift], [wTranType], [wType], [wUpdBy])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran09] ON [dbo].[eChipTran] ([wGuid])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran10] ON [dbo].[eChipTran] ([wRefNo])
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran08] ON [dbo].[eChipTran] ([wType], [wCompNo], [wCageCodeIn], [wCounter], [wCurrCode], [wStoreType], [wTranType]) INCLUDE ([wAgentCodeIn], [wCashChip])
GO
