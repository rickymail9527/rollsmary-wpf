CREATE TABLE [dbo].[PitShift]
(
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitShift_CompNo_1] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_CageCodeIn_1] DEFAULT (''),
[PitDate] [date] NOT NULL CONSTRAINT [DF_PitShift_PitDate] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_PitYear] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_PitMonth] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_CrtTimestamp_1] DEFAULT ([dbo].[fnUTC8Now]()),
[StartDT] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_StartDT_1] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDT] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_EndDT] DEFAULT ('2099-12-31 00:00:00'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitShift_UpdBy_1] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_UpdDT_1] DEFAULT ([dbo].[fnUTC8Now]()),
[IsShiftSumPeriod] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_IsShiftSumPeriod] DEFAULT ('N')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trePitShift] ON [dbo].[PitShift]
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
        	SELECT PitDate, CompNo, CageCodeIn, '', UpdBy, UpdDt FROM inserted
            UNION
            (SELECT PitDate, CompNo, CageCodeIn, '', UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @pPitDate, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE PitDate = @pPitDate AND CageCodeIn = @sCageCodeIn FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE PitDate = @pPitDate AND CageCodeIn = @sCageCodeIn FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @pPitDate, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[PitShift] ADD CONSTRAINT [PK_PitShift] PRIMARY KEY CLUSTERED  ([CompNo], [CageCodeIn], [PitDate]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PitTran_idx01] ON [dbo].[PitShift] ([CageCodeIn], [StartDT], [EndDT]) INCLUDE ([PitDate]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y - 圍數進行中 / S - 停止圍數 / N - 沒有進行圍數', 'SCHEMA', N'dbo', 'TABLE', N'PitShift', 'COLUMN', N'IsShiftSumPeriod'
GO
