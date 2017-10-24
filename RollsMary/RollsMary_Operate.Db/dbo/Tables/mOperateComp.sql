CREATE TABLE [dbo].[mOperateComp] (
    [RowID]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCName]                   NVARCHAR (50)   CONSTRAINT [DF__mOperateC__wCNam__58DE7F1A] DEFAULT ('') NOT NULL,
    [wStatus]                  CHAR (1)        CONSTRAINT [DF__mOperateC__wStat__59D2A353] DEFAULT ('A') NOT NULL,
    [wCreateDateTime]          DATETIME2 (7)   CONSTRAINT [DF__mOperateC__wCrea__5AC6C78C] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRemark]                  NVARCHAR (1000) NULL,
    [wTerminatedDateTime]      DATETIME2 (7)   NULL,
    [wMain]                    BIT             CONSTRAINT [DF__mOperateC__wMain__34D6F425] DEFAULT ((0)) NOT NULL,
    [wCompGrp]                 VARCHAR (15)    NULL,
    [wCompGrpMain]             BIT             CONSTRAINT [DF__mOperateC__wComp__06703FA0] DEFAULT ((0)) NULL,
    [wUpdBy]                   BIGINT          NULL,
    [wUpdDt]                   DATETIME2 (7)   CONSTRAINT [DF__mOperateC__wUpdD__6E01572D] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCommRate]                NUMERIC (18, 4) CONSTRAINT [DF__mOperateC__wComm__6F589B75] DEFAULT ((0)) NOT NULL,
    [wAppBidTakeRest]          CHAR (1)        CONSTRAINT [DF__mOperateC__wAppB__6A2A9D5B] DEFAULT ('Y') NOT NULL,
    [wIsOutside]               CHAR (1)        CONSTRAINT [DF__mOperateC__wIsOu__3A30A61F] DEFAULT ('N') NOT NULL,
    [wCredit]                  NUMERIC (18, 4) NULL,
    [wCompGroup]               VARCHAR (30)    CONSTRAINT [DF__mOperateC__wComp__067BF7EF] DEFAULT ('') NOT NULL,
    [wIsCheckCredit]           CHAR (1)        CONSTRAINT [DF_mOperateComp_wIsCheckCredit] DEFAULT ('N') NOT NULL,
    [wIsCheckCreditAddCapital] CHAR (1)        CONSTRAINT [DF__mOperateC__wIsCh__73BA3083] DEFAULT ('N') NOT NULL,
    [wCreditHoldMultiple]      NUMERIC (4, 2)  NULL,
    [wIsMainComp]              CHAR (1)        CONSTRAINT [DF__mOperateC__wIsMa__74AE54BC] DEFAULT ('N') NULL,
    [wIsSystem]                CHAR (1)        CONSTRAINT [DF__mOperateC__wIsSy__0C85DE4D] DEFAULT ('N') NULL,
    [wIsOperateComp]           CHAR (1)        DEFAULT ('Y') NULL,
    CONSTRAINT [mOperateComp_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO


CREATE TRIGGER [dbo].[trmOperateCompLog] ON [dbo].[mOperateComp]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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
        	SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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