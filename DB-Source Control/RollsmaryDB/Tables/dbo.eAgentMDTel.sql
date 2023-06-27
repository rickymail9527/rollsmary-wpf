CREATE TABLE [dbo].[eAgentMDTel]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wSeq] [int] NOT NULL CONSTRAINT [DF_eAgentMDTel_wSeq] DEFAULT ((0)),
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelation] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treAgentMDTelLog] ON [dbo].[eAgentMDTel]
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
        	SELECT RowID FROM inserted 
            UNION
            (SELECT RowID FROM deleted 
			WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eAgentMDTel] ADD CONSTRAINT [PK__eAgentMD__FFEE7451828E390C] PRIMARY KEY CLUSTERED ([RowID])
GO
DENY SELECT ([wDialCode]) ON [dbo].[eAgentMDTel] TO [ITUser]
GO
DENY SELECT ([wTel]) ON [dbo].[eAgentMDTel] TO [ITUser]
GO
DENY SELECT ([wCountryCode]) ON [dbo].[eAgentMDTel] TO [ITUser]
GO
DENY SELECT ([wDialCode]) ON [dbo].[eAgentMDTel] TO [ITUserSU]
GO
DENY SELECT ([wTel]) ON [dbo].[eAgentMDTel] TO [ITUserSU]
GO
DENY SELECT ([wCountryCode]) ON [dbo].[eAgentMDTel] TO [ITUserSU]
GO
DENY SELECT ([wDialCode]) ON [dbo].[eAgentMDTel] TO [MDReportViewer]
GO
DENY SELECT ([wTel]) ON [dbo].[eAgentMDTel] TO [MDReportViewer]
GO
DENY SELECT ([wCountryCode]) ON [dbo].[eAgentMDTel] TO [MDReportViewer]
GO
DENY SELECT ([wDialCode]) ON [dbo].[eAgentMDTel] TO [VIPReportViewer]
GO
DENY SELECT ([wTel]) ON [dbo].[eAgentMDTel] TO [VIPReportViewer]
GO
DENY SELECT ([wCountryCode]) ON [dbo].[eAgentMDTel] TO [VIPReportViewer]
GO
