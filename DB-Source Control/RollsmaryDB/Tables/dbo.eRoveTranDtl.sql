CREATE TABLE [dbo].[eRoveTranDtl]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wDate] [date] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wAgentCodeIn] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTenderType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eRoveTranDtl_wAmountHKD] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wCurrCode] DEFAULT (''),
[wFxRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eRoveTranDtl_wFxRate] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eRoveTranDtl_wAmount] DEFAULT ((0)),
[wCountry] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBankConc] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTicketRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wRelName] DEFAULT (''),
[wXBR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wXBR] DEFAULT ('N'),
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wRefTable] DEFAULT (''),
[wRefRIDs] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wRefRIDs] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAuthBy] [bigint] NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wIsVoid] DEFAULT ('N'),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoveTranDtl_wRemark] DEFAULT ('')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRoveTranDtlLog] ON [dbo].[eRoveTranDtl]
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
        	SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
GO
ALTER TABLE [dbo].[eRoveTranDtl] ADD CONSTRAINT [PK_eRoveTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eRoveTranDtl_01] ON [dbo].[eRoveTranDtl] ([wTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'銀行名稱/其他館之籌碼', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wBankConc'
GO
EXEC sp_addextendedproperty N'MS_Description', N'付款人/收款人/匯款人姓名', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wRelName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'資金種類', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wTenderType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'票據號碼 #', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wTicketRefNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Key to join RoveTran', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wTranNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A-U', 'SCHEMA', N'dbo', 'TABLE', N'eRoveTranDtl', 'COLUMN', N'wTranType'
GO
