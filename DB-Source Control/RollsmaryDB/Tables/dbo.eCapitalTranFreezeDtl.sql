CREATE TABLE [dbo].[eCapitalTranFreezeDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOUAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURid] [bigint] NOT NULL,
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NULL,
[wFreezeAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__eCapitalT__wFree__46F40DB2] DEFAULT ((0)),
[wSettleAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__eCapitalT__wSett__47E831EB] DEFAULT ((0)),
[wEndDate] [date] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wFreezeAmtHKD] [numeric] (18, 4) NULL,
[wSettleAmtHKD] [numeric] (18, 4) NULL,
[wOrgDate] [date] NULL,
[wOrgRowID] [bigint] NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCapitalTranFreezeDtlStaging] ON [dbo].[eCapitalTranFreezeDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	DECLARE @sContext_info varbinary(128)
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipRecalAgentIOU' BEGIN
		DECLARE 
			@sActionType	CHAR(1) = '',
			@sAgentCodeIn	VARCHAR(MAX) = ''
		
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
			@sAgentCodeIn = CONCAT(@sAgentCodeIn, wIOUAgentCodeIn, ',')
		FROM (
			SELECT wIOUAgentCodeIn FROM inserted GROUP BY wIOUAgentCodeIn
			UNION
			SELECT wIOUAgentCodeIn FROM deleted GROUP BY wIOUAgentCodeIn
		) tmp GROUP BY wIOUAgentCodeIn
		
		EXEC util.RecalAgentIOU @sAgentCodeIn
    END

END
GO
ALTER TABLE [dbo].[eCapitalTranFreezeDtl] ADD CONSTRAINT [eCapitalTranFreezeDtl_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCapitalTranFreezeDtl01] ON [dbo].[eCapitalTranFreezeDtl] ([wIOUType], [wIOURefNo]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
