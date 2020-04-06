CREATE TABLE [dbo].[TelebetTranSettle]
(
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollTypeCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[SettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollingAmt] [numeric] (18, 4) NOT NULL,
[CommRate] [numeric] (18, 4) NOT NULL,
[DrinkRate] [numeric] (18, 4) NOT NULL,
[SettleCommission] [numeric] (18, 4) NOT NULL,
[SettleDrink] [numeric] (18, 4) NOT NULL,
[SettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranSettle] ON [dbo].[TelebetTranSettle]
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
			@sAdmissionID       BIGINT,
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
        	SELECT CompNo, CageCodeIn, AdmissionID, AgentCodeIn FROM inserted
            UNION
            (SELECT CompNo, CageCodeIn, AdmissionID, AgentCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sCompNo, @sCageCodeIn, @sAdmissionID, @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  AdmissionID = @sAdmissionID AND
										  AgentCodeIn = @sAgentCodeIn
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  AdmissionID = @sAdmissionID AND
										  AgentCodeIn = @sAgentCodeIn
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sCompNo, @sCageCodeIn, @sAdmissionID, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetTranSettle] ADD CONSTRAINT [PK_TelebetTranSettle_1] PRIMARY KEY CLUSTERED  ([CompNo], [CageCodeIn], [AdmissionID], [AgentCodeIn], [YearMth], [RecType], [RollTypeCode]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'電投結算', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranSettle', NULL, NULL
GO
