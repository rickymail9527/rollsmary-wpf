CREATE TABLE [dbo].[eSpecialIOUTranSource] (
    [RowID]                     BIGINT          NOT NULL,
    [wCompNo]                   INT             CONSTRAINT [DF__eSpecialI__wComp__550F84E4] DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]              VARCHAR (14)    CONSTRAINT [DF__eSpecialI__wAgen__5603A91D] DEFAULT ('') NOT NULL,
    [wCageCodeIn]               VARCHAR (14)    CONSTRAINT [DF__eSpecialI__wCage__56F7CD56] DEFAULT ('') NOT NULL,
    [wCounter]                  VARCHAR (2)     CONSTRAINT [DF__eSpecialI__wCoun__57EBF18F] DEFAULT ('1') NOT NULL,
    [wOrgDate]                  DATETIME2 (7)   NOT NULL,
    [wDate]                     DATE            NOT NULL,
    [wPeriodCodeIn]             VARCHAR (14)    NOT NULL,
    [wShift]                    CHAR (1)        CONSTRAINT [DF__eSpecialI__wShif__58E015C8] DEFAULT ('') NOT NULL,
    [wCurDateTime]              DATETIME2 (7)   CONSTRAINT [DF__eSpecialI__wCurD__59D43A01] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCheckOutDateTime]         DATETIME2 (7)   NULL,
    [wLastSettleDate]           DATE            NULL,
    [wTranType]                 VARCHAR (5)     CONSTRAINT [DF__eSpecialI__wTran__5AC85E3A] DEFAULT ('') NOT NULL,
    [wIOUType]                  VARCHAR (10)    CONSTRAINT [DF__eSpecialI__wIOUT__5BBC8273] DEFAULT ('') NOT NULL,
    [wReturnType]               VARCHAR (10)    CONSTRAINT [DF__eSpecialI__wRetu__5CB0A6AC] DEFAULT ('') NOT NULL,
    [wIOUSource]                VARCHAR (15)    CONSTRAINT [DF__eSpecialI__wIOUS__5DA4CAE5] DEFAULT ('') NOT NULL,
    [wRefNo]                    VARCHAR (15)    CONSTRAINT [DF__eSpecialI__wRefN__5E98EF1E] DEFAULT ('') NOT NULL,
    [wRefRID]                   BIGINT          NOT NULL,
    [wCurrCode]                 VARCHAR (3)     CONSTRAINT [DF__eSpecialI__wCurr__5F8D1357] DEFAULT ('') NOT NULL,
    [wRateType]                 CHAR (1)        CONSTRAINT [DF__eSpecialI__wRate__60813790] DEFAULT ('D') NOT NULL,
    [wFxRate]                   NUMERIC (12, 6) CONSTRAINT [DF__eSpecialI__wFxRa__61755BC9] DEFAULT ((1)) NOT NULL,
    [wAmount]                   NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wAmou__62698002] DEFAULT ((0)) NOT NULL,
    [wAmountHKD]                NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wAmou__635DA43B] DEFAULT ((0)) NOT NULL,
    [wTotSetAmt]                NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wTotS__6451C874] DEFAULT ((0)) NOT NULL,
    [wTotSetAmtHKD]             NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wTotS__6545ECAD] DEFAULT ((0)) NOT NULL,
    [wMaxIOUHoldAmt]            NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wMaxI__663A10E6] DEFAULT ((0)) NOT NULL,
    [wStatus]                   CHAR (1)        CONSTRAINT [DF__eSpecialI__wStat__68225958] DEFAULT ('') NOT NULL,
    [wIsVoid]                   CHAR (1)        CONSTRAINT [DF__eSpecialI__wIsVo__69167D91] DEFAULT ('N') NOT NULL,
    [wIOUContractNo]            NVARCHAR (50)   CONSTRAINT [DF__eSpecialI__wIOUC__6AFEC603] DEFAULT ('') NOT NULL,
    [wIOUContractNoAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eSpecialI__wIOUC__6BF2EA3C] DEFAULT ('') NOT NULL,
    [wCreditAgentCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eSpecialI__wCred__6CE70E75] DEFAULT ('') NOT NULL,
    [wCashIOUContractNo]        NVARCHAR (50)   CONSTRAINT [DF__eSpecialI__wCash__6DDB32AE] DEFAULT ('') NOT NULL,
    [wGuid]                     VARCHAR (30)    NOT NULL,
    [wUpdBy]                    BIGINT          NOT NULL,
    [wUpdDt]                    DATETIME2 (7)   CONSTRAINT [DF__eSpecialI__wUpdD__6ECF56E7] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAuthBy]                   BIGINT          CONSTRAINT [DF__eSpecialI__wAuth__6FC37B20] DEFAULT ('') NULL,
    CONSTRAINT [PK__eSpecialIOUTranSource] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'借貸來源', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialIOUTranSource', @level2type = N'COLUMN', @level2name = N'wCreditAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍結柴出M 時凍結金額', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialIOUTranSource', @level2type = N'COLUMN', @level2name = N'wMaxIOUHoldAmt';


GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource03]
    ON [dbo].[eSpecialIOUTranSource]([wCurDateTime] ASC, [wTranType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource02]
    ON [dbo].[eSpecialIOUTranSource]([wAgentCodeIn] ASC, [wStatus] ASC, [wIsVoid] ASC)
    INCLUDE([wCurDateTime], [wTranType], [wIOUType], [wRefNo]);


GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource01]
    ON [dbo].[eSpecialIOUTranSource]([wGuid] ASC, [wRefRID] ASC);


GO

CREATE TRIGGER [dbo].[treSpecialIOUTranSourceLog] ON [dbo].[eSpecialIOUTranSource]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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