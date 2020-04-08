CREATE TABLE [dbo].[mCustomerTelebetLog]
(
[RowID] [bigint] NOT NULL,
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__mCustomer__wCurD__7286E07F] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerID] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSessionID] [bigint] NULL,
[wRollTranID] [bigint] NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRequestStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollingStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wResponse] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__737B04B8] DEFAULT ([dbo].[fnUTC8Now]()),
[wRolling] [numeric] (18, 4) NULL,
[wExtNo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL CONSTRAINT [DF__mCustomer__wComp__746F28F1] DEFAULT ((0)),
[wOperateType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCallBackStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wCall__75634D2A] DEFAULT ('O'),
[wCreditType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wTelSMS] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdby] [bigint] NULL,
[wInProgress] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mCustomerTelebetLog_wInProgress] DEFAULT ('N'),
[wActivationDt] [datetime2] NULL,
[wReservationRid] [bigint] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReservedBy] [bigint] NULL CONSTRAINT [DF_mCustomerTelebetLog_wReservedBy] DEFAULT ((0)),
[wTelbCreditAvaliable] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wTelbCreditAvaliable] DEFAULT ((0)),
[wTelbCreditType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wTelbCreditType] DEFAULT (''),
[wTelbCashType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wTelbCashType] DEFAULT (''),
[wTelbNotifyAgent] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wTelbNotifyAgent] DEFAULT (''),
[wTelbBPlayRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wTelbBPlayRatio] DEFAULT ((0)),
[wRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wRemark] DEFAULT (''),
[wIsAddCapital] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wIsAddCapital] DEFAULT (''),
[wIsVoiceCall] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerTelebetLog_wIsVoiceCall] DEFAULT ('Y')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmCustomerTelebetLog] ON [dbo].[mCustomerTelebetLog]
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
        	SELECT RowID, wCompNo, wCageCodeIn = 0, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn = 0, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[mCustomerTelebetLog] ADD CONSTRAINT [mCustomerTelebetLog_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog07] ON [dbo].[mCustomerTelebetLog] ([wAgentCodeIn], [wSessionID], [wRollTranID], [wType]) INCLUDE ([wCustomerID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog02] ON [dbo].[mCustomerTelebetLog] ([wCompNo], [wRequestStatus], [wOperateType], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog05] ON [dbo].[mCustomerTelebetLog] ([wCurDateTime], [wRequestStatus], [wOperateType], [wType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog03] ON [dbo].[mCustomerTelebetLog] ([wRequestStatus], [wCompNo], [wOperateType], [wType]) INCLUDE ([wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog06] ON [dbo].[mCustomerTelebetLog] ([wRequestStatus], [wCompNo], [wType]) INCLUDE ([wActivationDt], [wCurDateTime]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog04 ] ON [dbo].[mCustomerTelebetLog] ([wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog08] ON [dbo].[mCustomerTelebetLog] ([wType], [wSessionID], [wRollTranID]) INCLUDE ([wAgentCodeIn], [wCustomerID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog01] ON [dbo].[mCustomerTelebetLog] ([wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Status of calling back to TelebetAPI. O:open, C:Closed(success)', 'SCHEMA', N'dbo', 'TABLE', N'mCustomerTelebetLog', 'COLUMN', N'wCallBackStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I: Init, S: success, F:Fail', 'SCHEMA', N'dbo', 'TABLE', N'mCustomerTelebetLog', 'COLUMN', N'wRequestStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0: 已入場, 1: 已買碼, 2: 己離場, 3:已買碼但未入場, 5:買碼確認中, 9: Invalid。
長期買碼 入場 0; 買碼成功 0->1; 離場 1->2。
一次性買碼 要求買碼5;  買碼成功 5 ->3; 入場 3->1; 離場 1->2。', 'SCHEMA', N'dbo', 'TABLE', N'mCustomerTelebetLog', 'COLUMN', N'wRollingStatus'
GO
