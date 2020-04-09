CREATE TABLE [dbo].[eForeignTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wCurD__69933E79] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [datetime2] NOT NULL,
[wShift] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignTourNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSPIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRID] [bigint] NULL,
[wCustCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wCust__6A8762B2] DEFAULT (''),
[wForeignType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__6B7B86EB] DEFAULT ('O'),
[wStatusSMS] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__6C6FAB24] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NULL,
[wRolling] [numeric] (18, 4) NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wStartDate] [datetime2] NULL,
[wEndDate] [datetime2] NULL,
[wLastSeqNo] [int] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__6D63CF5D] DEFAULT ([dbo].[fnUTC8Now]()),
[wGameSiteCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtID] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wCust__6E57F396] DEFAULT (''),
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wCust__6F4C17CF] DEFAULT (''),
[wCompCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wComp__70403C08] DEFAULT ((0)),
[wCompDrinkRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wComp__71346041] DEFAULT ((0)),
[wCompDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wComp__7228847A] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treForeignTranLog] ON [dbo].[eForeignTran]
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
ALTER TABLE [dbo].[eForeignTran] ADD CONSTRAINT [PK_eForeignTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
