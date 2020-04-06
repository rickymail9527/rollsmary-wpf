CREATE TABLE [dbo].[eSettleTranInstant]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eSettleTr__wCurD__108157BA] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wC_Roll] [numeric] (18, 4) NULL,
[wC_Comm] [numeric] (18, 4) NULL,
[wC_Drink] [numeric] (18, 4) NULL,
[wS_Roll] [numeric] (18, 4) NULL,
[wS_Comm] [numeric] (18, 4) NULL,
[wS_Drink] [numeric] (18, 4) NULL,
[wI_Roll] [numeric] (18, 4) NULL,
[wI_Comm] [numeric] (18, 4) NULL,
[wI_Drink] [numeric] (18, 4) NULL,
[wCI_Roll] [numeric] (18, 4) NULL,
[wCI_Comm] [numeric] (18, 4) NULL,
[wCI_Drink] [numeric] (18, 4) NULL,
[wBFDrink] [numeric] (18, 4) NULL,
[wBFDrinkDeduct] [numeric] (18, 4) NULL,
[wBFExp] [numeric] (18, 4) NULL,
[wBFExpDeduct] [numeric] (18, 4) NULL,
[wPenalty] [numeric] (18, 4) NULL,
[wPenaltyDeduct] [numeric] (18, 4) NULL,
[wCurTotComm] [numeric] (18, 4) NULL,
[wCurTotDrink] [numeric] (18, 4) NULL,
[wCurTotExp] [numeric] (18, 4) NULL,
[wCurTotExp_Card] [numeric] (18, 4) NULL,
[wDrinkToNextMonth] [numeric] (18, 4) NULL,
[wDrinkToCash] [numeric] (18, 4) NULL,
[wDrinkRemain] [numeric] (18, 4) NULL,
[wExpRemain] [numeric] (18, 4) NULL,
[wCommission] [numeric] (18, 4) NULL,
[wCommissionCutoff] [numeric] (18, 4) NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleFxRate] [numeric] (12, 6) NULL,
[wSettleCommissionCutoff] [numeric] (18, 4) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaidCompNo] [int] NULL,
[wPaidDate] [date] NULL,
[wPaidShift] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPaidBy] [bigint] NULL,
[wPaidDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wSettleLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurTotDrinkRemain] [numeric] (18, 4) NULL CONSTRAINT [DF__eSettleTr__wCurT__43244825] DEFAULT ((0)),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefSettleTranNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToExpCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wVoidCompNo] [int] NULL,
[wVoidDate] [date] NULL,
[wVoidDateTime] [datetime2] NULL,
[wVoidUpdBy] [bigint] NULL,
[wVoidUpdDt] [datetime2] NULL,
[wVoidShift] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReferRID] [bigint] NULL,
[wDeductExpOpt] [int] NULL,
[wToExpCard1CodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToExpCard2CodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToBFExpCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToDiffCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefChipMoveTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wPaidAtMacau] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSettleTranInstant_wPaidAtMacau] DEFAULT ('N'),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGlobalPointFxRateToLocal] [numeric] (12, 6) NULL,
[wGlobalPoint_InHKD] [numeric] (18, 4) NULL,
[wGlobalPoint_InForeignCurr] [numeric] (18, 4) NULL,
[wCommissionHKD] [numeric] (18, 4) NULL,
[wCommissionCutoffHKD] [numeric] (18, 4) NULL,
[wCustomerRid] [bigint] NULL,
[wRemarkCancel] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEliteMember] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToBPlayAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBPlayChipTranRid] [bigint] NULL,
[wBPlaySettleRidLst] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wC_Roll_A_Play] [numeric] (18, 4) NULL,
[wC_Comm_A_Play] [numeric] (18, 4) NULL,
[wC_Roll_B_Play] [numeric] (18, 4) NULL,
[wC_Comm_B_Play] [numeric] (18, 4) NULL,
[wC_Roll_BX_Play] [numeric] (18, 4) NULL,
[wC_Comm_BX_Play] [numeric] (18, 4) NULL,
[wC_Roll_B_BX_Play] [numeric] (18, 4) NULL,
[wC_Comm_B_BX_Play] [numeric] (18, 4) NULL,
[wMI_Roll] [numeric] (18, 4) NULL,
[wMI_Drink] [numeric] (18, 4) NULL,
[wMI_Comm] [numeric] (18, 4) NULL,
[wMI_Roll_A_Play] [numeric] (18, 4) NULL,
[wMI_Comm_A_Play] [numeric] (18, 4) NULL,
[wMI_Roll_B_Play] [numeric] (18, 4) NULL,
[wMI_Comm_B_Play] [numeric] (18, 4) NULL,
[wMI_Roll_BX_Play] [numeric] (18, 4) NULL,
[wMI_Comm_BX_Play] [numeric] (18, 4) NULL,
[wMI_Roll_B_BX_Play] [numeric] (18, 4) NULL,
[wMI_Comm_B_BX_Play] [numeric] (18, 4) NULL,
[wAuthBy] [bigint] NULL,
[wVoidAuthBy] [bigint] NULL,
[wUpLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstant_wUpLvlAgentCodeIn] DEFAULT (''),
[wToEasyBetAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstant_wToAgentCodeIn_EasyBet] DEFAULT ('')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treSettleTranInstantLog] ON [dbo].[eSettleTranInstant]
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
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eSettleTranInstant] ADD CONSTRAINT [PK__eSettleTranInstant] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstant01] ON [dbo].[eSettleTranInstant] ([wSettleTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstant02] ON [dbo].[eSettleTranInstant] ([wSettleTranNo], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'當時上線', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstant', 'COLUMN', N'wUpLvlAgentCodeIn'
GO
