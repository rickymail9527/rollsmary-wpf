CREATE TABLE [dbo].[eIOUTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eIOUTran__wCompN__1E256B9B] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wCage__47C9CD08] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eIOUTran__wCurDa__69678A99] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wShif__4AA639B3] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wCoun__4B9A5DEC] DEFAULT ('1'),
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wTran__4C8E8225] DEFAULT (''),
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wIOUT__4D82A65E] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wAgen__4E76CA97] DEFAULT (''),
[wAgentCodeInRoll] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wAgen__4F6AEED0] DEFAULT (''),
[wAgentStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wAgent__25C68D63] DEFAULT (''),
[wBorrower] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eIOUTran__wBorro__26BAB19C] DEFAULT (''),
[wOrgDate] [datetime2] NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wRefN__533B7FB4] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wCurr__542FA3ED] DEFAULT (''),
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUTran__wAmoun__69FBBC1F] DEFAULT ((0)),
[wAmount_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUTran__wAmoun__50928685] DEFAULT ((0)),
[wCreditDay] [int] NOT NULL CONSTRAINT [DF__eIOUTran__wCredi__2B7F66B9] DEFAULT ((0)),
[wPenaltyRate] [numeric] (18, 4) NULL CONSTRAINT [DF_eIOUTran_wPenaltyRate] DEFAULT ((0)),
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wRemar__2D67AF2B] DEFAULT (''),
[wGuarantorCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChqCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wChqC__59E87D43] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wStat__5ADCA17C] DEFAULT (''),
[wLastSettleDate] [date] NULL,
[wTotSetAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUTran__wTotSe__6EC0713C] DEFAULT ((0)),
[wReferRID] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wRefe__5DB90E27] DEFAULT (''),
[wLinkRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wLink__5EAD3260] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eIOUTran__wUpdDt__6A5BAED2] DEFAULT ([dbo].[fnUTC8Now]()),
[wReturnType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wRetur__33208881] DEFAULT (''),
[wAuthBy] [bigint] NULL,
[wConditionType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wCondi__3414ACBA] DEFAULT (''),
[wIsMthInterestIOU] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeInFroze] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFrozeDt] [datetime2] NULL,
[wPenaltyRtnAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUTran__wPenal__350B32F8] DEFAULT ((0)),
[wPenaltyRtnRid] [bigint] NULL,
[wCustomerRid] [bigint] NULL,
[wVoidRid] [bigint] NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wIsVoi__35FCF52C] DEFAULT ('N'),
[wCageTotal] [numeric] (18, 4) NULL CONSTRAINT [DF_eIOUTran_wCageTotal] DEFAULT ((0)),
[wGroupTotal] [numeric] (18, 4) NULL CONSTRAINT [DF_eIOUTran_wGroupTotal] DEFAULT ((0)),
[wGroupAllTotal] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUTran__wGroup__5D64086C] DEFAULT ((0)),
[wEliteCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCompNo] [int] NULL,
[wSPIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBadDebt] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wBadDe__39CD8610] DEFAULT ('N'),
[wFxRate] [numeric] (12, 6) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wAmount_ToNewHKD] [numeric] (18, 4) NULL,
[wTotSetAmtHKD] [numeric] (18, 4) NULL,
[wPenaltyRtnAmountHKD] [numeric] (18, 4) NULL,
[wToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIOUContractNoAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCheckOutDateTime] [datetime2] NULL,
[wBPlayRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFBPlayRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbSessionID] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUTran__wIOUSo__3066796C] DEFAULT (''),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eIOUTran__wRateT__236C7101] DEFAULT ('D'),
[wTelebetRid] [bigint] NULL,
[wTelebetSessionID] [bigint] NULL,
[wHoldStoreRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eIOUTran__wHoldS__2C61A9B5] DEFAULT ((0)),
[wMaxIOUHoldAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUTran__field1__2D55CDEE] DEFAULT ((0)),
[wCreditAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eIOUTran__wCredi__31265ED2] DEFAULT (''),
[wRoveRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUTran_wRoveRefNo] DEFAULT (''),
[wRoveUpdBy] [bigint] NULL,
[wRoveUpdDt] [datetime2] NULL,
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eIOUTran_wSourceCurrCode] DEFAULT ('HKD'),
[wSourceFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eIOUTran_wwSourceFxRate] DEFAULT ((1))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treIOUTran_Label] ON [dbo].[eIOUTran]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wCompNo,
		@sUpdBy = ISNULL(i.wUpdBy, 0)
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
			SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
							',@pIsUpdate = ''Y''' +
							',@pErrCode=@pErrCode OUTPUT' + 
							',@pErrMsg=@pErrMsg OUTPUT' 

			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_HOLD_COMM',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_HOLD_COMM',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

			 
		END
		
	END
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treIOUTranLog] ON [dbo].[eIOUTran]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treIOUTranStaging] ON [dbo].[eIOUTran]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	DECLARE @sContext_info varbinary(128)
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or (CAST(@sContext_info as varchar(128)) <> N'skipRecalAgentIOU' AND cast(@sContext_info as varchar(128)) <> 'skipTableLog') BEGIN
		DECLARE 
			@sActionType	CHAR(1) = '',
			@sAgentCodeIn	VARCHAR(MAX) = '',
            @sXML			XML,
            @sCompNo		INT,
            @sUpdBy			BIGINT
		
		IF EXISTS(SELECT 1 FROM inserted) BEGIN
			SET @sActionType = 'i';
		END
		
		IF EXISTS(SELECT 1 FROM deleted) BEGIN
			IF @sActionType = 'i' 
				SET @sActionType = 'u'
			ELSE
				SET @sActionType = 'd'
		END
		
		SELECT 
			@sAgentCodeIn = CONCAT(@sAgentCodeIn, wAgentCodeIn, ',')
		FROM (
			SELECT wAgentCodeIn FROM inserted GROUP BY wAgentCodeIn
			UNION
			SELECT wAgentCodeIn FROM deleted GROUP BY wAgentCodeIn
		) tmp GROUP BY wAgentCodeIn
		
		SELECT 
        	TOP 1
			@sCompNo = wCompNo,
            @sUpdBy = wUpdBy
		FROM (
			SELECT wCompNo, wUpdBy FROM inserted GROUP BY wCompNo, wUpdBy
			UNION
			SELECT wCompNo, wUpdBy FROM deleted GROUP BY wCompNo, wUpdBy
		) tmp
        
		SELECT @sXML=
			(SELECT 
				wCompNo = @sCompNo, wProcsType = 'RECAL_AGENTIOU', wSpName = 'util.RecalAgentIOU', 
                wSpParam = CONCAT('@pAgentCodeInCSV = ''', @sAgentCodeIn, ''''), wUpdBy = @sUpdBy
			FOR XML RAW('Record'), ROOT('DataSet'))
			
        --EXEC [spa].[SetQueProcs] 'RECAL_AGENTIOU', @sXML, 0, ''
        IF ISNULL(@sAgentCodeIn, '') != '' BEGIN
			EXEC util.RecalAgentIOU @sAgentCodeIn
        END
    END

END
GO
ALTER TABLE [dbo].[eIOUTran] ADD CONSTRAINT [PK__eIOUTran__FFEE74515D9B57CE] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [eIOUTran_idx] ON [dbo].[eIOUTran] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran04] ON [dbo].[eIOUTran] ([wAgentCodeIn], [wCurDateTime], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUTran_14] ON [dbo].[eIOUTran] ([wAgentCodeIn], [wStatus], [wRollSource]) INCLUDE ([wTranType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran11] ON [dbo].[eIOUTran] ([wAgentCodeIn], [wStatus], [wTranType]) INCLUDE ([wAmount], [wCheckOutDateTime], [wCompNo], [wCreditDay], [wCurDateTime], [wCurrCode], [wCustomerRid], [wIOUType], [wRefNo], [wRemark], [wTotSetAmt], [wUpdBy]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran03] ON [dbo].[eIOUTran] ([wAgentCodeIn], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran10] ON [dbo].[eIOUTran] ([wBPlayRefNo]) INCLUDE ([wIOUType], [wStatus], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUTran01] ON [dbo].[eIOUTran] ([wCompNo], [wAgentCodeIn], [wStatus], [wTranType]) INCLUDE ([RowID], [wAmount], [wCurDateTime], [wCurrCode], [wCustomerRid], [wRefNo], [wRollSource], [wTotSetAmt]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran02] ON [dbo].[eIOUTran] ([wCompNo], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran_MarkerListTran2] ON [dbo].[eIOUTran] ([wCurDateTime], [wTranType]) INCLUDE ([wAgentCodeIn], [wIOUType], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran09] ON [dbo].[eIOUTran] ([wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_TranRefNo] ON [dbo].[eIOUTran] ([wRefNo], [wAgentCodeIn], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran01] ON [dbo].[eIOUTran] ([wStatus]) INCLUDE ([wAgentCodeIn], [wCompNo], [wCurrCode], [wGuid], [wIOUType], [wMaxIOUHoldAmt], [wRateType], [wRollSource], [wTranType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran08] ON [dbo].[eIOUTran] ([wStatus], [wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountHKD], [wBadDebt], [wCheckOutDateTime], [wCompNo], [wCreditDay], [wCurDateTime], [wCurrCode], [wFxRate], [wGuid], [wIOUType], [wIsVoid], [wLastSettleDate], [wMaxIOUHoldAmt], [wPenaltyRate], [wRefNo], [wTotSetAmt], [wTotSetAmtHKD]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran13] ON [dbo].[eIOUTran] ([wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wGuid], [wMaxIOUHoldAmt], [wRefNo], [wTotSetAmt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran06] ON [dbo].[eIOUTran] ([wTranType]) INCLUDE ([wAgentCodeIn], [wCurDateTime], [wIsVoid], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran12] ON [dbo].[eIOUTran] ([wTranType]) INCLUDE ([wAgentCodeIn], [wAmountHKD], [wCheckOutDateTime], [wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran05] ON [dbo].[eIOUTran] ([wTranType]) INCLUDE ([wAmount], [wRefNo], [wTotSetAmt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran07] ON [dbo].[eIOUTran] ([wTranType]) INCLUDE ([wCheckOutDateTime], [wCreditDay], [wCurDateTime], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran_MarkerListTran2_2] ON [dbo].[eIOUTran] ([wTranType], [wStatus], [wLastSettleDate]) INCLUDE ([wAgentCodeIn], [wCompNo], [wCurDateTime], [wIOUType], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'借貸來源', 'SCHEMA', N'dbo', 'TABLE', N'eIOUTran', 'COLUMN', N'wCreditAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'凍卡出M 時凍卡匯率', 'SCHEMA', N'dbo', 'TABLE', N'eIOUTran', 'COLUMN', N'wHoldStoreRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'凍結柴出M 時凍結金額', 'SCHEMA', N'dbo', 'TABLE', N'eIOUTran', 'COLUMN', N'wMaxIOUHoldAmt'
GO
