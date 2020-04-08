CREATE TABLE [dbo].[TelebetTran]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CageDate] [date] NOT NULL,
[CageShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_wShift] DEFAULT ('4'),
[PitDate] [date] NOT NULL CONSTRAINT [DF_TelebetTran_PitDate] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_PitYear] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_PitMonth] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL,
[CheckOutDT] [datetime2] NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_wAgentCodeIn] DEFAULT (''),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_TelebetTran_wCustomerRid] DEFAULT ((0)),
[TelbTranVer] [int] NOT NULL CONSTRAINT [DF_TelebetTran_wTelbTranVer] DEFAULT ((0)),
[AdmissionID] [bigint] NOT NULL CONSTRAINT [DF_TelebetTran_wSessionID] DEFAULT ((0)),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_wCurrCode] DEFAULT (''),
[Ratio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTran_wRatio] DEFAULT ((0)),
[IsSCGunner] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_IsSCGunner] DEFAULT ('N'),
[SysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_wStatus] DEFAULT ('O'),
[SysStage] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_wSysStage] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTran_UUID] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTran] ON [dbo].[TelebetTran]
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
        	SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[TelebetTran] ADD CONSTRAINT [PK_TelebetTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_TelebetTran02] ON [dbo].[TelebetTran] ([AdmissionID]) INCLUDE ([Ratio]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_TelebetTran01] ON [dbo].[TelebetTran] ([AgentCodeIn], [CustomerRID], [AdmissionID], [CurrCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_TelebetTran03] ON [dbo].[TelebetTran] ([SysStage], [UpdDT]) INCLUDE ([CompNo], [UpdBy]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'電投單記錄, 主要是給帳房的操作使用', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'301 = "資金存入設定中" - 新數需要等待確認(只有V1玩法有)
302 = "資金存入未確認" - 新數Rollsmary 已經確認,但SCM 未收到確認
303 = "資金存入已確認" - 確認出點成功
308 = "客人離場" - 客人已離場
309 = "交易完成" - 交易完成', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTran', 'COLUMN', N'SysStage'
GO
