CREATE TABLE [dbo].[PitTranCust]
(
[RowID] [bigint] NOT NULL,
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranCust_PitTranRID] DEFAULT ((0)),
[CustType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranCust_CustType] DEFAULT (''),
[ReferRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranCust_CustomerRID] DEFAULT ((0)),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_PitTranCust_CustName] DEFAULT (''),
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_PitTranCust_NickName] DEFAULT (''),
[CustRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranCust_CustRemark] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranCust_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranCust_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[IsCust] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranCust_IsCust] DEFAULT ('N')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePitTranCust] ON [dbo].[PitTranCust]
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

			,@pPitDate			DATE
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
        	SELECT RowID, 0, '', '', UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowId FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowId FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[PitTranCust] ADD CONSTRAINT [PK_PitTranCust] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_PitTranCust_02] ON [dbo].[PitTranCust] ([CustType], [ReferRID]) INCLUDE ([PitTranRID], [RowID], [UpdBy], [UpdDT])
GO
CREATE UNIQUE NONCLUSTERED INDEX [PitTranCust_idx01] ON [dbo].[PitTranCust] ([PitTranRID], [ReferRID], [CustName], [CustType], [IsCust])
GO
