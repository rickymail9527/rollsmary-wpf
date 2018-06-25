CREATE TABLE [dbo].[mAgentLevel] (
    [RowID]            BIGINT       NOT NULL,
    [wAgentCodeIn]     VARCHAR (14) NOT NULL,
    [wAgentLevel]      INT          NOT NULL,
    [wLvlAgentCodeIn]  VARCHAR (14) NOT NULL,
    [wType]            VARCHAR (10) NULL,
    [wEffectYearMth]   VARCHAR (6)  CONSTRAINT [DF__tmp_ms_xx__wEffe__405C1EBC] DEFAULT ('') NULL,
    [wExpireYearMth]   VARCHAR (6)  CONSTRAINT [DF__tmp_ms_xx__wExpi__415042F5] DEFAULT ('') NULL,
    [wIsShareGrp]      CHAR (1)     CONSTRAINT [DF_mAgentLevel_wIsShareGrp] DEFAULT ('N') NULL,
    [wShareLevel]      INT          NULL,
    [wGroupHasCapital] BIT          CONSTRAINT [DF__mAgentLev__wGrou__1B02DEE0] DEFAULT ((0)) NULL,
    CONSTRAINT [mAgentLevel_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO



GO



GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PK_Agent_Level]
    ON [dbo].[mAgentLevel]([wEffectYearMth] ASC, [wExpireYearMth] ASC)
    INCLUDE([wAgentCodeIn], [wLvlAgentCodeIn]);


GO
CREATE NONCLUSTERED INDEX [PK_Agent]
    ON [dbo].[mAgentLevel]([wAgentCodeIn] ASC, [wLvlAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel02]
    ON [dbo].[mAgentLevel]([wIsShareGrp] ASC, [wEffectYearMth] ASC, [wExpireYearMth] ASC)
    INCLUDE([wAgentCodeIn], [wShareLevel]);


GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel01]
    ON [dbo].[mAgentLevel]([wEffectYearMth] ASC, [wExpireYearMth] ASC)
    INCLUDE([wAgentCodeIn], [wAgentLevel], [wLvlAgentCodeIn], [wShareLevel]);


GO
CREATE NONCLUSTERED INDEX [mAgentLevel_idx]
    ON [dbo].[mAgentLevel]([wLvlAgentCodeIn] ASC);


GO
CREATE TRIGGER [dbo].[trmAgentLevelLog] ON [dbo].[mAgentLevel]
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
            	RowID, wAgentCodeIn, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wAgentCodeIn, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog null, null, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, 0, @sNow
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END