CREATE TABLE [dbo].[eIOUTranSource] (
    [RowID]                     BIGINT          NOT NULL,
    [wCompNo]                   INT             CONSTRAINT [DF__eIOUTranS__wComp__377F21FD] DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]              VARCHAR (14)    CONSTRAINT [DF__eIOUTranS__wAgen__38734636] DEFAULT ('') NOT NULL,
    [wCageCodeIn]               VARCHAR (14)    CONSTRAINT [DF__eIOUTranS__wCage__39676A6F] DEFAULT ('') NOT NULL,
    [wCounter]                  VARCHAR (2)     CONSTRAINT [DF__eIOUTranS__wCoun__3A5B8EA8] DEFAULT ('1') NOT NULL,
    [wOrgDate]                  DATETIME2 (7)   NOT NULL,
    [wDate]                     DATE            NOT NULL,
    [wPeriodCodeIn]             VARCHAR (14)    NOT NULL,
    [wShift]                    CHAR (1)        CONSTRAINT [DF__eIOUTranS__wShif__3B4FB2E1] DEFAULT ('') NOT NULL,
    [wCurDateTime]              DATETIME2 (7)   CONSTRAINT [DF__eIOUTranS__wCurD__3C43D71A] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCheckOutDateTime]         DATETIME2 (7)   NULL,
    [wLastSettleDate]           DATE            NULL,
    [wTranType]                 VARCHAR (5)     CONSTRAINT [DF__eIOUTranS__wTran__3D37FB53] DEFAULT ('') NOT NULL,
    [wIOUType]                  VARCHAR (10)    CONSTRAINT [DF__eIOUTranS__wIOUT__3E2C1F8C] DEFAULT ('') NOT NULL,
    [wReturnType]               VARCHAR (10)    CONSTRAINT [DF__eIOUTranS__wRetu__3F2043C5] DEFAULT ('') NOT NULL,
    [wIOUSource]                VARCHAR (15)    CONSTRAINT [DF__eIOUTranS__wIOUS__401467FE] DEFAULT ('') NOT NULL,
    [wRefNo]                    VARCHAR (15)    CONSTRAINT [DF__eIOUTranS__wRefN__41088C37] DEFAULT ('') NOT NULL,
    [wRefRID]                   BIGINT          NOT NULL,
    [wCurrCode]                 VARCHAR (3)     CONSTRAINT [DF__eIOUTranS__wCurr__41FCB070] DEFAULT ('') NOT NULL,
    [wRateType]                 CHAR (1)        CONSTRAINT [DF__eIOUTranS__wRate__42F0D4A9] DEFAULT ('D') NOT NULL,
    [wFxRate]                   NUMERIC (12, 6) CONSTRAINT [DF__eIOUTranS__wFxRa__43E4F8E2] DEFAULT ((1)) NOT NULL,
    [wAmount]                   NUMERIC (18, 4) CONSTRAINT [DF__eIOUTranS__wAmou__44D91D1B] DEFAULT ((0)) NOT NULL,
    [wAmountHKD]                NUMERIC (18, 4) CONSTRAINT [DF__eIOUTranS__wAmou__45CD4154] DEFAULT ((0)) NOT NULL,
    [wTotSetAmt]                NUMERIC (18, 4) CONSTRAINT [DF__eIOUTranS__wTotS__46C1658D] DEFAULT ((0)) NOT NULL,
    [wTotSetAmtHKD]             NUMERIC (18, 4) CONSTRAINT [DF__eIOUTranS__wTotS__47B589C6] DEFAULT ((0)) NOT NULL,
    [wMaxIOUHoldAmt]            NUMERIC (18, 4) CONSTRAINT [DF__eIOUTranS__wMaxI__48A9ADFF] DEFAULT ((0)) NOT NULL,
    [wStatus]                   CHAR (1)        CONSTRAINT [DF__eIOUTranS__wStat__4A91F671] DEFAULT ('') NOT NULL,
    [wIsVoid]                   CHAR (1)        CONSTRAINT [DF__eIOUTranS__wIsVo__4B861AAA] DEFAULT ('N') NOT NULL,
    [wIOUContractNo]            NVARCHAR (50)   CONSTRAINT [DF__eIOUTranS__wIOUC__4D6E631C] DEFAULT ('') NOT NULL,
    [wIOUContractNoAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eIOUTranS__wIOUC__4E628755] DEFAULT ('') NOT NULL,
    [wCreditAgentCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eIOUTranS__wCred__4F56AB8E] DEFAULT ('') NOT NULL,
    [wCashIOUContractNo]        NVARCHAR (50)   CONSTRAINT [DF__eIOUTranS__wCash__504ACFC7] DEFAULT ('') NOT NULL,
    [wGuid]                     VARCHAR (30)    NOT NULL,
    [wUpdBy]                    BIGINT          NOT NULL,
    [wUpdDt]                    DATETIME2 (7)   CONSTRAINT [DF__eIOUTranS__wUpdD__513EF400] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAuthBy]                   BIGINT          CONSTRAINT [DF__eIOUTranS__wAuth__52331839] DEFAULT ('') NULL,
    CONSTRAINT [PK__eIOUTranSource] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'借貸來源', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUTranSource', @level2type = N'COLUMN', @level2name = N'wCreditAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍結柴出M 時凍結金額', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUTranSource', @level2type = N'COLUMN', @level2name = N'wMaxIOUHoldAmt';


GO
CREATE NONCLUSTERED INDEX [PI_IOUTranSource03]
    ON [dbo].[eIOUTranSource]([wCurDateTime] ASC, [wTranType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTranSource02]
    ON [dbo].[eIOUTranSource]([wAgentCodeIn] ASC, [wStatus] ASC, [wIsVoid] ASC)
    INCLUDE([wCurDateTime], [wTranType], [wIOUType], [wRefNo]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTranSource01]
    ON [dbo].[eIOUTranSource]([wGuid] ASC, [wRefRID] ASC);


GO

CREATE TRIGGER [dbo].[treIOUTranSourceLog] ON [dbo].[eIOUTranSource]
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