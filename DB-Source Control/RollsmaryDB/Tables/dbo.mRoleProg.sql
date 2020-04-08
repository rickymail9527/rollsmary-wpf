CREATE TABLE [dbo].[mRoleProg]
(
[wRoleRid] [bigint] NOT NULL CONSTRAINT [DF__mRoleProg__wRole__4CACE708] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProgCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAdd] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpd] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDel] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExp] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPnt] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime] NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trmRoleProgLog] ON [dbo].[mRoleProg]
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
    	    @sRoleRid			BIGINT,
			@sRoleCd			varchar(15),
			@sProgCd			varchar(30),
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
        	SELECT wRoleRid, wCompNo, wCageCodeIn, wProgCd, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT wRoleRid, wCompNo, wCageCodeIn, wProgCd, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRoleRid, @sCompNo, @sCageCodeIn, @sProgCd, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE wRoleRid = @sRoleRid And wProgCd = @sProgCd FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE wRoleRid = @sRoleRid And wProgCd = @sProgCd FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, '', @sRoleRid, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRoleRid, @sCompNo, @sCageCodeIn, @sProgCd, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END


GO
ALTER TABLE [dbo].[mRoleProg] ADD CONSTRAINT [mRoleProg_PK] PRIMARY KEY CLUSTERED  ([wRoleRid], [wRoleCd], [wProgCd]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
