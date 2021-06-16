CREATE TABLE [dbo].[eOperateCompCredit] (
    [RowID]           BIGINT          NOT NULL,
    [wOperateCompRID] BIGINT          CONSTRAINT [DF__eOperateCompCredit__wOperateCompRID] DEFAULT ((0)) NOT NULL,
    [wPeriodCodeIn]   VARCHAR (14)    NOT NULL,
    [wDate]           DATE            NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCredit]         NUMERIC (18, 4) CONSTRAINT [DF__eOperateCompCredit__wCredit] DEFAULT ((0)) NOT NULL,
    [wCreditBal]      NUMERIC (18, 4) CONSTRAINT [DF__eOperateCompCredit__wCreditBal] DEFAULT ((0)) NOT NULL,
    [wStatus]         CHAR (1)        CONSTRAINT [DF__eOperateCompCredit__wStatus] DEFAULT ('') NOT NULL,
    [wCurrCode]       VARCHAR (3)     NULL,
    [wFxRate]         NUMERIC (12, 6) NULL,
    [wCreditHKD]      NUMERIC (18, 4) CONSTRAINT [DF__eOperateCompCredit__wCreditHKD] DEFAULT ((0)) NULL,
    [wCreditBalHKD]   NUMERIC (18, 4) CONSTRAINT [DF__eOperateCompCredit__wCreditBalHKD] DEFAULT ((0)) NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRemark]         NVARCHAR (500)  NULL,
    [wOperateTranRID] BIGINT          NULL,
    CONSTRAINT [PK__eOperateCompCredit__RowID] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


















GO



GO
CREATE NONCLUSTERED INDEX [PI_eOperateCompCredit_Status]
    ON [dbo].[eOperateCompCredit]([wStatus] ASC);


GO
CREATE TRIGGER [dbo].[treOperateCompCreditLog] ON [dbo].[eOperateCompCredit]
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
        	SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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