CREATE TABLE [dbo].[mAgentLevel]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentLevel] [int] NOT NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentLev__wEffe__33F647D7] DEFAULT (''),
[wExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentLev__wExpi__34EA6C10] DEFAULT (''),
[wIsShareGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentLev__wIsSh__35DE9049] DEFAULT ('N'),
[wShareLevel] [int] NULL,
[wGroupHasCapital] [bit] NULL CONSTRAINT [DF__mAgentLev__wGrou__36D2B482] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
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

GO
ALTER TABLE [dbo].[mAgentLevel] ADD CONSTRAINT [mAgentLevel_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PK_Agent] ON [dbo].[mAgentLevel] ([wAgentCodeIn], [wLvlAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PK_Agent_Level] ON [dbo].[mAgentLevel] ([wEffectYearMth], [wExpireYearMth]) INCLUDE ([wAgentCodeIn], [wLvlAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel01] ON [dbo].[mAgentLevel] ([wEffectYearMth], [wExpireYearMth]) INCLUDE ([wAgentCodeIn], [wAgentLevel], [wLvlAgentCodeIn], [wShareLevel]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel04] ON [dbo].[mAgentLevel] ([wExpireYearMth]) INCLUDE ([wAgentCodeIn], [wAgentLevel], [wLvlAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel02] ON [dbo].[mAgentLevel] ([wIsShareGrp], [wEffectYearMth], [wExpireYearMth]) INCLUDE ([wAgentCodeIn], [wShareLevel]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgentLevel_idx] ON [dbo].[mAgentLevel] ([wLvlAgentCodeIn], [wAgentCodeIn]) INCLUDE ([wExpireYearMth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentLevel03] ON [dbo].[mAgentLevel] ([wLvlAgentCodeIn], [wEffectYearMth], [wExpireYearMth]) INCLUDE ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
