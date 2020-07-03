CREATE TABLE [dbo].[eOperateTranDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eOperateT__wSeqN__729E511D] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wCurD__5CD6CB2B] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunterID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameSite] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGameSiteTax] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wGame__73927556] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIntroducer] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMutiplyPercentage] [numeric] (18, 4) NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wTabl__7486998F] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wStat__757ABDC8] DEFAULT (''),
[wStatusOperate] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wStat__766EE201] DEFAULT (''),
[wStatusSMS] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wStat__7763063A] DEFAULT ('0'),
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTemp] [numeric] (18, 4) NULL CONSTRAINT [DF__eOperateT__wCapi__78572A73] DEFAULT ((0)),
[wCapitalTempSMS] [numeric] (18, 4) NULL CONSTRAINT [DF__eOperateT__wCapi__794B4EAC] DEFAULT ((0)),
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eOperateT__wCapi__7A3F72E5] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eOperateT__wCapi__16DC7CEA] DEFAULT ((0)),
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wCust__7B33971E] DEFAULT (''),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eOperateT__wCust__098281CC] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eOperateT__wCust__15E858B1] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wAmou__7D1BDF90] DEFAULT ((0)),
[wCapitalToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eOperateTranDtl_wCapitalToCompFxRate] DEFAULT ((1)),
[wCapitalToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eOperateTranDtl_wCapitalToCompFxRateDiv] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eOperateT__wCust__55CDD39C] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eOperateT__wCust__56C1F7D5] DEFAULT ((1)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wRoll__7E1003C9] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wWinL__7F042802] DEFAULT ((0)),
[wSendAgentSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wSend__7FF84C3B] DEFAULT ('N'),
[wOpenBalance] [numeric] (18, 4) NULL CONSTRAINT [DF__eOperateT__wOpen__00EC7074] DEFAULT ((0)),
[wStartBy] [bigint] NULL,
[wEndBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__5DCAEF64] DEFAULT ([dbo].[fnUTC8Now]()),
[wOpenBalanceRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wOpen__0F3B5B22] DEFAULT (''),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wGunt__1217C7CD] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wGunt__130BEC06] DEFAULT (''),
[wExternalAgentCodeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wExte__1400103F] DEFAULT (''),
[wFollowStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wFoll__14F43478] DEFAULT (''),
[wCapitalTempRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wCapi__18C4C55C] DEFAULT (''),
[wMainDailySeqNo] [int] NULL CONSTRAINT [DF__eOperateT__wMain__46217BB8] DEFAULT ((0)),
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wCustBetRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalTempSMSStr] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInDateTime] [datetime2] NULL,
[wOutDateTime] [datetime2] NULL,
[wAuthBy] [bigint] NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranDtl_wSettleCurrCode] DEFAULT ('HKD'),
[wLastSectionNo] [int] NOT NULL CONSTRAINT [DF_eOperateTranDtl_wLastSectionNo] DEFAULT ((0)),
[wLastSectionRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wLast__5DEAEAF5] DEFAULT ((0)),
[wLastSectionWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wLast__5EDF0F2E] DEFAULT ((0)),
[wLastRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wLast__5FD33367] DEFAULT ((0)),
[wLastWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wLast__60C757A0] DEFAULT ((0)),
[wTotCapitalTempSMS] [numeric] (18, 4) NULL,
[wExtRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroduceRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommDay] [int] NULL,
[wOrgCapital] [numeric] (18, 4) NULL,
[wSeatID] [int] NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treOperateTranDtlLog] ON [dbo].[eOperateTranDtl]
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
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treOperateTranDtlStatusLog] ON [dbo].[eOperateTranDtl]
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
			@sOperateTranRID    BIGINT,
			@sOperateTranDtlRID  BIGINT,
			@sSeqNo              INT,
			@sCurDateTime         DATETIME2 = GETDATE(),
			@sStatusPlace       VARCHAR(5),
			@sStatusOperate     VARCHAR(5),
    	    @sRowId				BIGINT,
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2 = GETDATE(),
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
            	RowID, wOperateTranRID,RowID AS wOperateTranDtlRID,wSeqNo, wStatusPlace,wStatusOperate, wUpdBy, wUpdDt
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wOperateTranRID,RowID AS wOperateTranDtlRID,wSeqNo, wStatusPlace,wStatusOperate, wUpdBy, wUpdDt
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sOperateTranRID, @sOperateTranDtlRID, @sSeqNo,@sStatusPlace, @sStatusOperate , @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteOperateTranDtlStatusHis  @sOperateTranRID, @sOperateTranDtlRID, @sSeqNo,@sCurDateTime,@sStatusPlace, @sStatusOperate , @sUpdBy, @sUpdDt, @sEventType;
	        
            FETCH NEXT FROM curData INTO  @sRowId, @sOperateTranRID, @sOperateTranDtlRID, @sSeqNo,@sStatusPlace, @sStatusOperate , @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eOperateTranDtl] ADD CONSTRAINT [eOperateTranDtl_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtl_03] ON [dbo].[eOperateTranDtl] ([wGameSite], [wStatusPlace], [wStatusOperate]) INCLUDE ([wOperateTranRID], [wUpdDt]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtl] ON [dbo].[eOperateTranDtl] ([wOperateTranRID], [wSeqNo]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtl_04] ON [dbo].[eOperateTranDtl] ([wSeqNo], [wStatusOperate]) INCLUDE ([RowID], [wCapital], [wCapitalCurrCode], [wCapitalFxRate], [wCapitalFxRateDiv], [wCommRate], [wCustFxRate], [wCustFxRateDiv], [wExternalAgentCodeName], [wGameSite], [wLastSectionNo], [wMutiplyPercentage], [wOperateTranRID], [wSettleCurrCode]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranDtl_02] ON [dbo].[eOperateTranDtl] ([wStatusOperate]) INCLUDE ([wCapital], [wCapitalCurrCode], [wCapitalFxRate], [wCommRate], [wCustCurrCode], [wCustFxRate], [wOperateTranRID], [wSeqNo]) ON [OLTP_DFG]
GO
