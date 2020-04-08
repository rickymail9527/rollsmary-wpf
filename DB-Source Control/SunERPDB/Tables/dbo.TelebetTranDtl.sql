CREATE TABLE [dbo].[TelebetTranDtl]
(
[RowID] [bigint] NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[TelbTranVer] [int] NOT NULL CONSTRAINT [DF_TelebetTranDtl_TelbTranVer] DEFAULT ((0)),
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitDate] [date] NOT NULL CONSTRAINT [DF_TelebetTranDtl_PitDate] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranDtl_PitYear] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranDtl_PitMonth] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL,
[ActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wType] DEFAULT (''),
[Amount] [numeric] (18, 4) NOT NULL,
[AmountC] [numeric] (18, 4) NOT NULL,
[AmountS] [numeric] (18, 4) NOT NULL,
[AmountI] [numeric] (18, 4) NOT NULL,
[AmountCI] [numeric] (18, 4) NOT NULL,
[AmountMI] [numeric] (18, 4) NOT NULL,
[TotAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmount] DEFAULT ((0)),
[TotAmountC] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmountC] DEFAULT ((0)),
[TotAmountS] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmountS] DEFAULT ((0)),
[TotAmountI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmountI] DEFAULT ((0)),
[TotAmountCI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmountCI] DEFAULT ((0)),
[TotAmountMI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDtl_TotAmountMI] DEFAULT ((0)),
[WithdrawalCapital] [numeric] (18, 4) NOT NULL,
[WithdrawalWin] [numeric] (18, 4) NOT NULL,
[SysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRID] [bigint] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[ReservedBy] [bigint] NOT NULL CONSTRAINT [DF_TelebetTranDtl_ReservedBy] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranDtl] ON [dbo].[TelebetTranDtl]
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
        	SELECT RowID, CompNo, CageCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, CompNo, CageCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetTranDtl] ADD CONSTRAINT [PK_TelebetTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_TeleteTranDtl01] ON [dbo].[TelebetTranDtl] ([ActionType], [SysStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_TelebetTranDtl02] ON [dbo].[TelebetTranDtl] ([ActionType], [TelbTranVer], [UpdDT]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'電投單明細, 主要是給帳房的操作使用, 記錄變動的流水資料', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDtl', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'FUND_IN = 點數存入
FUND_IN_REQUEST = 存入要求
FUND_OUT_REQUEST = 提取要求
FUND_OUT_SUCCESS = 提取完成
PLAY_EXIT = 客人離場
TRANSFER_FUND_IN = 點數轉入
TRANSFER_FUND_OUT = 點數轉出
EXCHANGE = 交易完成
ROLLBACK_EXCHANGE = 取消交易', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDtl', 'COLUMN', N'ActionType'
GO
