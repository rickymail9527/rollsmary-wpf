CREATE TABLE [dbo].[eTelebetTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTran_wShift] DEFAULT ('4'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTran_wAgentCodeIn] DEFAULT (''),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTran_wCustomerRid] DEFAULT ((0)),
[wTelbTranVer] [int] NOT NULL,
[wSessionID] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTran_wSessionID] DEFAULT ((0)),
[wRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTran_wRollTranRid] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTran_wCurrCode] DEFAULT ('HKD'),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTran_wChipCode] DEFAULT (''),
[wTotRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTran_wTotRollingAmt] DEFAULT ((0)),
[wTotWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTran_wTotWinLoss] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSysStage] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetTran_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTran_wRatio] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranLog] ON [dbo].[eTelebetTran]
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
ALTER TABLE [dbo].[eTelebetTran] ADD CONSTRAINT [PK_eTelebetTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTran_03] ON [dbo].[eTelebetTran] ([wCustomerRid], [wStatus]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTran01] ON [dbo].[eTelebetTran] ([wSessionID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTran02] ON [dbo].[eTelebetTran] ([wSysStage]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'佔成 (B數) 的佔成比例', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTran', 'COLUMN', N'wRatio'
GO
EXEC sp_addextendedproperty N'MS_Description', N'電投系投交過來既 場次惟一碼', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTran', 'COLUMN', N'wSessionID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'''O=Open C=Close''', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTran', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'''v1
101 = 買碼要求未確認
102 = Rollsmary 買確要求已確認
103 = Call SCM 快速存入 
104 = Rollsmary 買碼成功
105 = Call SCM 買碼成功
108 = 客人離場

v2 
201 = 資金存入未確認 
202 = 資金存入確認
203 = 凍結及資金比例未確認 
204 = 凍結及資金比例確認
208 = 客人離場 + 交收轉碼
209 = 交易成功''', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTran', 'COLUMN', N'wSysStage'
GO
EXEC sp_addextendedproperty N'MS_Description', N'V1 = 電投, V2 = 好易投', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTran', 'COLUMN', N'wTelbTranVer'
GO
