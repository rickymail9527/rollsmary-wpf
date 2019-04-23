CREATE TABLE [dbo].[mRoleProg] (
    [wRoleRid]    BIGINT       DEFAULT ((0)) NOT NULL,
    [wCompNo]     INT          NOT NULL,
    [wCageCodeIn] VARCHAR (14) NOT NULL,
    [wRoleCd]     VARCHAR (15) NOT NULL,
    [wProgCd]     VARCHAR (30) NOT NULL,
    [wAdd]        VARCHAR (2)  NOT NULL,
    [wUpd]        VARCHAR (2)  NOT NULL,
    [wDel]        VARCHAR (2)  NOT NULL,
    [wExp]        VARCHAR (2)  NOT NULL,
    [wPnt]        VARCHAR (2)  NOT NULL,
    [wCrtBy]      BIGINT       NULL,
    [wCrtDt]      DATETIME     NULL,
    [wUpdBy]      BIGINT       NULL,
    [wUpdDt]      DATETIME     NULL,
    CONSTRAINT [mRoleProg_PK] PRIMARY KEY CLUSTERED ([wRoleRid] ASC, [wRoleCd] ASC, [wProgCd] ASC) WITH (DATA_COMPRESSION = PAGE)
);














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