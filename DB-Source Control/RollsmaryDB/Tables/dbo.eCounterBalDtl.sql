CREATE TABLE [dbo].[eCounterBalDtl]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCounterB__wComp__35A9861F] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wCage__369DAA58] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wTran__3791CE91] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCounterB__wCurD__3885F2CA] DEFAULT ([dbo].[fnUTC8Now]()),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wItem__397A1703] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wChip__3A6E3B3C] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCounterB__wAmou__3B625F75] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCounterB__wUpdD__3C5683AE] DEFAULT ([dbo].[fnUTC8Now]()),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wPeri__3D4AA7E7] DEFAULT (''),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wRema__3E3ECC20] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL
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
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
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
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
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
ALTER TABLE [dbo].[eCounterBalDtl] ADD CONSTRAINT [PK__eCounterBalDtl__0C50D423] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCounterBalDtl01] ON [dbo].[eCounterBalDtl] ([wCompNo], [wCageCodeIn], [wTranNo], [wItemCode]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
