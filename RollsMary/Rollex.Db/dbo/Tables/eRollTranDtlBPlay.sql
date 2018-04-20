CREATE TABLE [dbo].[eRollTranDtlBPlay] (
    [RowID]            BIGINT        IDENTITY (1, 1) NOT NULL,
    [wTranNo]          VARCHAR (14)  NOT NULL,
    [wReferRID]        BIGINT        NOT NULL,
    [wBPlayTranRefNo]  VARCHAR (20)  NOT NULL,
    [wBPlayTranDtlRID] BIGINT        NOT NULL,
    [wUpdBy]           BIGINT        NOT NULL,
    [wUpdDt]           DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eRollTranDtlBPlay] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
);


















GO
CREATE TRIGGER [dbo].[treRollTranDtlBPlayLog] ON [dbo].[eRollTranDtlBPlay]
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
            	RowID, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog null, null, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt

            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END

        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlBPlay02]
    ON [dbo].[eRollTranDtlBPlay]([wBPlayTranRefNo] ASC)
    INCLUDE([wBPlayTranDtlRID], [wTranNo])
    ON [PRIMARY];


GO
CREATE CLUSTERED INDEX [PI_eRollTranDtlBPlay01]
    ON [dbo].[eRollTranDtlBPlay]([wTranNo] ASC)
    ON [PRIMARY];

