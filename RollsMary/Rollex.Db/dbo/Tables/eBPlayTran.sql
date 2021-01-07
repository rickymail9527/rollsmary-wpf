CREATE TABLE [dbo].[eBPlayTran] (
    [RowID]                   BIGINT          IDENTITY (20, 1) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   CONSTRAINT [DF__eBPlayTra__wCurD__26A5A303] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATE            NOT NULL,
    [wShift]                  CHAR (1)        NOT NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wRefNo]                  VARCHAR (20)    NULL,
    [wSPIOURefNo]             VARCHAR (15)    NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wCustomerRID]            BIGINT          NULL,
    [wCustCName]              NVARCHAR (50)   CONSTRAINT [DF__eBPlayTra__wCust__4EA8A765] DEFAULT ('') NULL,
    [wBPlayType]              VARCHAR (2)     NULL,
    [wStatus]                 CHAR (1)        CONSTRAINT [DF__eBPlayTra__wStat__6D904E94] DEFAULT ('O') NOT NULL,
    [wStatusSMS]              CHAR (1)        CONSTRAINT [DF__eBPlayTra__wStat__6E8472CD] DEFAULT ('') NOT NULL,
    [wCurrCode]               VARCHAR (3)     NULL,
    [wCapital]                NUMERIC (18, 4) NULL,
    [wRolling]                NUMERIC (18, 4) NULL,
    [wWinLoss]                NUMERIC (18, 4) NULL,
    [wStartDate]              DATE            NULL,
    [wEndDate]                DATE            NULL,
    [wLastSeqNo]              INT             NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   CONSTRAINT [DF__eBPlayTra__wUpdD__2799C73C] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCountryCode]            VARCHAR (10)    NULL,
    [wCustExtID]              VARCHAR (50)    CONSTRAINT [DF_eBPlayTran_wCustExtID] DEFAULT ('') NULL,
    [wCustExtName]            NVARCHAR (50)   CONSTRAINT [DF_eBPlayTran_wCustExtName] DEFAULT ('') NULL,
    [wCompCommRate]           NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTran_wCompCommRate] DEFAULT ((0)) NULL,
    [wCompDrinkRate]          NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTran_wCompDrinkCommRate] DEFAULT ((0)) NULL,
    [wCompDiscountRebateRate] NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTran_wCompDiscountRebate] DEFAULT ((0)) NULL,
    [wCapLimit]               CHAR (1)        CONSTRAINT [DF_eBPlayTran_wCapLimit] DEFAULT ('N') NULL,
    [wGuarantor]              NVARCHAR (50)   NULL,
    [wExchangeStatus]         CHAR (1)        NULL,
    [wCapLimitAmt]            NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTran_wCapLimitAmt] DEFAULT ((0)) NULL,
    [wForeignType]            CHAR (1)        NULL,
    [wForeignCommRate]        NUMERIC (18, 4) NULL,
    [wIsSecretPlay]           CHAR (1)        CONSTRAINT [DF_eBPlayTran_vwBPlayTranDtl
wIsSecretPlay] DEFAULT ('N') NULL,
    [wIsMaxIOU]               CHAR (1)        CONSTRAINT [DF__eBPlayTra__wIsMa__592635D8] DEFAULT ('N') NOT NULL,
    [wStoreLocal]             NUMERIC (18, 4) NULL,
    [wLocalFxRate]            NUMERIC (12, 6) NULL,
    [wLocalFxRateDiff]        NUMERIC (12, 6) NULL,
    [wMaxIOUHoldAmt]          NUMERIC (18, 4) NULL,
    [wIsStoreLocal]           CHAR (1)        CONSTRAINT [DF__eBPlayTra__wIsSt__5A1A5A11] DEFAULT ('N') NULL,
    [wTelbSessionID]          VARCHAR (35)    NULL,
    [wTelebetRid]             BIGINT          NULL,
    [wTelebetSessionID]       BIGINT          NULL,
    [wExchangeCurrCode]       VARCHAR (3)     CONSTRAINT [DF_eBPlayTran_wExChangeCurrCode] DEFAULT ('HKD') NOT NULL,
    [wIOURtnDigit]            INT             CONSTRAINT [DF_eBPlayTran_wIOURtnDigit] DEFAULT ('-2') NOT NULL,
    [wRollSource]             VARCHAR (15)    DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eBPlayTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






























GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Y = 可超額(無上限)
N = 不可超額(有上限)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eBPlayTran', @level2type = N'COLUMN', @level2name = N'wCapLimit';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'B數交易 還款數位 -4 = 萬位 -3 = 千位 -2 = 百位', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eBPlayTran', @level2type = N'COLUMN', @level2name = N'wIOURtnDigit';


GO
CREATE TRIGGER [dbo].[treBPlayTranLog] ON [dbo].[eBPlayTran]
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
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran01]
    ON [dbo].[eBPlayTran]([wTelbSessionID] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran03]
    ON [dbo].[eBPlayTran]([wRefNo] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran02]
    ON [dbo].[eBPlayTran]([wAgentCodeIn] ASC, [wRefNo] ASC)
    ON [PRIMARY];

