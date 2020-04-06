CREATE TABLE [dbo].[TelebetCreditBal]
(
[CreditType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CustomerRID] [bigint] NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetCreditBal] ON [dbo].[TelebetCreditBal]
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
			@sCreditType        VARCHAR(20),
			@sCustomerRID	    BIGINT,
			@sCurrCode	        VARCHAR(3),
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
        	SELECT CreditType, AgentCodeIn, CustomerRID, CurrCode FROM inserted
            UNION
            (SELECT CreditType, AgentCodeIn, CustomerRID, CurrCode FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sCreditType, @sAgentCodeIn, @sCustomerRID, @sCurrCode
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * 
									FROM inserted 
									WHERE CreditType = @sCreditType AND
										  AgentCodeIn = @sAgentCodeIn AND
										  CustomerRID = @sCustomerRID AND
										  CurrCode = @sCurrCode
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
								    FROM deleted 
									WHERE CreditType = @sCreditType AND
										  AgentCodeIn = @sAgentCodeIn AND
										  CustomerRID = @sCustomerRID AND
										  CurrCode = @sCurrCode
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sCreditType, @sAgentCodeIn, @sCustomerRID, @sCurrCode
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetCreditBal] ADD CONSTRAINT [PK_TelebetCreditBal] PRIMARY KEY CLUSTERED  ([CreditType], [AgentCodeIn], [CustomerRID], [CurrCode]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'貴賓房玩法中, 可使用額度結餘', 'SCHEMA', N'dbo', 'TABLE', N'TelebetCreditBal', NULL, NULL
GO
