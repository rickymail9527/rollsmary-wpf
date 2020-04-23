CREATE TABLE [dbo].[TelebetTranDailySnapshot]
(
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__TelebetTr__CrtTi__10CB707D] DEFAULT ([dbo].[fnUTC8Now]()),
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FundInTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__FundI__11BF94B6] DEFAULT ((0)),
[FundIn] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__FundI__12B3B8EF] DEFAULT ((0)),
[WithdrawalCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__13A7DD28] DEFAULT ((0)),
[WithdrawalWin] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__149C0161] DEFAULT ((0)),
[RollingTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__1590259A] DEFAULT ((0)),
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__168449D3] DEFAULT ((0)),
[WinLossTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__17786E0C] DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__186C9245] DEFAULT ((0)),
[TableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Table__1960B67E] DEFAULT ((0)),
[BetTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__BetTo__1A54DAB7] DEFAULT ((0)),
[Bet] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTran__Bet__1B48FEF0] DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDailySnapshot_Tips] DEFAULT ((0)),
[Exchange] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetTranDailySnapshot_Exchange] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treTelebetTranDailySnapshot] ON [dbo].[TelebetTranDailySnapshot]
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
ALTER TABLE [dbo].[TelebetTranDailySnapshot] ADD CONSTRAINT [PK__TelebetT__934310795D4BAE7E] PRIMARY KEY CLUSTERED  ([AdmissionID], [CageCodeIn], [PitDate], [HasSeat]) ON [OLTP_DFG]
GO
