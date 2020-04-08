CREATE TABLE [dbo].[eSettleTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eSettleTr__wCurD__627C2C96] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaidCompNo] [int] NULL,
[wPaidDate] [date] NULL,
[wPaidShift] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPaidBy] [bigint] NULL,
[wPaidDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSettleTr__wUpdD__637050CF] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettleLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurTotDrinkRemain] [numeric] (18, 4) NULL CONSTRAINT [DF__eSettleTr__wCurT__64647508] DEFAULT ((0)),
[wRecBy] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemarkCancel] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDrinkToCashRate] [numeric] (18, 4) NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurTotExp_Org] [numeric] (18, 4) NULL,
[wCurTotExp_CardOrg] [numeric] (18, 4) NULL,
[wCurTotExpFxRate] [numeric] (12, 6) NULL,
[wGlobalPoint_InHKD] [numeric] (18, 4) NULL,
[wGlobalPointUse_InHKD] [numeric] (18, 4) NULL,
[wGlobalPointUse_InForeignCurr] [numeric] (18, 4) NULL,
[wGlobalPointFxRateToLocal] [numeric] (12, 6) NULL,
[wCommissionCutoffHKD] [numeric] (18, 4) NULL,
[wCentralUpdBy] [bigint] NULL,
[wAuthBy] [bigint] NULL,
[wIVRAuthBy] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIVRAuthDt] [datetime2] NULL,
[wExpRemainFinal_Normal] [numeric] (18, 4) NULL,
[wExpRemainFinal_Card] [numeric] (18, 4) NULL,
[wCustomerRid] [bigint] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuidSettle] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuidSettleVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFExpRemain] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wBFEx__24F4C6C0] DEFAULT ((0)),
[wBFExpRemainFinal_Normal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wBFEx__25E8EAF9] DEFAULT ((0)),
[wBFExpRemainFinal_Card] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wBFEx__26DD0F32] DEFAULT ((0)),
[wMI_Roll] [numeric] (18, 4) NULL,
[wMI_Comm] [numeric] (18, 4) NULL,
[wMI_Drink] [numeric] (18, 4) NULL,
[wPaidCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRewardsC_Comm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTran_wRewards_Comm] DEFAULT ((0)),
[wRewardsS_Comm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTran_wRewardsS_Comm] DEFAULT ((0)),
[wRewardsI_Comm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTran_wRewardsI_Comm] DEFAULT ((0)),
[wRewardsCI_Comm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTran_wRewardsCI_Comm] DEFAULT ((0)),
[wRewardsMI_Comm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTran_wRewardsMI_Comm] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treSettleTranLog] ON [dbo].[eSettleTran]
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
			@sAuthBy			BIGINT,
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, wAuthBy FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, wAuthBy FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sAuthBy
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sAuthBy
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eSettleTran] ADD CONSTRAINT [PK__eSettleTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran01] ON [dbo].[eSettleTran] ([wSettleLineGrp], [wYearMth], [wLocationGrp]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran04] ON [dbo].[eSettleTran] ([wSettleTranNo], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran06] ON [dbo].[eSettleTran] ([wSettleTranNo], [wAgentCodeIn], [wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran02] ON [dbo].[eSettleTran] ([wStatus], [wCurDateTime]) INCLUDE ([wAgentCodeIn], [wCommissionCutoff], [wCurrCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran08] ON [dbo].[eSettleTran] ([wStatus], [wGuid]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran03] ON [dbo].[eSettleTran] ([wStatus], [wYearMth]) INCLUDE ([wAgentCodeIn], [wCommissionCutoffHKD], [wCompNo], [wCurrCode], [wLocationGrp], [wPaidCompNo], [wRecBy], [wSettleTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran05] ON [dbo].[eSettleTran] ([wYearMth], [wAgentCodeIn], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran07] ON [dbo].[eSettleTran] ([wYearMth], [wSettleLineGrp]) INCLUDE ([wAgentCodeIn], [wGuid], [wLocationGrp], [wSettleTranNo]) ON [OLTP_IFG]
GO
