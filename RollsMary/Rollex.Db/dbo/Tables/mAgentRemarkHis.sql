CREATE TABLE [dbo].[mAgentRemarkHis] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT             CONSTRAINT [DF__tmp_ms_xx__wComp__207AF5BD] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]     VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wCage__216F19F6] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wAgen__22633E2F] DEFAULT ('') NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wForCompNo]      INT             NULL,
    [wRemark]         NVARCHAR (2000) CONSTRAINT [DF__tmp_rg_xx__wRema__2B2CC303] DEFAULT ('') NOT NULL,
    [wLocation]       NVARCHAR (200)  CONSTRAINT [DF__tmp_rg_xx__wLoca__2C20E73C] DEFAULT ('') NOT NULL,
    [wImportance]     SMALLINT        CONSTRAINT [DF__tmp_ms_xx__wImpo__2633CF13] DEFAULT ((0)) NOT NULL,
    [wExpireDatetime] DATETIME2 (7)   NULL,
    [wCrtBy]          BIGINT          CONSTRAINT [DF__tmp_ms_xx__wCrtB__2727F34C] DEFAULT ((0)) NOT NULL,
    [wUserLineGrp]    NVARCHAR (10)   CONSTRAINT [DF__tmp_ms_xx__wUser__281C1785] DEFAULT ('') NOT NULL,
    [wType]           VARCHAR (10)    CONSTRAINT [DF__tmp_ms_xx__wType__29103BBE] DEFAULT ('') NOT NULL,
    [wUpdBy]          BIGINT          NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCrtDept]        VARCHAR (30)    NULL,
    [wForFunction]    VARCHAR (200)   DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mAgentRemarkHis] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);






















GO



GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'mLookup.wType = ''REMARK_FOR_FUNC''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentRemarkHis', @level2type = N'COLUMN', @level2name = N'wForFunction';


GO
CREATE NONCLUSTERED INDEX [PI_mAgentRemarkHis01]
    ON [dbo].[mAgentRemarkHis]([wAgentCodeIn] ASC, [wForCompNo] ASC, [wExpireDatetime] ASC, [wLocation] ASC);


GO
CREATE TRIGGER [dbo].[trmAgentRemarkHisLog] ON [dbo].[mAgentRemarkHis]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END