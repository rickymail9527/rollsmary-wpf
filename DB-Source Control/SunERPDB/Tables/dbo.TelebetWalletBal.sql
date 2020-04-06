CREATE TABLE [dbo].[TelebetWalletBal]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Ratio] [numeric] (18, 4) NOT NULL,
[ActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StoreType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[AmountC] [numeric] (18, 4) NOT NULL,
[AmountS] [numeric] (18, 4) NOT NULL,
[AmountI] [numeric] (18, 4) NOT NULL,
[AmountCI] [numeric] (18, 4) NOT NULL,
[AmountMI] [numeric] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetWalletBal] ON [dbo].[TelebetWalletBal]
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
			@sCurrCode			VARCHAR(3),
			@sRatio	            NUMERIC(18,4),
			@sActionType		VARCHAR(20),
			@sStoreType			VARCHAR(20),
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
        	SELECT AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio, ActionType, StoreType  FROM inserted
            UNION
            (SELECT AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio, ActionType, StoreType  FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurrCode, @sRatio, @sActionType, @sStoreType
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE AgentCodeIn = @sAgentCodeIn AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  CurrCode = @sCurrCode AND
										  Ratio = @sRatio AND 
										  ActionType = @sActionType AND 
										  StoreType = @sStoreType
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE AgentCodeIn = @sAgentCodeIn AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  CurrCode = @sCurrCode AND
										  Ratio = @sRatio AND 
										  ActionType = @sActionType AND 
										  StoreType = @sStoreType
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurrCode, @sRatio, @sActionType, @sStoreType
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetWalletBal] ADD CONSTRAINT [PK_TelebetWalletBal] PRIMARY KEY CLUSTERED  ([AgentCodeIn], [CompNo], [CageCodeIn], [CurrCode], [Ratio], [ActionType], [StoreType]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'電投錢包結餘', 'SCHEMA', N'dbo', 'TABLE', N'TelebetWalletBal', NULL, NULL
GO
