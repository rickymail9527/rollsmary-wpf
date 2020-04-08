CREATE TABLE [dbo].[eSpecialIOUTranSource]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eSpecialI__wComp__61948C03] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wAgen__6288B03C] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCage__637CD475] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCoun__57EBF18F] DEFAULT ('1'),
[wOrgDate] [datetime2] NOT NULL,
[wDate] [date] NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wShif__65651CE7] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eSpecialI__wCurD__66594120] DEFAULT ([dbo].[fnUTC8Now]()),
[wCheckOutDateTime] [datetime2] NULL,
[wLastSettleDate] [date] NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wTran__674D6559] DEFAULT (''),
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wIOUT__68418992] DEFAULT (''),
[wReturnType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wRetu__6935ADCB] DEFAULT (''),
[wIOUSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wIOUS__6A29D204] DEFAULT (''),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wRefN__6B1DF63D] DEFAULT (''),
[wRefRID] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCurr__6C121A76] DEFAULT (''),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wRate__6D063EAF] DEFAULT ('D'),
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSpecialI__wFxRa__6DFA62E8] DEFAULT ((1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wAmou__6EEE8721] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wAmou__6FE2AB5A] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wTotS__70D6CF93] DEFAULT ((0)),
[wTotSetAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wTotS__71CAF3CC] DEFAULT ((0)),
[wMaxIOUHoldAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSpecialI__wMaxI__72BF1805] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wStat__73B33C3E] DEFAULT (''),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wIsVo__74A76077] DEFAULT ('N'),
[wIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wIOUC__759B84B0] DEFAULT (''),
[wIOUContractNoAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wIOUC__768FA8E9] DEFAULT (''),
[wCreditAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCred__7783CD22] DEFAULT (''),
[wCashIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialI__wCash__7877F15B] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eSpecialI__wUpdD__796C1594] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL CONSTRAINT [DF__eSpecialI__wAuth__7A6039CD] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treSpecialIOUTranSourceLog] ON [dbo].[eSpecialIOUTranSource]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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
ALTER TABLE [dbo].[eSpecialIOUTranSource] ADD CONSTRAINT [PK__eSpecialIOUTranSource] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource02] ON [dbo].[eSpecialIOUTranSource] ([wAgentCodeIn], [wStatus], [wIsVoid]) INCLUDE ([wCurDateTime], [wIOUType], [wRefNo], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource03] ON [dbo].[eSpecialIOUTranSource] ([wCurDateTime], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_SpecialIOUTranSource01] ON [dbo].[eSpecialIOUTranSource] ([wGuid], [wRefRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
