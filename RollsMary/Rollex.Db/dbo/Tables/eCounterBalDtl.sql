CREATE TABLE [dbo].[eCounterBalDtl] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             CONSTRAINT [DF__eCounterB__wComp__0D44F85C] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]   VARCHAR (14)    CONSTRAINT [DF__eCounterB__wCage__0E391C95] DEFAULT ('') NOT NULL,
    [wTranNo]       VARCHAR (14)    CONSTRAINT [DF__eCounterB__wTran__0F2D40CE] DEFAULT ('') NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wItemCode]     VARCHAR (15)    CONSTRAINT [DF__eCounterB__wItem__10216507] DEFAULT ('') NOT NULL,
    [wChipCode]     VARCHAR (10)    CONSTRAINT [DF__eCounterB__wChip__11158940] DEFAULT ('') NOT NULL,
    [wAmount]       NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wAmou__1209AD79] DEFAULT ((0)) NOT NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPeriodCodeIn] VARCHAR (14)    CONSTRAINT [DF__eCounterB__wPeri__2025F002] DEFAULT ('') NULL,
    [wRemark]       NVARCHAR (100)  DEFAULT ('') NULL,
    [wCurrCode]     VARCHAR (3)     NULL,
    [wFxRate]       NUMERIC (12, 6) NULL,
    CONSTRAINT [PK__eCounterBalDtl__0C50D423] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);




















GO



GO

GO

GO
CREATE NONCLUSTERED INDEX [PI_eCounterBalDtl01]
    ON [dbo].[eCounterBalDtl]([wCompNo] ASC, [wCageCodeIn] ASC, [wTranNo] ASC, [wItemCode] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treCounterBalDtlLog] ON [dbo].[eCounterBalDtl]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, '', @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO


CREATE TRIGGER [dbo].[treCounterBalDtlInsert] ON [dbo].[eCounterBalDtl]
WITH EXECUTE AS CALLER
INSTEAD OF INSERT
AS
BEGIN
	UPDATE 
    	cba
    SET
        cba.wBalToBeSettledAmt = cba.wBalToBeSettledAmt + i.wAmount
    FROM
    	eCounterBalAudit cba
    INNER JOIN
    	(SELECT wTranNo, SUM(wAmount) AS wAmount FROM Inserted WHERE wItemCode='BALTOBE' GROUP BY wTranNo) i ON cba.RowId = CAST(i.wTranNo AS BIGINT)   
    
	insert into eCounterBalDtl select * from Inserted
    
    
END
GO
CREATE TRIGGER [dbo].[treCounterBalDtlDelete] ON [dbo].[eCounterBalDtl]
WITH EXECUTE AS CALLER
INSTEAD OF DELETE
AS
BEGIN
	UPDATE 
    	cba
    SET
        cba.wBalToBeSettledAmt = cba.wBalToBeSettledAmt - i.wAmount
    FROM
    	eCounterBalAudit cba
    INNER JOIN
    	(SELECT wTranNo, SUM(wAmount) AS wAmount FROM deleted WHERE wItemCode='BALTOBE' GROUP BY wTranNo) i ON cba.RowId = CAST(i.wTranNo AS BIGINT)   
    
	delete eCounterBalDtl where rowid in (select rowid from deleted)
END