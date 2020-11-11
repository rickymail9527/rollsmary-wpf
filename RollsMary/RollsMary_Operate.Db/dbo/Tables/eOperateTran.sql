CREATE TABLE [dbo].[eOperateTran] (
    [RowID]               BIGINT           IDENTITY (1, 1) NOT NULL,
    [wCompNo]             INT              NOT NULL,
    [wCageCodeIn]         VARCHAR (14)     NOT NULL,
    [wCurDateTime]        DATETIME2 (7)    CONSTRAINT [DF__eOperateT__wCurD__59FA5E80] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]               DATE             NOT NULL,
    [wShift]              CHAR (1)         NOT NULL,
    [wPeriodCodeIn]       VARCHAR (14)     NULL,
    [wRefNo]              VARCHAR (20)     NULL,
    [wSPIOURefNo]         VARCHAR (15)     NULL,
    [wIntroducer]         VARCHAR (14)     NULL,
    [wAgentCodeIn]        VARCHAR (14)     NOT NULL,
    [wCustomerRID]        BIGINT           NULL,
    [wCompCommRate]       NUMERIC (18, 4)  NULL,
    [wStatus]             CHAR (1)         CONSTRAINT [DF__eOperateT__wStat__05B12591] DEFAULT ('O') NOT NULL,
    [wStatusSMS]          CHAR (1)         CONSTRAINT [DF__tmp_ms_xx__wStat__759097B8] DEFAULT ('') NOT NULL,
    [wMutiplyPercentage]  NUMERIC (18, 4)  CONSTRAINT [DF__eOperateT__wMuti__276EDEB3] DEFAULT ((0)) NOT NULL,
    [wCapitalHKD]         NUMERIC (18, 4)  NULL,
    [wRollingHKD]         NUMERIC (18, 4)  NULL,
    [wWinLossHKD]         NUMERIC (18, 4)  NULL,
    [wUpdBy]              BIGINT           NOT NULL,
    [wUpdDt]              DATETIME2 (7)    CONSTRAINT [DF__eOperateT__wUpdD__5AEE82B9] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStartDate]          DATE             NULL,
    [wEndDate]            DATE             NULL,
    [wLastSeqNo]          INT              NULL,
    [wCustCName]          NVARCHAR (50)    CONSTRAINT [DF__eOperateT__wCust__29BA4734] DEFAULT ('') NULL,
    [wIsMainIntroduce]    CHAR (1)         CONSTRAINT [DF__eOperateT__wIsMa__3B6EE31B] DEFAULT ('Y') NULL,
    [wIsAllowSubmitRatio] CHAR (1)         CONSTRAINT [DF__eOperateT__wIsAl__6DFB2E3F] DEFAULT ('N') NULL,
    [wLastSubmitRatioDt]  DATETIME2 (7)    NULL,
    [wOccupiedPercentage] NUMERIC (18, 4)  CONSTRAINT [DF__eOperateT__wOccu__69367922] DEFAULT ((0)) NULL,
    [wNotifiedComp]       NVARCHAR (2000)  NULL,
    [wRefNoOutside]       VARCHAR (20)     CONSTRAINT [DF__eOperateT__wRefR__53315E13] DEFAULT ('') NULL,
    [wMultiplyOutside]    NUMERIC (18, 4)  CONSTRAINT [DF__eOperateT__wMult__2D27B809] DEFAULT ((0)) NOT NULL,
    [wCompGroup]          VARCHAR (50)     CONSTRAINT [DF__eOperateT__wComp__7739B45F] DEFAULT ('') NULL,
    [wIsBPlayCutOff]      CHAR (1)         CONSTRAINT [DF__eOperateT__wIsBP__2F10007B] DEFAULT ('N') NULL,
    [wFaceGroupGuid]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [eOperateTran_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
CREATE TRIGGER [dbo].[treOperateTranLog] ON [dbo].[eOperateTran]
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