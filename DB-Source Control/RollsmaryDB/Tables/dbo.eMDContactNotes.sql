CREATE TABLE [dbo].[eMDContactNotes]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eMDContactNotes_wCompNo] DEFAULT ((0)),
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wRollTranNo] DEFAULT ('0'),
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wAuthIdentity] DEFAULT (''),
[wContactRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOnSiteContactBy] [bigint] NOT NULL,
[wOnSiteRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wOnSiteRemark] DEFAULT (''),
[wIsValid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wIsValid] DEFAULT ('N'),
[wFollowBy] [bigint] NOT NULL,
[wFollowDt] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wMDAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOnSiteContactDt] [datetime2] NULL,
[wOnSiteContactInputType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFollowInputType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsValidGPS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefRID] [bigint] NOT NULL CONSTRAINT [D_eMDContactNotes_wRefRowID] DEFAULT ((0)),
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_eMDContactNotes_wRefTable] DEFAULT (''),
[wIsAbsent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wIsAbsent] DEFAULT ('N'),
[wAbsentRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wAbsentRemark] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treMDContactNotesLog] ON [dbo].[eMDContactNotes]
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
            	RowID, 0, '', '', wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, 0, '', '', wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eMDContactNotes] ADD CONSTRAINT [PK_eMDContactNotes] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eMDContactNotes_02] ON [dbo].[eMDContactNotes] ([wRollTranNo]) INCLUDE ([wFollowBy], [wOnSiteContactBy])
GO
CREATE NONCLUSTERED INDEX [PI_eMDContactNotes_01] ON [dbo].[eMDContactNotes] ([wUpdDt]) INCLUDE ([wFollowBy], [wOnSiteContactBy], [wRollTranNo])
GO
