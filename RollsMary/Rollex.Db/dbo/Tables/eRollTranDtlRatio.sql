CREATE TABLE [dbo].[eRollTranDtlRatio] (
    [RowID]         BIGINT          NOT NULL,
    [wReferRID]     BIGINT          NOT NULL,
    [wRollTypeCode] VARCHAR (5)     NOT NULL,
    [wRollInput]    NUMERIC (18, 4) NULL,
    [wRollRatio]    NUMERIC (18, 4) NULL,
    [wRatio]        NUMERIC (18, 4) NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME2 (7)   CONSTRAINT [DF__eRollTran__wUpdD__7240C06F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [eRollTranDtlRatio_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);






















GO



GO







GO



GO

GO



GO



GO



GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CASH/CAPITAL/IOU/CIOU', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTranDtlRatio', @level2type = N'COLUMN', @level2name = N'wRollTypeCode';


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlRatio02]
    ON [dbo].[eRollTranDtlRatio]([wRollRatio] ASC)
    INCLUDE([wReferRID], [wRollTypeCode]) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE UNIQUE NONCLUSTERED INDEX [eRollTranDtlRatio_idx]
    ON [dbo].[eRollTranDtlRatio]([wReferRID] ASC, [wRollTypeCode] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treRollTranDtlRatioLog] ON [dbo].[eRollTranDtlRatio]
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
        	@sTableName			NVARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(20),
	        @sAgentCodeIn		VARCHAR(20),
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
        	SELECT RowID, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog null, null, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END