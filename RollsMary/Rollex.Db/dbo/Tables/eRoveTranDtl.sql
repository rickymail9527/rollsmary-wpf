CREATE TABLE [dbo].[eRoveTranDtl] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)    NOT NULL,
    [wCustomerRid]  BIGINT          NULL,
    [wTranNo]       VARCHAR (14)    NOT NULL,
    [wTranType]     VARCHAR (5)     NOT NULL,
    [wTenderType]   VARCHAR (10)    NOT NULL,
    [wType]         VARCHAR (10)    NULL,
    [wAmount]       NUMERIC (18, 4) NOT NULL,
    [wBankConc]     VARCHAR (10)    NOT NULL,
    [wTicketRefNo]  VARCHAR (30)    NOT NULL,
    [wRelName]      NVARCHAR (30)   CONSTRAINT [DF_eRoveTranDtl_wRelName] DEFAULT ('') NOT NULL,
    [wFundTransfer] CHAR (1)        CONSTRAINT [DF_eRoveTranDtl_wFundTransfer] DEFAULT ('N') NOT NULL,
    [wRefTable]     VARCHAR (50)    CONSTRAINT [DF_eRoveTranDtl_wRefTable] DEFAULT ('') NOT NULL,
    [wRefRIDs]      VARCHAR (100)   CONSTRAINT [DF_eRoveTranDtl_wRefRIDs] DEFAULT ('') NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   NOT NULL,
    [wAuthBy]       BIGINT          NULL,
    [wIsVoid]       CHAR (1)        CONSTRAINT [DF_eRoveTranDtl_wIsVoid] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK_eRoveTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
CREATE TRIGGER [dbo].[treRoveTranDtlLog] ON dbo.eRoveTranDtl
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
        	SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'付款人/收款人/匯款人姓名', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wRelName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'票據號碼 #', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wTicketRefNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'銀行名稱/其他館之籌碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wBankConc';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'資金種類', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wTenderType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A-U', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wTranType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Key to join RoveTran', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTranDtl', @level2type = N'COLUMN', @level2name = N'wTranNo';

