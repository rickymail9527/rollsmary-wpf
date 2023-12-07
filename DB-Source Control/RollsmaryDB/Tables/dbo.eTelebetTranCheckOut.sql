CREATE TABLE [dbo].[eTelebetTranCheckOut]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eTelebetT__wComp__6BDDDBA3] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTelebetT__wCage__6CD1FFDC] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wSessionID] [bigint] NOT NULL CONSTRAINT [DF__eTelebetT__wSess__6DC62415] DEFAULT ((0)),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eTelebetT__wSeqN__6EBA484E] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__6FAE6C87] DEFAULT ((0)),
[wCapital_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__70A290C0] DEFAULT ((0)),
[wCapital_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__7196B4F9] DEFAULT ((0)),
[wCapital_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__728AD932] DEFAULT ((0)),
[wCapital_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__737EFD6B] DEFAULT ((0)),
[wCapital_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wCapi__747321A4] DEFAULT ((0)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wRoll__756745DD] DEFAULT ((0)),
[wTableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wTabl__765B6A16] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wWinL__774F8E4F] DEFAULT ((0)),
[wTips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetT__wTips__7843B288] DEFAULT ((0)),
[wPropsChipRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wPropsChipRollTranRid] DEFAULT ((0)),
[wFundInAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wFundInAmt] DEFAULT ((0)),
[wWithdrawal_Capital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wWithdrawalCapital] DEFAULT ((0)),
[wWithdrawal_Win] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wWithdrawalWin] DEFAULT ((0)),
[wIsExit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wIsExit] DEFAULT ('N'),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranCheckOut_wType] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranCheckOutLog] ON [dbo].[eTelebetTranCheckOut]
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
        	SELECT RowID, wCompNo, wCageCodeIn FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, '', @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eTelebetTranCheckOut] ADD CONSTRAINT [PK_eTelebetTranCheckOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
