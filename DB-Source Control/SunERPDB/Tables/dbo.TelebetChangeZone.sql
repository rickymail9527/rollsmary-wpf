CREATE TABLE [dbo].[TelebetChangeZone]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[FromZoneCD] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ToZoneCD] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_TableCheckOutAmt] DEFAULT ((0)),
[SwitchZoneCount] [int] NOT NULL CONSTRAINT [DF_TelebetChangeZone_SwitchZoneCount] DEFAULT ((1)),
[FundInCAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_FundInCAmt] DEFAULT ((0)),
[FundInMAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_FundInMAmt] DEFAULT ((0)),
[FundOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_CapitalAmt1] DEFAULT ((0)),
[WinlossAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_WinlossAmt] DEFAULT ((0)),
[BetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_BetAmt] DEFAULT ((0)),
[RollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_RollingAmt] DEFAULT ((0)),
[CapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_CapitalAmt] DEFAULT ((0)),
[CapitalCAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_CapitalCAmt] DEFAULT ((0)),
[CapitalMAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_CapitalMAmt] DEFAULT ((0)),
[CapitalWCAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_WithdrawalCapital] DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetChangeZone_Tips] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetChangeZone] ON [dbo].[TelebetChangeZone]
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
            (SELECT RowID FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[TelebetChangeZone] ADD CONSTRAINT [PK_TelebetChangeZone] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'累計本金', 'SCHEMA', N'dbo', 'TABLE', N'TelebetChangeZone', 'COLUMN', N'FundOutAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'水錢', 'SCHEMA', N'dbo', 'TABLE', N'TelebetChangeZone', 'COLUMN', N'Tips'
GO
