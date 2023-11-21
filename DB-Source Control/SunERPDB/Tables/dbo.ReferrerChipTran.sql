CREATE TABLE [dbo].[ReferrerChipTran]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[ReferrerProfileRID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FxRate] [numeric] (12, 6) NOT NULL,
[Amt] [numeric] (18, 4) NOT NULL,
[TotSetAmt] [numeric] (18, 4) NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ReferrerC__IsTra__7EA69754] DEFAULT ('N'),
[CustomerRid] [bigint] NOT NULL,
[SysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ReferrerChipTran_SysRemark] DEFAULT (''),
[Remark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ReferrerChipTran_Remark] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF__ReferrerC__UpdDT__7F9ABB8D] DEFAULT ([dbo].[fnUTC8Now]()),
[AuthBy] [bigint] NOT NULL,
[RecordSource] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ReferrerChipTran_RecordSource] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:	Clifford
-- update the running balance of each comp and whole corp
-- =============================================
CREATE TRIGGER [dbo].[treReferrerChipTranInsert] ON [dbo].[ReferrerChipTran]
WITH EXECUTE AS CALLER
INSTEAD OF INSERT
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @RowID BIGINT,
        @CrtTimestamp DATETIME2(7),
        @ReferrerProfileRID BIGINT,
        @CompNo INT,
        @CageCodeIn VARCHAR(14),
        @TranType VARCHAR(2),
        @SubType VARCHAR(10),
        @CurrCode VARCHAR(3),
        @FxRate NUMERIC(12, 6),
        @Amt NUMERIC(18, 4),
        @TotSetAmt NUMERIC(18, 4),
        @UUID VARCHAR(30),
        @IsTransfer CHAR(1),
        @CustomerRid BIGINT,
        @SysRemark NVARCHAR(1500),
        @Remark NVARCHAR(1500),
        @UpdBy BIGINT,
        @UpdDT DATETIME2(7),
        @AuthBy BIGINT,
		@RecordSource VARCHAR(10);
	
	DECLARE 
	@sChipTranAmt NUMERIC(18, 4) = 0,
	@sTotSetAmt NUMERIC(18, 4) = 0

	declare @sContext_info varbinary(128), @sNow datetime2(7) = getdate(),@wLocationGrp VARCHAR(15)

	set @sContext_info = CONTEXT_INFO()
	
	select * into #Inserted from Inserted 
    
	-- Make sure mAgentBal has related Records
    INSERT INTO 
    	ReferrerBal(ReferrerProfileRID,CurrCode,ChipAmt)
    SELECT
    	ct.ReferrerProfileRID, ct.CurrCode, 0
	FROM
    	#Inserted ct
    LEFT JOIN
    	ReferrerBal ab
	ON ct.ReferrerProfileRID = ab.ReferrerProfileRID
		AND ct.CurrCode = ab.CurrCode
    WHERE
    	ab.ReferrerProfileRID IS NULL
    GROUP BY
    	ct.ReferrerProfileRID, ct.CurrCode
        

    -- 存卡
	declare cuTemp cursor for
		select RowID, CrtTimestamp, ReferrerProfileRID, CompNo, CageCodeIn, TranType, SubType, CurrCode, FxRate, Amt, TotSetAmt, UUID, IsTransfer, CustomerRid, SysRemark, Remark, UpdBy, UpdDT, AuthBy, RecordSource
			from #Inserted 
			order by CrtTimestamp 

	open cuTemp
	fetch from cuTemp into @RowID, @CrtTimestamp, @ReferrerProfileRID, @CompNo, @CageCodeIn, @TranType, @SubType, @CurrCode, @FxRate, @Amt, @TotSetAmt, @UUID, @IsTransfer, @CustomerRid, @SysRemark, @Remark, @UpdBy, @UpdDT, @AuthBy, @RecordSource
	while @@FETCH_STATUS = 0 BEGIN
		
		SELECT 
		@sTotSetAmt = SUM(mab.ChipAmt)
		FROM ReferrerBal mab	
		WHERE ReferrerProfileRID = @ReferrerProfileRID
			AND mab.CurrCode = @CurrCode	

		SET @sTotSetAmt = ROUND(@sTotSetAmt + (case when @TranType = 'CS' then 1 else -1 end) * @Amt,4)

		------------------------------------------------------------------------------------------
		UPDATE #Inserted
		SET TotSetAmt = @sTotSetAmt
		WHERE RowID = @RowID
 

		BEGIN
			DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
			DECLARE @sRtnCodeLog INT;
			DECLARE @sErrMessageLog NVARCHAR(MAX)		
			BEGIN TRY
				SET @sChipTranAmt = (case when @TranType='CS' then 1 else -1 end) * @Amt 

				BEGIN
					update ReferrerBal 
					set ChipAmt += @sChipTranAmt
						where ReferrerProfileRID = @ReferrerProfileRID and CurrCode = @CurrCode						
				END
			END TRY
			BEGIN CATCH				
				set @vLogInfo = 
						'<ReferrerProfileRID:' + fns.ToString(@ReferrerProfileRID) + '>'
						+ '<Error:'+ isnull(cast(ERROR_NUMBER() as nvarchar),'') +':'+ isnull(ERROR_MESSAGE(),'') +'>'	
				SELECT @sProc = OBJECT_NAME(@@PROCID)
				EXEC spa.WriteErrorLog @CompNo, @CompNo, @sProc, @vLogInfo, @sRtnCodeLog output, @sErrMessageLog output
			END CATCH
		END
		

		fetch from cuTemp into @RowID, @CrtTimestamp, @ReferrerProfileRID, @CompNo, @CageCodeIn, @TranType, @SubType, @CurrCode, @FxRate, @Amt, @TotSetAmt, @UUID, @IsTransfer, @CustomerRid, @SysRemark, @Remark, @UpdBy, @UpdDT, @AuthBy, @RecordSource
	end
	
	insert into ReferrerChipTran (RowID, CrtTimestamp, ReferrerProfileRID, CompNo, CageCodeIn, TranType, SubType, CurrCode, FxRate, Amt, TotSetAmt, UUID, IsTransfer, CustomerRid, SysRemark, Remark, UpdBy, UpdDT, AuthBy, RecordSource)
    SELECT RowID, CrtTimestamp, ReferrerProfileRID, CompNo, CageCodeIn, TranType, SubType, CurrCode, FxRate, Amt, TotSetAmt, UUID, IsTransfer, CustomerRid, SysRemark, Remark, UpdBy, UpdDT, AuthBy, RecordSource
    FROM #Inserted

	close cuTemp
	deallocate cuTemp
END


GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create TRIGGER [dbo].[treReferrerChipTranLog] ON [dbo].[ReferrerChipTran]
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
        	SELECT RowID FROM inserted
            UNION
            (SELECT RowID FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[ReferrerChipTran] ADD CONSTRAINT [PK__Referrer__FFEE74519A67F00F] PRIMARY KEY CLUSTERED ([RowID])
GO
