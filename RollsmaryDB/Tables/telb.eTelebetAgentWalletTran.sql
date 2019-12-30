CREATE TABLE [telb].[eTelebetAgentWalletTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCageCodeIn] DEFAULT (''),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wShift] DEFAULT ('4'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAgentCodeIn] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wTranType] DEFAULT (''),
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wActionType] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wType] DEFAULT (''),
[wCapitalType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCapitalType] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCurrCode] DEFAULT (''),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wRatio] DEFAULT ((-1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount] DEFAULT ((0)),
[wAmount_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_C] DEFAULT ((0)),
[wAmount_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_S] DEFAULT ((0)),
[wAmount_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_I] DEFAULT ((0)),
[wAmount_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_CI] DEFAULT ((0)),
[wAmount_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_MI] DEFAULT ((0)),
[wStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTelebetA__wStat__2CCFB6BC] DEFAULT (''),
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wRemark] DEFAULT (N''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wGuid] DEFAULT (''),
[wChipGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wIOUGuid1] DEFAULT (''),
[wIOUGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wIOUGuid] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wUpdBy] DEFAULT ((0)),
[wAuthBy] [bigint] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAuthBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [telb].[treTelebetAgentWalletTran] ON [telb].[eTelebetAgentWalletTran]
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
ALTER TABLE [telb].[eTelebetAgentWalletTran] ADD CONSTRAINT [PK_eTelebetAgentWalletTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
