CREATE TABLE [dbo].[mTeam] (
    [RowID]        BIGINT        NOT NULL,
    [wName]        NVARCHAR (40) NOT NULL,
    [wDeptRID]     BIGINT        CONSTRAINT [DF_mTeam_wDeptRID] DEFAULT ((0)) NOT NULL,
    [wCreateDt]    DATETIME2 (7) CONSTRAINT [DF_mTeam_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]      CHAR (1)      NOT NULL,
    [wUpdBy]       BIGINT        CONSTRAINT [DF_mTeam_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]       DATETIME2 (7) CONSTRAINT [DF_mTeam_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wYearMth]     VARCHAR (6)   CONSTRAINT [DF_mTeam_wYearMth] DEFAULT ('') NOT NULL,
    [wOrgRID]      BIGINT        CONSTRAINT [DF_mTeam_wOrgRID] DEFAULT ((0)) NOT NULL,
    [wGroupID]     NVARCHAR (50) CONSTRAINT [DF_mTeam_wGroupID] DEFAULT ('') NOT NULL,
    [wSunPeopleID] VARCHAR (50)  CONSTRAINT [DF_mTeam_wSunPeopleID] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mTeam] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);










GO
CREATE TRIGGER [dbo].[trmTeamLog] ON dbo.mTeam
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
            	RowID, '', '', '', wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, '', '', '', wUpdBy, wUpdDt, 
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Empty String = Current', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mTeam', @level2type = N'COLUMN', @level2name = N'wYearMth';


GO
CREATE NONCLUSTERED INDEX [PI_mTeam01]
    ON [dbo].[mTeam]([wYearMth] ASC, [wStatus] ASC, [wOrgRID] ASC)
    ON [PRIMARY];


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mTeam', @level2type = N'COLUMN', @level2name = N'wSunPeopleID';

