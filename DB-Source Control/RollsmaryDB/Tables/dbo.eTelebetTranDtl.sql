CREATE TABLE [dbo].[eTelebetTranDtl]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wCageCodeIn] DEFAULT (''),
[wTelebetTranRid] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetTranlDtl_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount] DEFAULT ((0)),
[wAmount_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount_C] DEFAULT ((0)),
[wAmount_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount_S] DEFAULT ((0)),
[wAmount_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount_I] DEFAULT ((0)),
[wAmount_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount_CI] DEFAULT ((0)),
[wAmount_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAmount_MI] DEFAULT ((0)),
[wSysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wSysStatus] DEFAULT ('O=Open C=Close'),
[wResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHoldRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wHoldRefNo] DEFAULT (''),
[wBPlayRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wBPlayRefNo] DEFAULT (''),
[wIOUGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wIOURefNo] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wGuid] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentTotCustCurTableBal_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAgentTotCustCurTableBal] DEFAULT ((0)),
[wAgentTotCustCurTableBal_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAgentTotCustCurTableBal_CNY] DEFAULT ((0)),
[wAgentTotCustCurTableBal_PHP] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wAgentTotCustCurTableBal_PHP] DEFAULT ((0)),
[wWithdrawal_Capital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wWithdrawalCapital] DEFAULT ((0)),
[wWithdrawal_Win] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wWithdrawalWin] DEFAULT ((0)),
[wRefRid] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wRefRid] DEFAULT ((0)),
[wCustCurTableBal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranDtl_wCustCurTableBal] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranDtlLog] ON [dbo].[eTelebetTranDtl]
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
ALTER TABLE [dbo].[eTelebetTranDtl] ADD CONSTRAINT [PK_eTelebetTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranDtl05] ON [dbo].[eTelebetTranDtl] ([wBPlayRefNo]) INCLUDE ([wTelebetTranRid]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranDtl02] ON [dbo].[eTelebetTranDtl] ([wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranDtl01] ON [dbo].[eTelebetTranDtl] ([wTelebetTranRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranDtl04] ON [dbo].[eTelebetTranDtl] ([wTelebetTranRid], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranDtl03] ON [dbo].[eTelebetTranDtl] ([wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Table Balance', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranDtl', 'COLUMN', N'wCustCurTableBal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"資金存入" = ''FUNG_IN''
"資金提取" = ''FUNG_OUT''
"轉碼交收" = ''ROLLING''
"離場" = ''PLAY_EXIT''
"交易" = ''EXCHANGE''', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranDtl', 'COLUMN', N'wType'
GO
