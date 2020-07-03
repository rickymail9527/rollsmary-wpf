CREATE TABLE [dbo].[eOperateTranSettleDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranSettleRID] [bigint] NOT NULL,
[wOperateTranRID] [bigint] NOT NULL,
[wOperateTranDtlRID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wSectionNo] [int] NULL,
[wOperateCompRID] [bigint] NULL,
[wCommRate] [numeric] (18, 4) NULL,
[wRatio] [numeric] (18, 4) NULL,
[wMutiplyPercentage] [numeric] (18, 4) NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTemp] [numeric] (18, 4) NULL,
[wCapitalTempSMS] [numeric] (18, 4) NULL,
[wCapitalTempSMSStr] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalCommission] [numeric] (18, 4) NULL,
[wCommissionHKD] [numeric] (18, 4) NULL,
[wRealWinLossHKD] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wSettleDateTime] [datetime2] NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommissionDiffHKD] [numeric] (18, 4) NULL,
[wRealWinLossDiffHKD] [numeric] (18, 4) NULL,
[wExchangeDiffHKD] [numeric] (18, 4) NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create TRIGGER [dbo].[treOperateTranSettleDtl] ON [dbo].[eOperateTranSettleDtl]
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
            	RowID, null, null, null, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, null, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eOperateTranSettleDtl] ADD CONSTRAINT [PK_eOperateTranSettleDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranSettleDtl_01] ON [dbo].[eOperateTranSettleDtl] ([wOperateTranDtlRID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranSettleDtl_02] ON [dbo].[eOperateTranSettleDtl] ([wOperateTranDtlRID], [wSectionNo]) INCLUDE ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranSettleDtl_03] ON [dbo].[eOperateTranSettleDtl] ([wOperateTranRID], [wOperateCompRID]) ON [OLTP_DFG]
GO
