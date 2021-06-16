CREATE TABLE [dbo].[eForeignTran] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATETIME2 (7)   NOT NULL,
    [wShift]                  CHAR (10)       NOT NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wForeignTourNo]          VARCHAR (20)    NULL,
    [wRefNo]                  VARCHAR (20)    NULL,
    [wSPIOURefNo]             VARCHAR (15)    NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wCustomerRID]            BIGINT          NULL,
    [wCustCName]              NVARCHAR (50)   CONSTRAINT [DF__tmp_ms_xx__wCust__3D4C3E95] DEFAULT ('') NULL,
    [wForeignType]            VARCHAR (2)     NULL,
    [wStatus]                 VARCHAR (5)     CONSTRAINT [DF__tmp_ms_xx__wStat__3E4062CE] DEFAULT ('O') NOT NULL,
    [wStatusSMS]              VARCHAR (2)     CONSTRAINT [DF__tmp_ms_xx__wStat__3F348707] DEFAULT ('') NOT NULL,
    [wCurrCode]               VARCHAR (3)     NULL,
    [wCapital]                NUMERIC (18, 4) NULL,
    [wRolling]                NUMERIC (18, 4) NULL,
    [wWinLoss]                NUMERIC (18, 4) NULL,
    [wStartDate]              DATETIME2 (7)   NULL,
    [wEndDate]                DATETIME2 (7)   NULL,
    [wLastSeqNo]              INT             NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGameSiteCode]           VARCHAR (30)    NULL,
    [wCountryCode]            CHAR (3)        NULL,
    [wCustExtID]              NVARCHAR (50)   CONSTRAINT [DF_eForeignTran_wCustExtID] DEFAULT ('') NULL,
    [wCustExtName]            NVARCHAR (50)   CONSTRAINT [DF_eForeignTran_wCustExtName] DEFAULT ('') NULL,
    [wCompCommRate]           NUMERIC (18, 4) CONSTRAINT [DF_eForeignTran_wCompCommRate] DEFAULT ((0)) NULL,
    [wCompDrinkRate]          NUMERIC (18, 4) CONSTRAINT [DF_eForeignTran_wCompDrinkCommRate] DEFAULT ((0)) NULL,
    [wCompDiscountRebateRate] NUMERIC (18, 4) CONSTRAINT [DF_eForeignTran_wCompDiscountRebate] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_eForeignTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO
CREATE TRIGGER [dbo].[treForeignTranLog] ON [dbo].[eForeignTran]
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
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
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