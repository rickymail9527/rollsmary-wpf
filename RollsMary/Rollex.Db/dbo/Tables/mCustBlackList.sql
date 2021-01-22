CREATE TABLE [dbo].[mCustBlackList] (
    [RowID]        BIGINT         NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wCustCName]   NVARCHAR (30)  NOT NULL,
    [wCustEName]   NVARCHAR (40)  NOT NULL,
    [wSex]         CHAR (1)       NOT NULL,
    [wBirthDate]   DATE           NOT NULL,
    [wIDType]      VARCHAR (10)   NOT NULL,
    [wIDNo]        VARCHAR (30)   NOT NULL,
    [wRemark]      NVARCHAR (200) NULL,
    [wStatus]      CHAR (1)       NOT NULL,
    [wCurDateTime] DATETIME2 (7)  NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF_mCustBlackList_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mCustBlackList] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [UQ_mCustBlackList_CustName] UNIQUE NONCLUSTERED ([wCustCName] ASC, [wIDNo] ASC, [wCustEName] ASC)
);


GO
CREATE NONCLUSTERED INDEX [IX_mCustBlackList_BirthDate]
    ON [dbo].[mCustBlackList]([wBirthDate] ASC, [wCustCName] ASC, [wCustEName] ASC);


GO

CREATE TRIGGER [dbo].[trmCustBlackListLog] ON [dbo].[mCustBlackList]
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
        	SELECT 
            	RowID, wCompNo, '', '', wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, '', '', wUpdBy, wUpdDt, 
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