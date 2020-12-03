CREATE TABLE [dbo].[eOperateTranDtlSection]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSectionNo] [int] NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wOpenBalance] [numeric] (18, 4) NULL,
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wMutiplyPercentage] [numeric] (18, 4) NOT NULL,
[wCapitalTempSMSStr] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroduceRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatusSMS] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranDtlSection_wStatusSMS] DEFAULT ('0'),
[wOpenAmountStr] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOrgCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOperateTranDtlSection_wOrgCapital] DEFAULT ('0'),
[wCompCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOperateTranDtlSection_wCompCapital] DEFAULT ('0')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treOperateTranDtlSectionLog] ON [dbo].[eOperateTranDtlSection]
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
            	RowID, null, null, null, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, null, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eOperateTranDtlSection] ADD CONSTRAINT [PK_eOperateTranDtlSection] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtlSection_01] ON [dbo].[eOperateTranDtlSection] ([wOperateTranDtlRID]) INCLUDE ([wCapital], [wCurDateTime], [wRolling], [wSectionNo], [wStatusSMS], [wUpdBy], [wUpdDt], [wWinLoss]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtlSection_02] ON [dbo].[eOperateTranDtlSection] ([wOperateTranRID]) ON [OLTP_DFG]
GO
