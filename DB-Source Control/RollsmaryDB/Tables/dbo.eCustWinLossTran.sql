CREATE TABLE [dbo].[eCustWinLossTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCustWinL__wComp__211A143B] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustWinL__wCage__220E3874] DEFAULT (''),
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NOT NULL,
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLeaveRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLikeRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStartTime] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wStar__48FABB07] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndTime] [datetime2] NULL,
[wWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF_eCustWinLossTran_wWinLoss] DEFAULT ((0)),
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRealStartTime] [datetime2] NULL,
[wRealEndTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wUpdD__49EEDF40] DEFAULT ([dbo].[fnUTC8Now]()),
[wCapitalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCustWinL__wCapi__19F74A09] DEFAULT ((0)),
[wCustomerRid] [bigint] NULL,
[wRollingAmt] [numeric] (18, 4) NULL,
[wBatchNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wOperateType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRouteUsrID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRouteSessionID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateCustWLTranRID] [bigint] NULL,
[wIsShareGame] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wIsShareGame] DEFAULT ('N'),
[wIsGambleTableUp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wIsGambleTableUp] DEFAULT ('N'),
[wGambleTableUpAmt] [numeric] (18, 4) NULL,
[wPotentialSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eCustWinLossTran_wPotentialSMS] DEFAULT ('N'),
[wSeatType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wSeatType] DEFAULT ('SIT'),
[wOccupiedTable] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wOccupiedTable] DEFAULT ('N'),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wGunterLogin] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wGunterPassword] DEFAULT (''),
[wSMSRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wSMSRemark] DEFAULT (''),
[wShowSMSRemark] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wShowSMSRemark] DEFAULT ('Y'),
[wMDAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOpenSMSStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wOpenSMSStatus] DEFAULT ('Y'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustWinL__wGuid__461B52CA] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wAgentCodeIn] DEFAULT (''),
[wAgentStaffName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossTran_wAgentStaffName] DEFAULT (''),
[wAdmissionID] [bigint] NULL
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCustWinLossTranLog] ON [dbo].[eCustWinLossTran]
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
ALTER TABLE [dbo].[eCustWinLossTran] ADD CONSTRAINT [PK_eCustWinLossTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran02] ON [dbo].[eCustWinLossTran] ([wCompNo], [wDate], [RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran01] ON [dbo].[eCustWinLossTran] ([wCompNo], [wStartTime], [RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran10] ON [dbo].[eCustWinLossTran] ([wCurrCode]) INCLUDE ([RowID], [wRelateCustWLTranRID], [wRollTranNo], [wWinLoss]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran09] ON [dbo].[eCustWinLossTran] ([wDate]) INCLUDE ([RowID], [wRelateCustWLTranRID], [wRollingAmt], [wWinLoss]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran04] ON [dbo].[eCustWinLossTran] ([wDate]) INCLUDE ([RowID], [wAgentType], [wBatchNo], [wCageCodeIn], [wCapitalAmt], [wCapitalRemark], [wCompNo], [wCurrCode], [wCustomerRid], [wCustRemark], [wEndTime], [wFxRate], [wLeaveRemark], [wLikeRemark], [wMDAgentType], [wOpenSMSStatus], [wOperateType], [wPlayType], [wRealEndTime], [wRealStartTime], [wRemark], [wRollingAmt], [wRollTranNo], [wRouteSessionID], [wRouteUsrID], [wSeatType], [wStartTime], [wStatus], [wTableCodeIn], [wUpdBy], [wUpdDt], [wWinLoss]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran07] ON [dbo].[eCustWinLossTran] ([wRelateCustWLTranRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran11] ON [dbo].[eCustWinLossTran] ([wRollTranNo]) INCLUDE ([RowID], [wCurrCode], [wRelateCustWLTranRID], [wWinLoss]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran12] ON [dbo].[eCustWinLossTran] ([wRollTranNo]) INCLUDE ([RowID], [wCapitalRemark], [wCurrCode], [wCustomerRid], [wEndTime], [wLeaveRemark], [wLikeRemark], [wPlayType], [wRealEndTime], [wRealStartTime], [wRelateCustWLTranRID], [wStartTime], [wStatus], [wUpdDt], [wWinLoss]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran03] ON [dbo].[eCustWinLossTran] ([wRollTranNo], [RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran08] ON [dbo].[eCustWinLossTran] ([wStartTime]) INCLUDE ([wRollTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran05_wStatus] ON [dbo].[eCustWinLossTran] ([wStatus]) INCLUDE ([wTableCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran06] ON [dbo].[eCustWinLossTran] ([wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'槍手登入名稱', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wGunterLogin'
GO
EXEC sp_addextendedproperty N'MS_Description', N'槍手密碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wGunterPassword'
GO
EXEC sp_addextendedproperty N'MS_Description', N'包枱 ( Y or N )', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wOccupiedTable'
GO
EXEC sp_addextendedproperty N'MS_Description', N'首場入場的時間, 即經過截更五次, 此時間於五場次的值都係一樣', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wRealStartTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Seat Type (坐, 企, etc ....)', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wSeatType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Show remark in SMS', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wShowSMSRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'for SMS ', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wSMSRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'該場的開場時間, 如超過一日, 場面截過更, 即為截更的時間', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wStartTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'該場次的輸贏, 不是累計', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTran', 'COLUMN', N'wWinLoss'
GO
