CREATE TABLE [dbo].[eOperateTranSettleDtl] (
    [RowID]                 BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranSettleRID] BIGINT          NOT NULL,
    [wOperateTranRID]       BIGINT          NOT NULL,
    [wOperateTranDtlRID]    BIGINT          NOT NULL,
    [wCurDateTime]          DATETIME2 (7)   NOT NULL,
    [wSectionNo]            INT             NULL,
    [wOperateCompRID]       BIGINT          NULL,
    [wCommRate]             NUMERIC (18, 4) NULL,
    [wRatio]                NUMERIC (18, 4) NULL,
    [wMutiplyPercentage]    NUMERIC (18, 4) NOT NULL,
    [wRolling]              NUMERIC (18, 4) NOT NULL,
    [wWinLoss]              NUMERIC (18, 4) NOT NULL,
    [wCapital]              NUMERIC (18, 4) NOT NULL,
    [wCapitalTemp]          NUMERIC (18, 4) NULL,
    [wCapitalTempSMS]       NUMERIC (18, 4) NULL,
    [wCapitalTempSMSStr]    VARCHAR (100)   NULL,
    [wCapitalCommission]    NUMERIC (18, 4) NULL,
    [wCommissionHKD]        NUMERIC (18, 4) NULL,
    [wRealWinLossHKD]       NUMERIC (18, 4) NULL,
    [wUpdBy]                BIGINT          NOT NULL,
    [wUpdDt]                DATETIME2 (7)   NOT NULL,
    [wSettleDateTime]       DATETIME2 (7)   NULL,
    [wRemark]               NVARCHAR (1000) NULL,
    [wCommissionDiffHKD]    NUMERIC (18, 4) NULL,
    [wRealWinLossDiffHKD]   NUMERIC (18, 4) NULL,
    [wExchangeDiffHKD]      NUMERIC (18, 4) NULL,
    CONSTRAINT [PK_eOperateTranSettleDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
create TRIGGER [dbo].[treOperateTranSettleDtl] ON [dbo].[eOperateTranSettleDtl]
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
        	SELECT 
            	RowID, null, null, null, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, null, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END