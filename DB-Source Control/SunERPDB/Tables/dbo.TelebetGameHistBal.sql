CREATE TABLE [dbo].[TelebetGameHistBal]
(
[AdmissionID] [bigint] NOT NULL,
[CustCurTableBal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetGameHistBal_BetAmt] DEFAULT ((0)),
[RollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetGameHistBal_RollingAmt] DEFAULT ((0)),
[BetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetGameHistBal_BetAmt_1] DEFAULT ((0)),
[WinlossAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetGameHistBal_WinlossAmt] DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetGameHistBal_Tips] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetGameHistBal] ON [dbo].[TelebetGameHistBal]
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
			@sAdmissionID		BIGINT,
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
        	SELECT AdmissionID FROM inserted
            UNION
            (SELECT AdmissionID FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAdmissionID
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * 
									FROM inserted 
									WHERE AdmissionID = @sAdmissionID
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
								    FROM deleted 
									WHERE AdmissionID = @sAdmissionID
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAdmissionID
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetGameHistBal] ADD CONSTRAINT [PK_TelebetGameHistBal] PRIMARY KEY CLUSTERED  ([AdmissionID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'Staging, 由 game history 總結幾項關鍵金額', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'投注金額, 預備定將來要做 雙面轉碼 Turnover ', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', 'COLUMN', N'BetAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'客人枱面數, 暫時用來客人離場 check sum 用', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', 'COLUMN', N'CustCurTableBal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼金額, 由 game history中, 所有下數投注而來', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', 'COLUMN', N'RollingAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'水錢', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', 'COLUMN', N'Tips'
GO
EXEC sp_addextendedproperty N'MS_Description', N'輸贏數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetGameHistBal', 'COLUMN', N'WinlossAmt'
GO
