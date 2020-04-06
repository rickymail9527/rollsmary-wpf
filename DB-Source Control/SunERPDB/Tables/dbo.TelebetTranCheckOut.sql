CREATE TABLE [dbo].[TelebetTranCheckOut]
(
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[FundInAmt] [numeric] (18, 4) NOT NULL,
[WinLoss] [numeric] (18, 4) NOT NULL,
[WithdrawalCapital] [numeric] (18, 4) NOT NULL,
[WithdrawalWin] [numeric] (18, 4) NOT NULL,
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranCheckOut_Tips] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranCheckOut] ON [dbo].[TelebetTranCheckOut]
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
        	SELECT CompNo, CageCodeIn, AdmissionID FROM inserted
            UNION
            (SELECT CompNo, CageCodeIn, AdmissionID FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sCompNo, @sCageCodeIn, @sAdmissionID
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  AdmissionID = @sAdmissionID
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn AND
										  AdmissionID = @sAdmissionID
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sCompNo, @sCageCodeIn, @sAdmissionID
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetTranCheckOut] ADD CONSTRAINT [PK_TelebetTranCheckOut] PRIMARY KEY CLUSTERED  ([CompNo], [CageCodeIn], [AdmissionID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'電投離場', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranCheckOut', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'水錢', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranCheckOut', 'COLUMN', N'Tips'
GO
