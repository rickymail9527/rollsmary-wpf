CREATE TABLE [dbo].[eCreditTran] (
    [RowID]                      BIGINT          NOT NULL,
    [wCompNo]                    INT             NOT NULL,
    [wCageCodeIn]                VARCHAR (14)    NOT NULL,
    [wCurDateTime]               DATETIME2 (7)   CONSTRAINT [DF__eCreditTr__wCurD__443605EA] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn]               VARCHAR (14)    NOT NULL,
    [wType]                      VARCHAR (10)    NOT NULL,
    [wCreditDay]                 INT             CONSTRAINT [DF__eCreditTr__wCred__37E53D9E] DEFAULT ((0)) NOT NULL,
    [wCreditAmt]                 NUMERIC (18, 4) NOT NULL,
    [wCapitalAmt]                NUMERIC (18, 4) NOT NULL,
    [wMthInterestAmt]            NUMERIC (18, 4) NULL,
    [wPercent]                   NUMERIC (18, 4) NOT NULL,
    [wGuarantorCodeIn]           VARCHAR (14)    NOT NULL,
    [wCreateDate]                DATE            NOT NULL,
    [wRemark]                    NVARCHAR (500)  NULL,
    [wUpdBy]                     BIGINT          NULL,
    [wUpdDt]                     DATETIME2 (7)   CONSTRAINT [DF__eCreditTr__wUpdD__452A2A23] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCreditCapitalAmt]          NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__06E47595] DEFAULT ((0)) NULL,
    [wStatus]                    CHAR (1)        CONSTRAINT [DF__eCreditTr__wStat__17D9F76D] DEFAULT ('O') NOT NULL,
    [wURemark]                   VARCHAR (20)    NULL,
    [wMasterCasinoCreditAmt]     NUMERIC (18, 4) NULL,
    [wCashLoanAmt]               NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCash__11D7D0AB] DEFAULT ((0)) NULL,
    [wCreditAmtYellow]           NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__70CBE29B] DEFAULT ((0)) NULL,
    [wCreditAmtForeign]          NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__71C006D4] DEFAULT ((0)) NULL,
    [wCreditYellow_Type]         VARCHAR (2)     CONSTRAINT [DF__eCreditTr__wCred__60D571F4] DEFAULT (NULL) NULL,
    [wCreditForeign_Type]        VARCHAR (2)     CONSTRAINT [DF__eCreditTr__wCred__61C9962D] DEFAULT (NULL) NULL,
    [wCreditAmtDiff]             NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__2630A1B7] DEFAULT ((0)) NOT NULL,
    [wCapitalAmtDiff]            NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCapi__2724C5F0] DEFAULT ((0)) NOT NULL,
    [wMthInterestAmtDiff]        NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wMthI__2818EA29] DEFAULT ((0)) NOT NULL,
    [wCreditCapitalAmtDiff]      NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__290D0E62] DEFAULT ((0)) NOT NULL,
    [wMasterCasinoCreditAmtDiff] NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wMast__2A01329B] DEFAULT ((0)) NOT NULL,
    [wCashLoanAmtDiff]           NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCash__2AF556D4] DEFAULT ((0)) NOT NULL,
    [wCreditAmtYellowDiff]       NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__2BE97B0D] DEFAULT ((0)) NOT NULL,
    [wCreditAmtForeignDiff]      NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wCred__2CDD9F46] DEFAULT ((0)) NOT NULL,
    [wURemarkDiff]               VARCHAR (20)    CONSTRAINT [DF__eCreditTr__wURem__2DD1C37F] DEFAULT ('') NULL,
    [wCreditYellow_TypeDiff]     VARCHAR (2)     CONSTRAINT [DF__eCreditTr__wCred__2EC5E7B8] DEFAULT ('') NULL,
    [wCreditForeign_TypeDiff]    VARCHAR (2)     CONSTRAINT [DF__eCreditTr__wCred__2FBA0BF1] DEFAULT ('') NULL,
    [wIOUContractNo]             NVARCHAR (50)   NULL,
    [wAuthBy]                    BIGINT          NULL,
    [wLocationGrp]               VARCHAR (15)    CONSTRAINT [DF__eCreditTr__wLoca__30AE302A] DEFAULT ('mac01') NOT NULL,
    [wCurrCode]                  VARCHAR (3)     CONSTRAINT [DF__eCreditTr__wCurr__1394653D] DEFAULT ('HKD') NOT NULL,
    [wExpiryDateTime]            DATETIME2 (7)   NULL,
    [wForeignCapitalAmt]         NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wFore__3296789C] DEFAULT ((0)) NOT NULL,
    [wForeignCapitalAmtDiff]     NUMERIC (18, 4) CONSTRAINT [DF__eCreditTr__wFore__338A9CD5] DEFAULT ((0)) NOT NULL,
    [wFxRate]                    NUMERIC (12, 6) NULL,
    [wShareDate]                 DATE            NULL,
    [wCreditExpiryDate]          DATE            NULL,
    [wExtGrpCreditAmt]           NUMERIC (18, 4) CONSTRAINT [DF_eCreditTran_wExtGrpCreditAmt] DEFAULT ('0') NOT NULL,
    [wExtGrpCreditAmtDiff]       NUMERIC (18, 4) CONSTRAINT [DF_eCreditTran_wExtGrpCreditAmtDiff] DEFAULT ('0') NOT NULL,
    CONSTRAINT [PK__eCreditTran__36F11965] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




























GO





GO





GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'LONGTERM/TEMP', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditTran', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N''''' OR 1 為通用 2 為獨立結算-即只有營運額可以扣減營運借單', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditTran', @level2type = N'COLUMN', @level2name = N'wCreditYellow_Type';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N''''' OR 1 為通用 2 為獨立結算-即只有海外額可以扣減海外借單', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditTran', @level2type = N'COLUMN', @level2name = N'wCreditForeign_Type';


GO
CREATE NONCLUSTERED INDEX [PI_eCreditTran02]
    ON [dbo].[eCreditTran]([wCurDateTime] ASC, [wCapitalAmt] ASC)
    INCLUDE([wAgentCodeIn]);


GO
CREATE NONCLUSTERED INDEX [PI_eCreditTran01]
    ON [dbo].[eCreditTran]([wAgentCodeIn] ASC);


GO
CREATE TRIGGER [dbo].[treCreditTranLog] ON [dbo].[eCreditTran]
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'外團額度 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditTran', @level2type = N'COLUMN', @level2name = N'wExtGrpCreditAmt';

