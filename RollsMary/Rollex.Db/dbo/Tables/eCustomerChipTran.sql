CREATE TABLE [dbo].[eCustomerChipTran] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             CONSTRAINT [DF__eCustomerChipTran__wComp__1471E42F] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eCustomerChipTran__wCage__15660868] DEFAULT ('') NOT NULL,
    [wDate]                DATETIME        NOT NULL,
    [wCurDateTime]         DATETIME2 (7)   CONSTRAINT [DF__eCustomerChipTran__wCurD__174E50DA] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]               VARCHAR (1)     CONSTRAINT [DF__eCustomerChipTran__wShif__18427513] DEFAULT ('') NOT NULL,
    [wOrgDate]             DATETIME        NOT NULL,
    [wCounter]             VARCHAR (2)     CONSTRAINT [DF__eCustomerChipTran__wCoun__1936994C] DEFAULT ('') NOT NULL,
    [wTranType]            VARCHAR (2)     CONSTRAINT [DF__eCustomerChipTran__wTran__1A2ABD85] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]         VARCHAR (14)    CONSTRAINT [DF__eCustomerChipTran__wAgen__1B1EE1BE] DEFAULT ('') NULL,
    [wRefNo]               NVARCHAR (15)   NULL,
    [wChipCode]            VARCHAR (10)    CONSTRAINT [DF__eCustomerChipTran__wChip__1DFB4E69] DEFAULT ('') NOT NULL,
    [wCashChip]            NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wCash__1EEF72A2] DEFAULT ((0)) NOT NULL,
    [wNNChip]              NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wNNCh__1FE396DB] DEFAULT ((0)) NOT NULL,
    [wCashChip_ToNew]      NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wCash__37A6DD2A] DEFAULT ((0)) NULL,
    [wNNChip_ToNew]        NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wNNCh__389B0163] DEFAULT ((0)) NULL,
    [wStoreType]           VARCHAR (10)    CONSTRAINT [DF__eCustomerChipTran__wStor__20D7BB14] DEFAULT ('') NULL,
    [wType]                VARCHAR (10)    CONSTRAINT [DF__eCustomerChipTran__wType__21CBDF4D] DEFAULT ('') NULL,
    [wRemark]              NVARCHAR (500)  CONSTRAINT [DF__eCustomerChipTran__wRema__22C00386] DEFAULT ('') NULL,
    [wStatus]              CHAR (1)        NULL,
    [wLastSettleDate]      DATETIME        NULL,
    [wTotSetAmt_Cash]      NUMERIC (18, 4) CONSTRAINT [DF_eCustomerChipTran_wTotSetAmt] DEFAULT ((0)) NULL,
    [wTotSetAmt_NN]        NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wTotS__24A84BF8] DEFAULT ((0)) NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wPrtPage]             INT             CONSTRAINT [DF__eCustomerChipTran__wPrtP__259C7031] DEFAULT ((0)) NULL,
    [wPrtRow]              INT             CONSTRAINT [DF__eCustomerChipTran__wPrtR__2690946A] DEFAULT ((0)) NULL,
    [wLinkRefNo]           VARCHAR (15)    NULL,
    [wGuid]                VARCHAR (30)    NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eCustomer__wUpdD__47127295] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wGrpTotAmt_Cash]      NUMERIC (18, 4) CONSTRAINT [DF__eCustomerChipTran__wGrpT__3DFFA055] DEFAULT ((0)) NULL,
    [wIsInternal]          VARCHAR (1)     CONSTRAINT [DF__eCustomer__wIsIn__469D7149] DEFAULT ('N') NOT NULL,
    [wIsInterest]          VARCHAR (1)     CONSTRAINT [DF__eCustomer__wIsIn__47919582] DEFAULT ('N') NOT NULL,
    [wInterestYearMth]     VARCHAR (6)     CONSTRAINT [DF__eCustomer__wInte__4885B9BB] DEFAULT ('') NULL,
    [wAuthBy]              BIGINT          NULL,
    [wIOURefNo]            VARCHAR (15)    CONSTRAINT [DF__eCustomer__wIOUR__14888976] DEFAULT ('') NULL,
    [wGuidType]            VARCHAR (15)    NULL,
    [wCustomerRid]         BIGINT          NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wMonthlyRowID]        BIGINT          NULL,
    [wToken]               VARCHAR (40)    NULL,
    [wIsTransfer]          CHAR (1)        NULL,
    CONSTRAINT [PK__eCustomerChipTran__137DBFF6] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);
























GO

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
							AND wCurrCode = @wCurrCode
							AND wAgentCodeIn = @wAgentCodeIn
						)
				BEGIN
					INSERT INTO dbo.mCustomerBal (
						wCustomerRID,
						wCompNo,
						wTelBChip,
						wCurrCode,
						wAgentCodeIn,
						wChip_Store,
						wChip_Win
						)
					VALUES (
						@wCustomerRID,
						@wCompNo,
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