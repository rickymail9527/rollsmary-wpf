CREATE TABLE [dbo].[TelebetGameHist]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[TranTypeCd] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TranDateTime] [datetime2] NOT NULL,
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BetAmt] [numeric] (18, 4) NOT NULL,
[BetResult] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[WinlossAmt] [numeric] (18, 4) NOT NULL,
[CashChipAmt] [numeric] (18, 4) NOT NULL,
[NNChipAmt] [numeric] (18, 4) NOT NULL,
[SwitchZoneCount] [int] NOT NULL CONSTRAINT [DF_TelebetGameHist_SwitchZoneCount] DEFAULT ((1)),
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ImportRID] [bigint] NOT NULL,
[FundInRID] [bigint] NOT NULL,
[HasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranGameHist_HasSeat] DEFAULT ('Y'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetGameHist] ON [dbo].[TelebetGameHist]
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
ALTER TABLE [dbo].[TelebetGameHist] ADD CONSTRAINT [PK_TelebetTranGameHist] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_TelebetGameHist01] ON [dbo].[TelebetGameHist] ([CageCodeIn], [TranDateTime]) ON [OLTP_IFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_TelebetGameHist01] ON [dbo].[TelebetGameHist] ([RecStatus], [ImportRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'SCM 每局的重要活動記錄, 主要由 SCM 同步過來', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHist', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'FK: TelebetTranDtl.RowID, 最後一次加彩時間, 用來計番當次轉碼的比例', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHist', 'COLUMN', N'FundInRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'N = Normal

C = Cancel', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHist', 'COLUMN', N'RecStatus'
GO
