CREATE TABLE [dbo].[eCounterBalAudit] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    NOT NULL,
    [wDate]              DATE            NOT NULL,
    [wShift]             CHAR (1)        NOT NULL,
    [wLineGrp]           NVARCHAR (10)   CONSTRAINT [DF__tmp_ms_xx__wLine__32CEB022] DEFAULT ('') NULL,
    [wCashAmt]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCashChipAmt]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wNNChipAmt]         NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wNNChipForeignAmt]  NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wPromissoryNoteAmt] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBalToBeSettledAmt] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]             BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wType]              CHAR (1)        NULL,
    [wCurrCode]          VARCHAR (3)     NULL,
    [wFxRate]            NUMERIC (12, 6) NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO



GO
CREATE NONCLUSTERED INDEX [PI_eCounterBalAudit01]
    ON [dbo].[eCounterBalAudit]([wCompNo] ASC, [wCageCodeIn] ASC, [wDate] ASC, [wShift] ASC, [wLineGrp] ASC);


GO
CREATE TRIGGER [dbo].[treCounterBalAuditLog] ON [dbo].[eCounterBalAudit]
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
        	SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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