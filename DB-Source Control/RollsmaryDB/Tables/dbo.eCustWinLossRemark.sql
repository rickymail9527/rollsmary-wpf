CREATE TABLE [dbo].[eCustWinLossRemark]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wRemarkType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmt] [numeric] (18, 4) NOT NULL,
[wAmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeqNo] [smallint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wUpdD__480696CE] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wIsAddCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossRemark_wIsAddCapital] DEFAULT ('N'),
[wInputType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossRemark_wInputTyp] DEFAULT ('')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[treCustWinLossRemark] ON [dbo].[eCustWinLossRemark]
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
        	SELECT RowID, 0, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog null, null, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END



GO
ALTER TABLE [dbo].[eCustWinLossRemark] ADD CONSTRAINT [PK__eCustWin__FFEE74512361C10B] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossRemark02] ON [dbo].[eCustWinLossRemark] ([wCustWinLossTranRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossRemark01] ON [dbo].[eCustWinLossRemark] ([wRemarkType], [wIsAddCapital]) INCLUDE ([wAmt], [wCustWinLossTranRID], [wDate]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
