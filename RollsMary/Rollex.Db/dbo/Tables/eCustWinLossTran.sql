CREATE TABLE [dbo].[eCustWinLossTran] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             CONSTRAINT [DF__eCustWinL__wComp__211A143B] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eCustWinL__wCage__220E3874] DEFAULT ('') NOT NULL,
    [wRollTranNo]          VARCHAR (14)    NULL,
    [wDate]                DATE            NOT NULL,
    [wCustName]            NVARCHAR (50)   NULL,
    [wCapitalRemark]       NVARCHAR (200)  NULL,
    [wLeaveRemark]         NVARCHAR (200)  NULL,
    [wCustRemark]          NVARCHAR (200)  NULL,
    [wLikeRemark]          NVARCHAR (200)  NULL,
    [wStartTime]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wEndTime]             DATETIME2 (7)   NULL,
    [wWinLoss]             NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossTran_wWinLoss] DEFAULT ((0)) NULL,
    [wTableCodeIn]         VARCHAR (14)    NULL,
    [wRealStartTime]       DATETIME2 (7)   NULL,
    [wRealEndTime]         DATETIME2 (7)   NULL,
    [wStatus]              CHAR (1)        NULL,
    [wRemark]              NVARCHAR (200)  NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCapitalAmt]          NUMERIC (18, 4) CONSTRAINT [DF__eCustWinL__wCapi__19F74A09] DEFAULT ((0)) NULL,
    [wCustomerRid]         BIGINT          NULL,
    [wRollingAmt]          NUMERIC (18, 4) NULL,
    [wBatchNo]             VARCHAR (14)    NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wOperateType]         VARCHAR (5)     NULL,
    [wPlayType]            VARCHAR (10)    NULL,
    [wRouteUsrID]          VARCHAR (50)    NULL,
    [wRouteSessionID]      VARCHAR (50)    NULL,
    [wAgentType]           VARCHAR (15)    NULL,
    [wRelateCustWLTranRID] BIGINT          NULL,
    [wIsShareGame]         CHAR (1)        CONSTRAINT [DF_eCustWinLossTran_wIsShareGame] DEFAULT ('N') NOT NULL,
    [wIsGambleTableUp]     CHAR (1)        CONSTRAINT [DF_eCustWinLossTran_wIsGambleTableUp] DEFAULT ('N') NOT NULL,
    [wGambleTableUpAmt]    NUMERIC (18, 4) NULL,
    [wPotentialSMS]        CHAR (1)        CONSTRAINT [DF_eCustWinLossTran_wPotentialSMS] DEFAULT ('N') NULL,
    [wSeatType]            VARCHAR (5)     CONSTRAINT [DF_eCustWinLossTran_wSeatType] DEFAULT ('SIT') NOT NULL,
    [wOccupiedTable]       CHAR (1)        CONSTRAINT [DF_eCustWinLossTran_wOccupiedTable] DEFAULT ('N') NOT NULL,
    [wGunterLogin]         VARCHAR (30)    CONSTRAINT [DF_eCustWinLossTran_wGunterLogin] DEFAULT ('') NOT NULL,
    [wGunterPassword]      VARCHAR (30)    CONSTRAINT [DF_eCustWinLossTran_wGunterPassword] DEFAULT ('') NOT NULL,
    [wSMSRemark]           NVARCHAR (200)  CONSTRAINT [DF_eCustWinLossTran_wSMSRemark] DEFAULT ('') NOT NULL,
    [wShowSMSRemark]       CHAR (1)        CONSTRAINT [DF_eCustWinLossTran_wShowSMSRemark] DEFAULT ('Y') NOT NULL,
    CONSTRAINT [PK_eCustWinLossTran] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);




























GO



GO



GO



GO



GO

GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Seat Type (坐, 企, etc ....)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wSeatType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'for SMS ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wSMSRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Show remark in SMS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wShowSMSRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'包枱 ( Y or N )', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wOccupiedTable';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'槍手密碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wGunterPassword';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'槍手登入名稱', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossTran', @level2type = N'COLUMN', @level2name = N'wGunterLogin';


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran07]
    ON [dbo].[eCustWinLossTran]([wRelateCustWLTranRID] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran06]
    ON [dbo].[eCustWinLossTran]([wUpdDt] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran05_wStatus]
    ON [dbo].[eCustWinLossTran]([wStatus] ASC)
    INCLUDE([wTableCodeIn]) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran03]
    ON [dbo].[eCustWinLossTran]([wRollTranNo] ASC, [RowID] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran02]
    ON [dbo].[eCustWinLossTran]([wCompNo] ASC, [wDate] ASC, [RowID] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossTran01]
    ON [dbo].[eCustWinLossTran]([wCompNo] ASC, [wStartTime] ASC, [RowID] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treCustWinLossTranLog] ON [dbo].[eCustWinLossTran]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, '', @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END