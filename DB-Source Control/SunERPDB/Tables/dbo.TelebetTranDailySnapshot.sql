CREATE TABLE [dbo].[TelebetTranDailySnapshot]
(
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__TelebetTr__CrtTi__2B947552] DEFAULT ([dbo].[fnUTC8Now]()),
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FundInTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Capit__2D7CBDC4] DEFAULT ((0)),
[FundIn] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Capit__2E70E1FD] DEFAULT ((0)),
[WithdrawalCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__2F650636] DEFAULT ((0)),
[WithdrawalWin] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__30592A6F] DEFAULT ((0)),
[RollingTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__314D4EA8] DEFAULT ((0)),
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__324172E1] DEFAULT ((0)),
[WinLossTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__3335971A] DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__3429BB53] DEFAULT ((0)),
[TableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Table__351DDF8C] DEFAULT ((0)),
[BetTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__BetTo__361203C5] DEFAULT ((0)),
[Bet] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTran__Bet__370627FE] DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDailySnapshot_Tips] DEFAULT ((0)),
[Exchange] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDailySnapshot_Exchange] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranDailySnapshot] ON [dbo].[TelebetTranDailySnapshot]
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
			@sAdmissionID       BIGINT,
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
        	SELECT AdmissionID, CompNo, CageCodeIn FROM inserted
            UNION
            (SELECT AdmissionID, CompNo, CageCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAdmissionID, @sCompNo, @sCageCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE AdmissionID = @sAdmissionID AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE AdmissionID = @sAdmissionID AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAdmissionID, @sCompNo, @sCageCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetTranDailySnapshot] ADD CONSTRAINT [PK__TelebetT__6F251A4A66F8BCD1] PRIMARY KEY CLUSTERED  ([AdmissionID], [CageCodeIn], [PitDate], [HasSeat]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'Staging, 每日未離場電投的結餘數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'單日投注金額', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'Bet'
GO
EXEC sp_addextendedproperty N'MS_Description', N'直至當日的投注金額', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'BetTotal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'離場交收金額', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'Exchange'
GO
EXEC sp_addextendedproperty N'MS_Description', N'有無坐位? 如果無, 即係夾注', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'HasSeat'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單日轉碼數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'Rolling'
GO
EXEC sp_addextendedproperty N'MS_Description', N'直至當日的累轉碼數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'RollingTotal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'離臺時, 臺面籌碼的數目', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'TableCheckOutAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'水錢', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'Tips'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單日輸贏數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'WinLoss'
GO
EXEC sp_addextendedproperty N'MS_Description', N'直至當日的累輸贏數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySnapshot', 'COLUMN', N'WinLossTotal'
GO
