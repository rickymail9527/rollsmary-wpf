CREATE TABLE [dbo].[eExpTran] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             CONSTRAINT [DF__eExpTran__wCompN__10766AC2] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eExpTran__wCageC__116A8EFB] DEFAULT ('') NOT NULL,
    [wTranNo]              VARCHAR (14)    CONSTRAINT [DF__eExpTran__wTranN__705EA0EB] DEFAULT ('') NULL,
    [wDate]                DATE            NULL,
    [wCurDateTime]         DATETIME2 (7)   CONSTRAINT [DF__eExpTran__wCurDa__4BD727B2] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]               CHAR (1)        CONSTRAINT [DF__eExpTran__wShift__1446FBA6] DEFAULT ('') NULL,
    [wAgentCodeIn]         VARCHAR (14)    CONSTRAINT [DF__eExpTran__wAgent__153B1FDF] DEFAULT ('') NULL,
    [wCardCodeIn]          VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wCard__0BFD6516] DEFAULT ('') NULL,
    [wCustName]            NVARCHAR (200)  CONSTRAINT [DF__eExpTran__wCustN__162F4418] DEFAULT ('') NULL,
    [wShopName]            NVARCHAR (30)   NULL,
    [wExpTypeCode]         VARCHAR (30)    NULL,
    [wExpTargetCode]       VARCHAR (30)    NULL,
    [wExpCode]             VARCHAR (30)    CONSTRAINT [DF__eExpTran__wExpCo__17236851] DEFAULT ('') NULL,
    [wExpSubCode1]         VARCHAR (30)    CONSTRAINT [DF__eExpTran__wExpSu__18178C8A] DEFAULT ('') NULL,
    [wCurCode]             VARCHAR (3)     CONSTRAINT [DF__eExpTran__wCurCo__190BB0C3] DEFAULT ('') NULL,
    [wRoomNo]              NVARCHAR (200)  CONSTRAINT [DF__eExpTran__wRoomN__1AF3F935] DEFAULT ('') NULL,
    [wRoomCfmCode]         NVARCHAR (20)   CONSTRAINT [DF__eExpTran__wRoomC__1BE81D6E] DEFAULT ('') NULL,
    [wRoomBookDt]          DATETIME2 (7)   NULL,
    [wRoomCheckInDt]       DATETIME2 (7)   NULL,
    [wRoomDeptDt]          DATETIME2 (7)   NULL,
    [wNight]               INT             CONSTRAINT [DF_eExpTran_wNight] DEFAULT ((0)) NULL,
    [wUnit]                INT             CONSTRAINT [DF__eExpTran__wUnit__1CDC41A7] DEFAULT ((0)) NULL,
    [wPrice]               NUMERIC (18, 4) CONSTRAINT [DF__eExpTran__wPrice__1DD065E0] DEFAULT ((0)) NULL,
    [wRoomExpAmt]          NUMERIC (18, 4) CONSTRAINT [DF__eExpTran__wRoomE__1EC48A19] DEFAULT ((0)) NULL,
    [wAmount]              NUMERIC (18, 4) CONSTRAINT [DF__eExpTran__wAmoun__1FB8AE52] DEFAULT ((0)) NULL,
    [wExpLocation]         VARCHAR (2)     CONSTRAINT [DF__eExpTran__wExpLo__20ACD28B] DEFAULT ('') NULL,
    [wVoucherNo]           NVARCHAR (400)  CONSTRAINT [DF_eExpTran_wVoucherNo] DEFAULT ('') NULL,
    [wVoucherDt]           DATETIME2 (7)   NULL,
    [wRemark]              NVARCHAR (500)  CONSTRAINT [DF__eExpTran__wRemar__22951AFD] DEFAULT ('') NULL,
    [wPeriodCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eExpTran__wPerio__23893F36] DEFAULT ('') NULL,
    [wExpType]             VARCHAR (2)     CONSTRAINT [DF__tmp_ms_xx__wExpT__1B3FA8A6] DEFAULT ('') NULL,
    [wExpGroup]            VARCHAR (10)    CONSTRAINT [DF__tmp_ms_xx__wExpG__1C33CCDF] DEFAULT ('') NULL,
    [wDeductType]          VARCHAR (2)     CONSTRAINT [DF__tmp_ms_xx__wDedu__1D27F118] DEFAULT ('') NULL,
    [wPrtPage]             INT             CONSTRAINT [DF__eExpTran__wPrtPa__49CEE3AF] DEFAULT ((0)) NULL,
    [wPrtRow]              INT             CONSTRAINT [DF__eExpTran__wPrtRo__4AC307E8] DEFAULT ((0)) NULL,
    [wTotSetAmt]           NUMERIC (18, 4) CONSTRAINT [DF__tmp_ms_xx__wTotS__20045DC3] DEFAULT ((0)) NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eExpTran__wUpdDt__4CCB4BEB] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wRefRid]              BIGINT          NULL,
    [wReferId]             VARCHAR (40)    NULL,
    [wExpSite]             VARCHAR (10)    NULL,
    [wReferUpdBy]          NVARCHAR (30)   CONSTRAINT [DF__eExpTran__wRefer__68F2894D] DEFAULT ('') NULL,
    [wEliteCodeIn]         VARCHAR (14)    NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wIsAdj]               CHAR (1)        CONSTRAINT [DF__eExpTran__wIsAdj__69E6AD86] DEFAULT ('N') NOT NULL,
    [wForeignTranRefNo]    VARCHAR (20)    NULL,
    [wFxRateHKD]           NUMERIC (12, 6) NULL,
    [wFxRateRMB]           NUMERIC (12, 6) NULL,
    [wExpDesc]             NVARCHAR (200)  NULL,
    [wExtUpdBy]            NVARCHAR (50)   NULL,
    [wInvoiceDateTime_CRM] DATETIME2 (7)   NULL,
    [wAmountActual_CRM]    NUMERIC (18, 4) NULL,
    [wCardNo_CRM]          VARCHAR (100)   NULL,
    [wAuthorizer_CRM]      NVARCHAR (200)  NULL,
    [wExpCategory]         NVARCHAR (10)   CONSTRAINT [DF_eExpTran_wExpCategory] DEFAULT ('') NOT NULL,
    [wGuid]                VARCHAR (30)    DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eExpTran__0F824689] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






























GO





GO





GO





GO





GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM, replave wRefRid Later', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eExpTran', @level2type = N'COLUMN', @level2name = N'wReferId';


GO
CREATE NONCLUSTERED INDEX [PI_eExpTran05]
    ON [dbo].[eExpTran]([wSettleInstantTranNo] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eExpTran04]
    ON [dbo].[eExpTran]([wAgentCodeIn] ASC, [wPeriodCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eExpTran03]
    ON [dbo].[eExpTran]([wPeriodCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eExpTran02]
    ON [dbo].[eExpTran]([wExpGroup] ASC)
    INCLUDE([wAmount], [wCardCodeIn], [wExpType], [wPeriodCodeIn]);


GO
CREATE TRIGGER [dbo].[treExpTranLog] ON [dbo].[eExpTran]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END