CREATE TABLE [dbo].[eOperateTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NULL,
[wCompNo] [int] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eOperateT__wCurD__60A75C0F] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperateCompRID] [bigint] NULL,
[wOperateCompDtlRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShare] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wShar__70B608AB] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL,
[wRatio] [numeric] (18, 4) NULL,
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalCommission] [numeric] (18, 4) NULL,
[wCapitalRealWinLoss_Org] [numeric] (18, 4) NULL,
[wCapitalRealWinLoss] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustCommission] [numeric] (18, 4) NULL,
[wCustRealWinLoss] [numeric] (18, 4) NULL,
[wCommissionHKD] [numeric] (18, 4) NULL,
[wRealWinLossHKD] [numeric] (18, 4) NULL,
[wRealWinLossDiffHKD] [numeric] (18, 4) NULL,
[wCommissionDiffHKD] [numeric] (18, 4) NULL,
[wExchangeDiffHKD] [numeric] (18, 4) NULL,
[wProfitRatio] [numeric] (18, 4) NULL,
[wSettleDateTime] [datetime2] NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__619B8048] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranSettle_wSettleCurrCode] DEFAULT ('HKD'),
[wSettleCommission] [numeric] (18, 4) NULL,
[wSettleRealWinLoss] [numeric] (18, 4) NULL,
[wSettleRealWinLossDiff] [numeric] (18, 4) NULL,
[wSettleCommissionDiff] [numeric] (18, 4) NULL,
[wSettleExchangeDiff] [numeric] (18, 4) NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treOperateTranSettle] ON [dbo].[eOperateTranSettle]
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
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eOperateTranSettle] ADD CONSTRAINT [eOperateTranSettle_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranSettle_02] ON [dbo].[eOperateTranSettle] ([wOperateTranRID], [wType]) ON [OLTP_DFG]
GO
