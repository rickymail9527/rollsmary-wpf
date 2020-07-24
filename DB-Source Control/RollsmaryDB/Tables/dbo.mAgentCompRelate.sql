CREATE TABLE [dbo].[mAgentCompRelate]
(
[wCompNo] [int] NOT NULL,
[wShareGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCompRelate_wStatus] DEFAULT ('A'),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentCompRelate_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsCompRelate] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsDefault] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsWithOutDnLine] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCompRelate_wIsAllowDnLine] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[trmAgentCompRelateLog] ON [dbo].[mAgentCompRelate]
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
        	@sShareGrp			NVARCHAR(10),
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
            	NULL AS RowID, wCompNo, NULL AS wCageCodeIn, wAgentCodeIn, NULL AS wUpdBy, wUpdDt, 
                (SELECT * FROM inserted FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	NULL AS RowID, wCompNo, NULL AS wCageCodeIn, wAgentCodeIn, NULL AS wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted FOR XML AUTO) AS wContentOld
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
ALTER TABLE [dbo].[mAgentCompRelate] ADD CONSTRAINT [PK_mAgentCompRelate] PRIMARY KEY CLUSTERED  ([wCompNo], [wShareGrp], [wAgentCodeIn]) ON [OLTP_DFG]
GO
