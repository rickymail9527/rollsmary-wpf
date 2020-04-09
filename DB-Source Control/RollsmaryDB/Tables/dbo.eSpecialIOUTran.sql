CREATE TABLE [dbo].[eSpecialIOUTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eSpecialI__wComp__5CF85D6A] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCage__5DEC81A3] DEFAULT (''),
[wDate] [date] NOT NULL,
[wLoanDateTime] [datetime2] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eSpecialI__wCurD__5EE0A5DC] DEFAULT ([dbo].[fnUTC8Now]()),
[wInputDateTime] [datetime2] NULL,
[wCheckOutDateTime] [datetime2] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wShif__5FD4CA15] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialIOUTran_wCounter] DEFAULT ('1'),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wTran__61BD1287] DEFAULT (''),
[wIOUType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wIOUT__62B136C0] DEFAULT (''),
[wSite] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBetLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wAgen__63A55AF9] DEFAULT (''),
[wAgentCodeInRoll] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wAgen__64997F32] DEFAULT (''),
[wAgentCodeInFroze] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wAgen__658DA36B] DEFAULT (''),
[wGuarantorCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL CONSTRAINT [DF__eSpecialI__wCust__6681C7A4] DEFAULT (''),
[wOrgDate] [datetime2] NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wRefN__6775EBDD] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSpecialIOUTran_wCurrCode] DEFAULT (''),
[wFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eSpecialI__wFxRa__695E344F] DEFAULT ((0)),
[wAmountForeign] [numeric] (18, 4) NULL,
[wAmount] [numeric] (18, 4) NULL,
[wCreditDay] [int] NOT NULL CONSTRAINT [DF__eSpecialI__wCred__6A525888] DEFAULT ((0)),
[wPenaltyRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wPena__6B467CC1] DEFAULT ((0)),
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wRema__6C3AA0FA] DEFAULT (''),
[wChqCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wChqC__6D2EC533] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wStat__6E22E96C] DEFAULT (''),
[wLastSettleDate] [date] NULL,
[wTotSetAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eSpecialI__wTotS__6F170DA5] DEFAULT ((0)),
[wReferRID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wRefe__700B31DE] DEFAULT (''),
[wLinkRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wLink__70FF5617] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReturnType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wRetu__71F37A50] DEFAULT (''),
[wConditionType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wCond__72E79E89] DEFAULT (''),
[wIsMthInterestIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wIsMt__73DBC2C2] DEFAULT ('N'),
[wPenaltyRtnAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eSpecialI__wPena__74CFE6FB] DEFAULT ((0)),
[wPenaltyRtnRid] [bigint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSpecialI__wUpdD__75C40B34] DEFAULT ([dbo].[fnUTC8Now]()),
[wFrozeDt] [datetime2] NULL,
[wAuthBy] [bigint] NULL,
[wGroupTotal] [numeric] (18, 4) NULL CONSTRAINT [DF__eSpecialI__wGrou__76B82F6D] DEFAULT ((0)),
[wGroupAllTotal] [numeric] (18, 4) NULL CONSTRAINT [DF__eSpecialI__wGrou__77AC53A6] DEFAULT ((0)),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wIsVo__78A077DF] DEFAULT ('N'),
[wVoidRid] [bigint] NULL,
[wSettleCompNo] [int] NULL,
[wBadDebt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wBadD__79949C18] DEFAULT ('N'),
[wOperateRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignTourNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateHKD] [numeric] (12, 6) NULL,
[wAmountHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eSpecialI__wAmou__7A88C051] DEFAULT ((0)),
[wTotSetAmtHKD] [numeric] (18, 4) NULL,
[wToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSpecialI__wIOUS__315A9DA5] DEFAULT (''),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialIOUTran_wRateType] DEFAULT ('D'),
[wHoldStoreRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSpecialI__wHold__2E49F227] DEFAULT ((0)),
[wMaxIOUHoldAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wMaxI__2F3E1660] DEFAULT ((0)),
[wCreditAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCred__30323A99] DEFAULT (''),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSpecialIOUTran_wSourceCurrCode] DEFAULT ('HKD'),
[wSourceFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eSpecialIOUTran_wSourceFxRate] DEFAULT ((1))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treSpecialIOUTran_Label] ON [dbo].[eSpecialIOUTran]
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
				@sRollSource    VARCHAR(15),
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wCompNo,
		@sUpdBy = ISNULL(i.wUpdBy, 0),
		@sRollSource = i.wRollSource
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
			IF @sRollSource = 'HOLD_COMM' BEGIN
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
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treSpecialIOUTranLog] ON [dbo].[eSpecialIOUTran]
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
CREATE TRIGGER [dbo].[treSpecialIOUTranStaging] ON [dbo].[eSpecialIOUTran]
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
		EXEC util.RecalAgentIOU @sAgentCodeIn
    END
END
GO
ALTER TABLE [dbo].[eSpecialIOUTran] ADD CONSTRAINT [PK__eSpeicalIOUTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpeacialIOUTran_01] ON [dbo].[eSpecialIOUTran] ([wAgentCodeIn]) INCLUDE ([RowID], [wCurDateTime], [wTranType], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran05] ON [dbo].[eSpecialIOUTran] ([wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran01] ON [dbo].[eSpecialIOUTran] ([wRefNo], [wTranType]) INCLUDE ([wAgentCodeIn], [wCageCodeIn], [wCompNo], [wCounter]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran06] ON [dbo].[eSpecialIOUTran] ([wStatus], [wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountHKD], [wBadDebt], [wCheckOutDateTime], [wCompNo], [wCreditDay], [wCurDateTime], [wCurrCode], [wFxRate], [wGuid], [wLastSettleDate], [wMaxIOUHoldAmt], [wPenaltyRate], [wRateType], [wRefNo], [wRollSource], [wSourceCurrCode], [wSourceFxRate], [wTotSetAmt], [wTotSetAmtHKD], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran] ON [dbo].[eSpecialIOUTran] ([wStatus], [wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountHKD], [wBadDebt], [wCheckOutDateTime], [wCompNo], [wCreditDay], [wCurDateTime], [wCurrCode], [wFxRate], [wLastSettleDate], [wPenaltyRate], [wRateType], [wRefNo], [wRollSource], [wTotSetAmt], [wTotSetAmtHKD], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran04] ON [dbo].[eSpecialIOUTran] ([wStatus], [wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountHKD], [wBadDebt], [wCheckOutDateTime], [wCompNo], [wCreditDay], [wCurDateTime], [wCurrCode], [wFxRate], [wIsVoid], [wLastSettleDate], [wPenaltyRate], [wRefNo], [wTotSetAmt], [wTotSetAmtHKD], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran03] ON [dbo].[eSpecialIOUTran] ([wTranType]) INCLUDE ([wCheckOutDateTime], [wCreditDay], [wCurDateTime], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran02] ON [dbo].[eSpecialIOUTran] ([wType], [wCheckOutDateTime], [wTranType]) INCLUDE ([RowID], [wAgentCodeIn], [wAgentCodeInRoll], [wAmount], [wCompNo], [wCreditDay], [wLastSettleDate], [wRefNo], [wSite], [wStatus], [wTotSetAmt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
