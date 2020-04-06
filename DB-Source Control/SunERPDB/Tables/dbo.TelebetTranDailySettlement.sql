CREATE TABLE [dbo].[TelebetTranDailySettlement]
(
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__39E294A9] DEFAULT ((0)),
[RollingC] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__3AD6B8E2] DEFAULT ((0)),
[RollingS] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__3BCADD1B] DEFAULT ((0)),
[RollingI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__3CBF0154] DEFAULT ((0)),
[RollingCI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__3DB3258D] DEFAULT ((0)),
[RollingMI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__3EA749C6] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranDailySettlement] ON [dbo].[TelebetTranDailySettlement]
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
			@sAdmissionID       BIGINT,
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
        	SELECT AdmissionID, CompNo, CageCodeIn FROM inserted
            UNION
            (SELECT AdmissionID, CompNo, CageCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAdmissionID, @sCompNo, @sCageCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE AdmissionID = @sAdmissionID AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE AdmissionID = @sAdmissionID AND
										  CompNo = @sCompNo AND
										  CageCodeIn = @sCageCodeIn
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAdmissionID, @sCompNo, @sCageCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[TelebetTranDailySettlement] ADD CONSTRAINT [PK__TelebetT__8BBBEEB0C81F10BF] PRIMARY KEY CLUSTERED  ([AdmissionID], [CageCodeIn], [PitDate]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'Staging, 每日未離場的臨時結算數', 'SCHEMA', N'dbo', 'TABLE', N'TelebetTranDailySettlement', NULL, NULL
GO
