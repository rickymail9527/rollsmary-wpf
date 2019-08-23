CREATE TABLE [dbo].[eCustomerChipTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCustomerChipTran__wComp__1471E42F] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomerChipTran__wCage__15660868] DEFAULT (''),
[wDate] [datetime] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCustomerChipTran__wCurD__174E50DA] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomerChipTran__wShif__18427513] DEFAULT (''),
[wOrgDate] [datetime] NOT NULL,
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomerChipTran__wCoun__1936994C] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomerChipTran__wTran__1A2ABD85] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomerChipTran__wAgen__1B1EE1BE] DEFAULT (''),
[wRefNo] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomerChipTran__wChip__1DFB4E69] DEFAULT (''),
[wCashChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCustomerChipTran__wCash__1EEF72A2] DEFAULT ((0)),
[wNNChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCustomerChipTran__wNNCh__1FE396DB] DEFAULT ((0)),
[wCashChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eCustomerChipTran__wCash__37A6DD2A] DEFAULT ((0)),
[wNNChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eCustomerChipTran__wNNCh__389B0163] DEFAULT ((0)),
[wStoreType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomerChipTran__wStor__20D7BB14] DEFAULT (''),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomerChipTran__wType__21CBDF4D] DEFAULT (''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomerChipTran__wRema__22C00386] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastSettleDate] [datetime] NULL,
[wTotSetAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF_eCustomerChipTran_wTotSetAmt] DEFAULT ((0)),
[wTotSetAmt_NN] [numeric] (18, 4) NULL CONSTRAINT [DF__eCustomerChipTran__wTotS__24A84BF8] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrtPage] [int] NULL CONSTRAINT [DF__eCustomerChipTran__wPrtP__259C7031] DEFAULT ((0)),
[wPrtRow] [int] NULL CONSTRAINT [DF__eCustomerChipTran__wPrtR__2690946A] DEFAULT ((0)),
[wLinkRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustomer__wUpdD__47127295] DEFAULT ([dbo].[fnUTC8Now]()),
[wGrpTotAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__eCustomerChipTran__wGrpT__3DFFA055] DEFAULT ((0)),
[wIsInternal] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomer__wIsIn__469D7149] DEFAULT ('N'),
[wIsInterest] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustomer__wIsIn__47919582] DEFAULT ('N'),
[wInterestYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomer__wInte__4885B9BB] DEFAULT (''),
[wAuthBy] [bigint] NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCustomer__wIOUR__14888976] DEFAULT (''),
[wGuidType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wMonthlyRowID] [bigint] NULL,
[wToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:	Clifford
-- update the running balance of each comp and whole corp
-- =============================================
CREATE TRIGGER [dbo].[treCustomerChipTranInsert] ON [dbo].[eCustomerChipTran]
	WITH EXECUTE AS CALLER INSTEAD OF

INSERT AS

BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@RowID BIGINT,
		@wCompNo INT,
		@wCageCodeIn VARCHAR(14),
		@wAgentCodeIn VARCHAR(14),
		@wCashChip NUMERIC(18, 4),
		@wTranType NVARCHAR(2),
		@wCustomerRID AS BIGINT,
		@wType NVARCHAR(10),
		@wCurDateTime DATETIME2(7),
		@wCurrCode VARCHAR(3),
		@wStoreType VARCHAR(10)
	DECLARE 
		@wTotSetAmt_Cash NUMERIC(18, 4),
		@wGrpTotSetAmt_Cash NUMERIC(18, 4),
		@wSetAmt NUMERIC(18, 4),
		@wGrpSetAmt NUMERIC(18, 4)
	DECLARE 
		@sCashChipTranAmt NUMERIC(18, 4),
		@sCashChipTranAmt_Store NUMERIC(18, 4),
		@sCashChipTranAmt_Win NUMERIC(18, 4),
		@sContext_info VARBINARY(128),
		@sNow DATETIME2(7) = getdate(),
		@wLocationGrp VARCHAR(15)

	SET @sContext_info = CONTEXT_INFO()

	IF EXISTS (
			SELECT 1
			FROM inserted
			WHERE wType = 'I'
				AND ISNULL(wRefNo, '') = ''
			)
	BEGIN
		RAISERROR ( 'treCustomerChipTranInsert: CustomerChipTran.wType=''I'', but empty RefNo', 16, 1 );
	END

	SELECT *
	INTO #Inserted
	FROM Inserted

	DECLARE cuTemp CURSOR
	FOR
	SELECT RowID,
		wCompNo,
		wCageCodeIn,
		wCustomerRid,
		wCashChip,
		wTranType,
		wType,
		wCurDateTime,
		wCurrCode,
		wStoreType,
		wAgentCodeIn
	FROM #Inserted
	WHERE wType = 'TB'
	ORDER BY wCurDateTime

	OPEN cuTemp

	FETCH
	FROM cuTemp
	INTO @RowID,
		@wCompNo,
		@wCageCodeIn,
		@wCustomerRID,
		@wCashChip,
		@wTranType,
		@wType,
		@wCurDateTime,
		@wCurrCode,
		@wStoreType,
		@wAgentCodeIn

	WHILE @@FETCH_STATUS = 0
	BEGIN
		SELECT @wLocationGrp = wLocationGrp
		FROM mCompany
		WHERE wCompNo = @wCompNo

		SET @wTotSetAmt_Cash = ROUND((CASE WHEN @wTranType = 'CS' THEN 1 ELSE - 1 END) * @wCashChip + IsNull((
						SELECT wTelBChip
						FROM dbo.mCustomerBal
						WHERE wCustomerRID = @wCustomerRID
							AND wCompNo = @wCompNo
							AND wCageCodeIn = @wCageCodeIn
							AND wCurrCode = @wCurrCode
							AND wAgentCodeIn = @wAgentCodeIn
						), 0), 4)
		SET @wGrpTotSetAmt_Cash = ROUND((CASE WHEN @wTranType = 'CS' THEN 1 ELSE - 1 END) * @wCashChip + IsNull((
						SELECT sum(wTelBChip)
						FROM mCustomerBal mcb
						INNER JOIN mCompany mc
							ON mcb.wCompNo = mc.wCompNo
						WHERE wCustomerRID = @wCustomerRID
							AND mcb.wCurrCode = @wCurrCode
							AND wAgentCodeIn = @wAgentCodeIn
						), 0), 4)

		UPDATE #Inserted
		SET wTotSetAmt_Cash = @wTotSetAmt_Cash,
			wGrpTotAmt_Cash = @wGrpTotSetAmt_Cash
		WHERE RowID = @RowID

		IF @wType = 'TB'
		BEGIN
			DECLARE @vLogInfo NVARCHAR(MAX),
				@sProc NVARCHAR(100)
			DECLARE @sRtnCodeLog INT;
			DECLARE @sErrMessageLog NVARCHAR(MAX)

			BEGIN TRY
				SET @sCashChipTranAmt = (CASE WHEN @wTranType = 'CS' THEN 1 ELSE - 1 END) * @wCashChip
				SET @sCashChipTranAmt_Store = (CASE WHEN @wTranType = 'CS' THEN 1 ELSE - 1 END) * @wCashChip * (CASE WHEN @wStoreType != 'WIN' THEN 1 ELSE 0 END)
				SET @sCashChipTranAmt_Win = (CASE WHEN @wTranType = 'CS' THEN 1 ELSE - 1 END) * @wCashChip * (CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END)

				IF NOT EXISTS (
						SELECT wCustomerRID
						FROM mCustomerBal mcb
						WHERE wCustomerRID = @wCustomerRID
							AND wCompNo = @wCompNo
							AND wCageCodeIn = @wCageCodeIn
							AND wCurrCode = @wCurrCode
							AND wAgentCodeIn = @wAgentCodeIn
						)
				BEGIN
					INSERT INTO dbo.mCustomerBal (
						wCustomerRID,
						wCompNo,
						wCageCodeIn,
						wTelBChip,
						wCurrCode,
						wAgentCodeIn,
						wChip_Store,
						wChip_Win
						)
					VALUES (
						@wCustomerRID,
						@wCompNo,
						@wCageCodeIn,
						@sCashChipTranAmt,
						@wCurrCode,
						@wAgentCodeIn,
						@sCashChipTranAmt_Store,
						@sCashChipTranAmt_Win
						)
				END
				ELSE
				BEGIN
					UPDATE mCustomerBal
					SET wTelBChip += @sCashChipTranAmt,
						wChip_Store += @sCashChipTranAmt_Store,
						wChip_Win += @sCashChipTranAmt_Win
					WHERE wCustomerRID = @wCustomerRID
						AND wCompNo = @wCompNo
						AND wCageCodeIn = @wCageCodeIn
						AND wCurrCode = @wCurrCode
						AND wAgentCodeIn = @wAgentCodeIn
				END
			END TRY

			BEGIN CATCH
				SET @vLogInfo = '<CustomerRID:' + fns.ToString(@wCustomerRID) + '>' + '<CompNo:' + fns.ToString(@wCompNo) + '>' + '<Error:' + isnull(cast(ERROR_NUMBER() AS NVARCHAR), '') + ':' + isnull(ERROR_MESSAGE(), '') + '>'

				SELECT @sProc = OBJECT_NAME(@@PROCID)

				EXEC spa.WriteErrorLog @wCompNo,
					@wCompNo,
					@sProc,
					@vLogInfo,
					@sRtnCodeLog OUTPUT,
					@sErrMessageLog OUTPUT
			END CATCH
		END

		FETCH
		FROM cuTemp
		INTO @RowID,
			@wCompNo,
			@wCageCodeIn,
			@wCustomerRID,
			@wCashChip,
			@wTranType,
			@wType,
			@wCurDateTime,
			@wCurrCode,
			@wStoreType,
			@wAgentCodeIn
	END

	INSERT INTO eCustomerChipTran
	SELECT *
	FROM #Inserted

	CLOSE cuTemp

	DEALLOCATE cuTemp
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCustomerChipTranLog] ON [dbo].[eCustomerChipTran]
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
ALTER TABLE [dbo].[eCustomerChipTran] ADD CONSTRAINT [PK__eCustomerChipTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCustomerChipTran_01] ON [dbo].[eCustomerChipTran] ([wDate]) ON [OLTP_IFG]
GO
