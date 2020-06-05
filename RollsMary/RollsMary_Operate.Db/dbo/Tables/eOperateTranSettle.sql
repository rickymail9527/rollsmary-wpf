CREATE TABLE [dbo].[eOperateTranSettle] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID]         BIGINT          NULL,
    [wCompNo]                 INT             NULL,
    [wCurDateTime]            DATETIME2 (7)   CONSTRAINT [DF__eOperateT__wCurD__60A75C0F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wDate]                   DATE            NULL,
    [wShift]                  CHAR (1)        NULL,
    [wOperateCompRID]         BIGINT          NULL,
    [wOperateCompDtlRID]      BIGINT          NULL,
    [wAgentCodeIn]            VARCHAR (14)    NULL,
    [wShare]                  NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wShar__70B608AB] DEFAULT ((0)) NOT NULL,
    [wCommRate]               NUMERIC (18, 4) NOT NULL,
    [wRatio]                  NUMERIC (18, 4) NULL,
    [wCapitalCurrCode]        VARCHAR (3)     NULL,
    [wCapitalCommission]      NUMERIC (18, 4) NULL,
    [wCapitalRealWinLoss_Org] NUMERIC (18, 4) NULL,
    [wCapitalRealWinLoss]     NUMERIC (18, 4) NULL,
    [wCustCurrCode]           VARCHAR (3)     NULL,
    [wCustCommission]         NUMERIC (18, 4) NULL,
    [wCustRealWinLoss]        NUMERIC (18, 4) NULL,
    [wCommissionHKD]          NUMERIC (18, 4) NULL,
    [wRealWinLossHKD]         NUMERIC (18, 4) NULL,
    [wRealWinLossDiffHKD]     NUMERIC (18, 4) NULL,
    [wCommissionDiffHKD]      NUMERIC (18, 4) NULL,
    [wExchangeDiffHKD]        NUMERIC (18, 4) NULL,
    [wProfitRatio]            NUMERIC (18, 4) NULL,
    [wSettleDateTime]         DATETIME2 (7)   NULL,
    [wType]                   VARCHAR (20)    NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   CONSTRAINT [DF__eOperateT__wUpdD__619B8048] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wSettleCurrCode]         VARCHAR (3)     CONSTRAINT [DF_eOperateTranSettle_wSettleCurrCode] DEFAULT ('HKD') NOT NULL,
    [wSettleCommission]       NUMERIC (18, 4) NULL,
    [wSettleRealWinLoss]      NUMERIC (18, 4) NULL,
    [wSettleRealWinLossDiff]  NUMERIC (18, 4) NULL,
    [wSettleCommissionDiff]   NUMERIC (18, 4) NULL,
    [wSettleExchangeDiff]     NUMERIC (18, 4) NULL,
    CONSTRAINT [eOperateTranSettle_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO

CREATE TRIGGER [dbo].[treOperateTranSettle] ON [dbo].[eOperateTranSettle]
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
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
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