CREATE TABLE [dbo].[mCurrencyPeriod] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             CONSTRAINT [DF__mCurrency__wComp__4E88ABD4] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]   VARCHAR (14)    CONSTRAINT [DF__mCurrency__wCage__4F7CD00D] DEFAULT ('') NOT NULL,
    [wCurrCode]     VARCHAR (3)     CONSTRAINT [DF__mCurrency__wCurrCode] DEFAULT ('') NOT NULL,
    [wPeriodCodeIn] VARCHAR (14)    NULL,
    [wFxRate]       NUMERIC (12, 6) CONSTRAINT [DF__mCurrency__wFxRa__52593CB8] DEFAULT ((0)) NULL,
    [wFxRateDivide] NUMERIC (12, 6) NULL,
    [wToCurrCode]   VARCHAR (3)     NULL,
    [wYearMth]      VARCHAR (6)     NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wType]         VARCHAR (10)    NULL,
    [wDate]         DATE            NULL,
    CONSTRAINT [PK__mCurrencyPeriod__4D94879B] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
























GO

GO
CREATE NONCLUSTERED INDEX [PI_mCurrencyPeriod01]
    ON [dbo].[mCurrencyPeriod]([wType] ASC, [wToCurrCode] ASC, [wDate] ASC)
    INCLUDE([wCurrCode], [wFxRate], [wFxRateDivide]);


GO
CREATE TRIGGER [dbo].[trmCurrencyPeriodLog] ON [dbo].[mCurrencyPeriod]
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
            	RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt, 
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
CREATE UNIQUE NONCLUSTERED INDEX [PI_mCurrenctPeriod02]
    ON [dbo].[mCurrencyPeriod]([wType] ASC, [wYearMth] ASC, [wDate] ASC, [wCurrCode] ASC, [wToCurrCode] ASC)
    ON [PRIMARY];

