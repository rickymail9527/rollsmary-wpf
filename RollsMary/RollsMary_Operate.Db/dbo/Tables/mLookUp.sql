CREATE TABLE [dbo].[mLookUp] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (15)   NOT NULL,
    [wCode]        VARCHAR (30)   CONSTRAINT [DF__mLookUp__wCode__690797E6] DEFAULT ('') NOT NULL,
    [wSeqNo]       SMALLINT       CONSTRAINT [DF__mLookUp__wSeqNo__540E11AE] DEFAULT ((0)) NULL,
    [wTitle]       NVARCHAR (50)  NULL,
    [wDescr]       NVARCHAR (500) NULL,
    [wActive]      CHAR (1)       CONSTRAINT [DF__mLookUp__wActive__550235E7] DEFAULT ('Y') NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF__mLookUp__wUpdDt__6BE40491] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUserLineGrp] NVARCHAR (10)  CONSTRAINT [DF__mLookUp__wUserLi__6CD828CA] DEFAULT ('GLOBAL') NOT NULL,
    [wParentCode]  VARCHAR (15)   NULL,
    [wCanEdit]     CHAR (1)       CONSTRAINT [DF__mLookUp__wCanEdi__6DCC4D03] DEFAULT ('N') NOT NULL,
    [wCanSelect]   CHAR (1)       CONSTRAINT [DF__mLookUp__wCanSel__6EC0713C] DEFAULT ('Y') NOT NULL,
    CONSTRAINT [PK_mLookUp] PRIMARY KEY CLUSTERED ([wType] ASC, [wCode] ASC, [wActive] ASC, [wUserLineGrp] ASC)
);





GO



CREATE TRIGGER [dbo].[trmLookUpLog] ON [dbo].[mLookUp]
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