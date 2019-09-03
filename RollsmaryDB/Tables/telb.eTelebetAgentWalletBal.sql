CREATE TABLE [telb].[eTelebetAgentWalletBal]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAgentCodeIn] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wCageCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wCurrCode] DEFAULT (N'HKD'),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wRatio] DEFAULT ((-1)),
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wActionType] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount] DEFAULT ((0)),
[wAmount_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_C] DEFAULT ((0)),
[wAmount_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_S] DEFAULT ((0)),
[wAmount_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_I] DEFAULT ((0)),
[wAmount_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_CI] DEFAULT ((0)),
[wAmount_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_MI] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [telb].[treTelebetAgentWalletBal] ON [telb].[eTelebetAgentWalletBal]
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
			@sAgentCodeIn		VARCHAR(14),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
    	    @sCurrCode			VARCHAR(3),
			@sRatio				NUMERIC(18,4),
			@sActionType	    VARCHAR(20),
			@sType				VARCHAR(20),
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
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
        	SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wRatio, wActionType, wType FROM inserted
            UNION
            (SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wRatio, wActionType, wType FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurrCode, @sRatio, @sActionType, @sType
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * 
									FROM inserted 
									WHERE wAgentCodeIn = @sAgentCodeIn AND 
										  wCompNo = @sCompNo AND 
										  wCageCodeIn = @sCageCodeIn AND 
										  wCurrCode = @sCurrCode AND
										  wRatio = @sRatio AND
										  wActionType = @sActionType AND
										  wType = @sType
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted 
									WHERE wAgentCodeIn = @sAgentCodeIn AND 
										  wCompNo = @sCompNo AND 
										  wCageCodeIn = @sCageCodeIn AND 
										  wCurrCode = @sCurrCode AND
										  wRatio = @sRatio AND
										  wActionType = @sActionType AND
										  wType = @sType
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, NULL, @sTableName, @sContentOld, @sContentNew, @sEventType, NULL, @sNow
	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurrCode, @sRatio, @sActionType, @sType
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [telb].[eTelebetAgentWalletBal] ADD CONSTRAINT [PK_eTelebetAgentWalletBal_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCompNo], [wCageCodeIn], [wCurrCode], [wRatio], [wActionType], [wType]) ON [OLTP_DFG]
GO
