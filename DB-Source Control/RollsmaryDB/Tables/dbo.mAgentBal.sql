CREATE TABLE [dbo].[mAgentBal]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentBal__wAgen__5FA91635] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBal_wCageCodeIn] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBal_wCounter] DEFAULT ('1'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBal_wCurrCode] DEFAULT (N'HKD'),
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentBal__wStor__61915EA7] DEFAULT ((0)),
[wMthInterestAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__mAgentBal__wMthI__628582E0] DEFAULT ((0)),
[wCapitalAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__mAgentBal__wCapi__6379A719] DEFAULT ((0)),
[wForeignCapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wFore__646DCB52] DEFAULT ((0)),
[wFreezeAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__mAgentBal__wFree__6561EF8B] DEFAULT ((0)),
[wYellowAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__mAgentBal__wYell__665613C4] DEFAULT ((0)),
[wOperateAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mAgentBal__wOper__674A37FD] DEFAULT ((0)),
[wHoldChipAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mAgentBal__wHold__683E5C36] DEFAULT ((0)),
[wGroupMarkerAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentBal_wGroupMarkerAmt] DEFAULT ('0'),
[wStoreChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wStor__6932806F] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentBal__wChip__202524AB] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentBal__wChip__211948E4] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBal_wLineGrp] DEFAULT (''),
[wChip_S_Cash] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_Cash] DEFAULT ((0)),
[wChip_S_CashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_CashChip] DEFAULT ((0)),
[wChip_S_Cheque] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_Cheque] DEFAULT ((0)),
[wChip_W_Remittance] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Remittance] DEFAULT ((0)),
[wChip_W_Comm] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Comm] DEFAULT ((0)),
[wChip_W_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Win] DEFAULT ((0)),
[wChip_S_Cash_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_Cash1] DEFAULT ((0)),
[wChip_S_CashChip_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_CashChip1] DEFAULT ((0)),
[wChip_S_Cheque_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_S_Cheque1] DEFAULT ((0)),
[wChip_W_Remittance_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Remittance1] DEFAULT ((0)),
[wChip_W_Comm_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Comm1] DEFAULT ((0)),
[wChip_W_Win_New] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_W_Win1] DEFAULT ((0)),
[wChip_Discount] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mAgentBal_wChip_Discount] DEFAULT ((0))
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmAgentBalLog] ON [dbo].[mAgentBal]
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
        	SELECT wCompNo, wAgentCodeIn FROM inserted
            UNION
            SELECT wCompNo, wAgentCodeIn FROM deleted WHERE @sEventType  = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sCompNo, @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE wCompNo = @sCompNo AND wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE wCompNo = @sCompNo AND wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, null, @sAgentCodeIn, null, @sTableName, @sContentOld, @sContentNew, @sEventType, null, @sNow
	        
            FETCH NEXT FROM curData INTO @sCompNo, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[mAgentBal] ADD CONSTRAINT [PK_mAgentBal_1] PRIMARY KEY CLUSTERED ([wAgentCodeIn], [wCompNo], [wCageCodeIn], [wCounter], [wCurrCode], [wLineGrp])
GO
