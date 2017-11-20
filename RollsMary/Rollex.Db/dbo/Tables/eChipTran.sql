CREATE TABLE [dbo].[eChipTran] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             CONSTRAINT [DF__eChipTran__wComp__5614BF03] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eChipTran__wCage__37D1C5B3] DEFAULT ('') NOT NULL,
    [wDate]                DATE            NOT NULL,
    [wCurDateTime]         DATETIME2 (7)   CONSTRAINT [DF__eChipTran__wCurD__35E7E693] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]               CHAR (1)        CONSTRAINT [DF__eChipTran__wShif__57FD0775] DEFAULT ('') NOT NULL,
    [wOrgDate]             DATETIME2 (7)   NOT NULL,
    [wCounter]             VARCHAR (2)     CONSTRAINT [DF__eChipTran__wCoun__58F12BAE] DEFAULT ('') NOT NULL,
    [wTranType]            VARCHAR (2)     CONSTRAINT [DF__eChipTran__wTran__59E54FE7] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]         VARCHAR (14)    CONSTRAINT [DF__eChipTran__wAgen__5AD97420] DEFAULT ('') NOT NULL,
    [wDepositor]           NVARCHAR (50)   CONSTRAINT [DF__eChipTran__wDepo__5BCD9859] DEFAULT ('') NULL,
    [wRefNo]               VARCHAR (15)    NULL,
    [wChipCode]            VARCHAR (10)    CONSTRAINT [DF__eChipTran__wChip__5CC1BC92] DEFAULT ('') NOT NULL,
    [wCashChip]            NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wCash__5DB5E0CB] DEFAULT ((0)) NOT NULL,
    [wNNChip]              NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wNNCh__5EAA0504] DEFAULT ((0)) NOT NULL,
    [wCashChip_ToNew]      NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wCash__5F9E293D] DEFAULT ((0)) NULL,
    [wNNChip_ToNew]        NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wNNCh__60924D76] DEFAULT ((0)) NULL,
    [wStoreType]           VARCHAR (10)    CONSTRAINT [DF__eChipTran__wStor__618671AF] DEFAULT ('') NULL,
    [wType]                CHAR (1)        CONSTRAINT [DF__eChipTran__wType__627A95E8] DEFAULT ('') NULL,
    [wSysRemark]           NVARCHAR (1500) NULL,
    [wRemark]              NVARCHAR (1500) CONSTRAINT [DF__eChipTran__wRema__636EBA21] DEFAULT ('') NULL,
    [wStatus]              CHAR (1)        NULL,
    [wLastSettleDate]      DATE            NULL,
    [wTotSetAmt_Cash]      NUMERIC (18, 4) CONSTRAINT [DF_eChipTran_wTotSetAmt] DEFAULT ((0)) NULL,
    [wTotSetAmt_NN]        NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wTotS__65570293] DEFAULT ((0)) NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wPrtPage]             INT             CONSTRAINT [DF__eChipTran__wPrtP__664B26CC] DEFAULT ((0)) NULL,
    [wPrtRow]              INT             CONSTRAINT [DF__eChipTran__wPrtR__673F4B05] DEFAULT ((0)) NULL,
    [wLinkRefNo]           VARCHAR (15)    NULL,
    [wGuid]                VARCHAR (30)    NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eChipTran__wUpdD__36DC0ACC] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wGrpTotAmt_Cash]      NUMERIC (18, 4) CONSTRAINT [DF__eChipTran__wGrpT__68336F3E] DEFAULT ((0)) NULL,
    [wIsInternal]          CHAR (1)        CONSTRAINT [DF__eChipTran__wIsIn__69279377] DEFAULT ('N') NOT NULL,
    [wIsInterest]          CHAR (1)        CONSTRAINT [DF__eChipTran__wIsIn__6A1BB7B0] DEFAULT ('N') NOT NULL,
    [wInterestYearMth]     VARCHAR (6)     CONSTRAINT [DF__eChipTran__wInte__6B0FDBE9] DEFAULT ('') NULL,
    [wAuthBy]              BIGINT          NULL,
    [wIOURefNo]            VARCHAR (15)    CONSTRAINT [DF__eChipTran__wIOUR__6C040022] DEFAULT ('') NULL,
    [wGuidType]            VARCHAR (15)    NULL,
    [wCustomerRid]         BIGINT          NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wMonthlyRowID]        BIGINT          NULL,
    [wToken]               VARCHAR (40)    NULL,
    [wIsTransfer]          CHAR (1)        CONSTRAINT [DF__eChipTran__wIsTr__6CF8245B] DEFAULT ('N') NOT NULL,
    [wLocGrpTotAmt_Cash]   NUMERIC (18, 4) NULL,
    [wTotAmt_Store]        NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wTotA__220D6D1D] DEFAULT ((0)) NOT NULL,
    [wGrpTotAmt_Store]     NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wGrpT__23019156] DEFAULT ((0)) NOT NULL,
    [wLocTotAmt_Store]     NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wLocT__24E9D9C8] DEFAULT ((0)) NOT NULL,
    [wTotAmt_Win]          NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wTotA__25DDFE01] DEFAULT ((0)) NOT NULL,
    [wGrpTotAmt_Win]       NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wGrpT__26D2223A] DEFAULT ((0)) NOT NULL,
    [wLocTotAmt_Win]       NUMERIC (18, 6) CONSTRAINT [DF__eChipTran__wLocT__27C64673] DEFAULT ((0)) NOT NULL,
    [wLineGrp]             NVARCHAR (10)   NULL,
    CONSTRAINT [PK__eChipTra__FFEE7450815EAF5F] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
);


















































GO



GO





GO





GO





GO





GO





GO

GO

GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'本廳結存 Win', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wTotAmt_Win';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'本廳結存 Store C', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wTotAmt_Store';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'地區結存 Win', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wLocTotAmt_Win';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'地區結存 Store C', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wLocTotAmt_Store';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'集團結存 Win', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wGrpTotAmt_Win';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'集團結存 Store C', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eChipTran', @level2type = N'COLUMN', @level2name = N'wGrpTotAmt_Store';


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran10]
    ON [dbo].[eChipTran]([wRefNo] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran09]
    ON [dbo].[eChipTran]([wGuid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran08]
    ON [dbo].[eChipTran]([wType] ASC, [wCompNo] ASC, [wCageCodeIn] ASC, [wCounter] ASC, [wCurrCode] ASC, [wStoreType] ASC, [wTranType] ASC)
    INCLUDE([wAgentCodeIn], [wCashChip])
    ON [PRIMARY];




GO
CREATE NONCLUSTERED INDEX [PI_eChipTran07]
    ON [dbo].[eChipTran]([wCompNo] ASC, [wTranType] ASC, [wType] ASC, [wStatus] ASC)
    INCLUDE([wAgentCodeIn], [wCashChip], [wCurrCode], [wNNChip], [wTotSetAmt_Cash], [wTotSetAmt_NN]);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran06]
    ON [dbo].[eChipTran]([wDate] ASC)
    INCLUDE([wAgentCodeIn], [wCashChip], [wCompNo], [wCurDateTime], [wCustomerRid], [wNNChip], [wRemark], [wShift], [wTranType], [wType], [wUpdBy]);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran05]
    ON [dbo].[eChipTran]([wAgentCodeIn] ASC, [wSettleInstantTranNo] ASC)
    INCLUDE([wCashChip], [wCompNo]);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran04]
    ON [dbo].[eChipTran]([wCurDateTime] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eChipTran02]
    ON [dbo].[eChipTran]([wAgentCodeIn] ASC);


GO
CREATE CLUSTERED INDEX [PI_eChipTran01]
    ON [dbo].[eChipTran]([wCompNo] ASC);


GO
CREATE NONCLUSTERED INDEX [eChipTran_idx]
    ON [dbo].[eChipTran]([wCompNo] ASC, [wCageCodeIn] ASC, [wType] ASC);


GO
CREATE TRIGGER [dbo].[treChipTranLog] ON [dbo].[eChipTran]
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
GO
-- =============================================
-- Author:	Clifford
-- update the running balance of each comp and whole corp
-- =============================================
CREATE TRIGGER [dbo].[treChipTranInsert] ON [dbo].[eChipTran]
WITH EXECUTE AS CALLER
INSTEAD OF INSERT
AS
BEGIN
	SET NOCOUNT ON;
	declare @RowID bigint, @wCompNo int, @wCageCodeIn VARCHAR(14), @wCounter VARCHAR(2), @wAgentCodeIn varchar(14), @wCashChip NUMERIC(18, 4), @wTranType varchar(2), 
		@wType varchar(10), @wCurDateTime datetime2(7), @wCurrCode VARCHAR(3), @wStoreType VARCHAR(10), @wLineGrp nvarchar(10)
	
	DECLARE 
	@wTotSetAmt_Cash NUMERIC(18, 4) = 0
	,@wGrpTotSetAmt_Cash NUMERIC(18, 4) = 0
	,@wLocGrpTotSetAmt_Cash NUMERIC(18, 4) = 0

	,@wTotAmt_Store NUMERIC(18, 4) = 0
	,@wGrpTotAmt_Store NUMERIC(18, 4) = 0
	,@wLocTotAmt_Store NUMERIC(18, 4) = 0

	,@wTotAmt_Win NUMERIC(18, 4) = 0
	,@wGrpTotAmt_Win NUMERIC(18, 4) = 0
	,@wLocTotAmt_Win NUMERIC(18, 4) = 0

	declare @sCashChipTranAmt NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Store NUMERIC(18, 4) = 0
	,@sCashChipTranAmt_Win NUMERIC(18, 4) = 0
	
	declare @sContext_info varbinary(128), @sNow datetime2(7) = getdate(),@wLocationGrp VARCHAR(15)

	set @sContext_info = CONTEXT_INFO()

	IF EXISTS(SELECT 1 FROM inserted WHERE wType = 'I' AND ISNULL(wRefNo, '') = '') BEGIN
    	RAISERROR('treChipTranInsert: ChipTran.wType=''I'', but empty RefNo', 16, 1);
    END
    
	select * into #Inserted from Inserted 

	--update Inserted lineGrp if the comp have this agent line grp counter
	UPDATE i
	SET
		wLineGrp = ma.wLineGrp
	FROM #Inserted i
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = i.wAgentCodeIn
	INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = i.wCompNo AND mclg.wCageCodeIn = i.wCageCodeIn AND mclg.wLineGrp = ma.wLineGrp
	WHERE mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
    
    -- Make sure mAgentBal has related Records
    INSERT INTO 
    	mAgentBal(wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wMthInterestAmt, wCapitalAmt, wFreezeAmt, wYellowAmt, wOperateAmt, wHoldChipAmt, wLineGrp)
    SELECT
    	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, 0, 0, 0, 0, 0, 0, ISNULL(ct.wLineGrp,'')
	FROM
    	#Inserted ct
    LEFT JOIN
    	mAgentBal ab
	ON ct.wAgentCodeIn = ab.wAgentCodeIn
		AND ct.wCompNo = ab.wCompNo
		AND ct.wCageCodeIn = ab.wCageCodeIn
		AND ct.wCounter = ab.wCounter
		AND ct.wCurrCode = ab.wCurrCode
		AND ISNULL(ct.wLineGrp, '') = ISNULL(ab.wLineGrp, '')
    WHERE
    	ab.wAgentCodeIn IS NULL
    GROUP BY
    	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, ct.wLineGrp
        
    -- 存單
    IF EXISTS(SELECT 1 FROM #Inserted WHERE wType = 'I') BEGIN
    	WITH cteThisTranBal AS (
        	SELECT
            	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, wAmount = SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END), ct.wLineGrp
            FROM
            	#Inserted ct
            WHERE
            	ct.wType = 'I'
            GROUP BY
            	ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, ct.wLineGrp
        )
    
		UPDATE
        	ab
        SET
        	wStoreChip = ab.wStoreChip + bal.wAmount
        FROM
        	cteThisTranBal bal
        INNER JOIN
        	mAgentBal ab
		ON bal.wAgentCodeIn = ab.wAgentCodeIn
			AND bal.wCompNo = ab.wCompNo
			AND bal.wCageCodeIn = ab.wCageCodeIn
			AND bal.wCounter = ab.wCounter
			AND bal.wCurrCode = ab.wCurrCode
			AND ISNULL(bal.wLineGrp, '') = ISNULL(ab.wLineGrp, '')
        WHERE
        	ISNULL(bal.wAmount, 0) != 0		
    END
    
    -- 存卡
	declare cuTemp cursor for
		select RowID, wCompNo, wCageCodeIn, wCounter, wAgentCodeIn, wCashChip, wTranType, wType, wCurDateTime, wCurrCode, ISNULL(wStoreType,'STORE_C'), wLineGrp
			from #Inserted 
			where wType = 'B'
			order by wCurDateTime 

	open cuTemp
	fetch from cuTemp into @RowID, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wCashChip, @wTranType, @wType, @wCurDateTime, @wCurrCode, @wStoreType, @wLineGrp
	while @@FETCH_STATUS = 0 BEGIN
		SELECT @wLocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @wCompNo
		
		-- New Code need test
		
		SELECT 
		@wTotSetAmt_Cash = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wStoreCashChip ELSE 0 END)
		,@wTotAmt_Store = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wChip_Store ELSE 0 END)
		,@wTotAmt_Win = SUM(CASE WHEN mab.wCompNo = @wCompNo AND mab.wCageCodeIn = @wCageCodeIn THEN wChip_Win ELSE 0 END)

		,@wLocGrpTotSetAmt_Cash = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wStoreCashChip ELSE 0 END)
		,@wLocTotAmt_Store = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wChip_Store ELSE 0 END)
		,@wLocTotAmt_Win = SUM(CASE WHEN wLocationGrp = @wLocationGrp THEN wChip_Win ELSE 0 END) 

		,@wGrpTotSetAmt_Cash = SUM(wStoreCashChip)
		,@wGrpTotAmt_Store = SUM(wChip_Store)
		,@wGrpTotAmt_Win = SUM(wChip_Win)
		FROM mAgentBal mab
		INNER JOIN mCompany mc
			ON mab.wCompNo = mc.wCompNo
		WHERE wAgentCodeIn = @wAgentCodeIn
			AND mab.wCurrCode = @wCurrCode

		SET @wTotSetAmt_Cash = ROUND(@wTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip,4)
		SET @wTotAmt_Store = ROUND(@wTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END,4)
		SET @wTotAmt_Win = ROUND(@wTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END,4)
		
		SET @wGrpTotSetAmt_Cash = ROUND(@wGrpTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip,4)
		SET @wGrpTotAmt_Store = ROUND(@wGrpTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END,4)
		SET @wGrpTotAmt_Win = ROUND(@wGrpTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END,4)

		SET @wLocGrpTotSetAmt_Cash = ROUND(@wLocGrpTotSetAmt_Cash + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip,4)
		SET @wLocTotAmt_Store = ROUND(@wLocTotAmt_Store + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END,4)
		SET @wLocTotAmt_Win = ROUND(@wLocTotAmt_Win + (case when @wTranType = 'CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END,4)
		
		------------------------------------------------------------------------------------------

		UPDATE #Inserted
		SET wTotSetAmt_Cash = @wTotSetAmt_Cash
			,wGrpTotAmt_Cash = @wGrpTotSetAmt_Cash
			,wLocGrpTotAmt_Cash = @wLocGrpTotSetAmt_Cash

			,wTotAmt_Store = @wTotAmt_Store
			,wGrpTotAmt_Store = @wGrpTotAmt_Store
			,wLocTotAmt_Store = @wLocTotAmt_Store

			,wTotAmt_Win = @wTotAmt_Win
			,wGrpTotAmt_Win = @wGrpTotAmt_Win
			,wLocTotAmt_Win = @wLocTotAmt_Win			
		WHERE RowID = @RowID
 

		if @wType = 'B' begin
			DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
			DECLARE @sRtnCodeLog INT;
			DECLARE @sErrMessageLog NVARCHAR(MAX)		
			begin try
				set @sCashChipTranAmt = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip 
				SET @sCashChipTranAmt_Store = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'STORE_C' THEN 1 ELSE 0 END 
				SET @sCashChipTranAmt_Win = (case when @wTranType='CS' then 1 else -1 end) * @wCashChip * CASE WHEN @wStoreType = 'WIN' THEN 1 ELSE 0 END  

				if not exists (select wAgentCodeIn from mAgentBal where wAgentCodeIn = @wAgentCodeIn and wCompNo=@wCompNo AND wCageCodeIn=@wCageCodeIn AND wCounter=@wCounter and wCurrCode=@wCurrCode ) begin
					Insert into mAgentBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wStoreCashChip, wCurrCode, wChip_Store, wChip_Win) 
					VALUES (@wAgentCodeIn, @wCompNo, @wCageCodeIn, @wCounter, @sCashChipTranAmt, @wCurrCode, @sCashChipTranAmt_Store, @sCashChipTranAmt_Win)
				end
				else begin
					update mAgentBal 
					set wStoreCashChip += @sCashChipTranAmt
						,wChip_Store += @sCashChipTranAmt_Store
						,wChip_Win += @sCashChipTranAmt_Win
						where wAgentCodeIn = @wAgentCodeIn and wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter and wCurrCode = @wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')
				end
			end try
			begin catch				
				set @vLogInfo = 
						'<AgentCodeIn:' + fns.ToString(@wAgentCodeIn) + '>'
						+ '<CompNo:' + fns.ToString(@wCompNo) + '>'
						+ '<Error:'+ isnull(cast(ERROR_NUMBER() as nvarchar),'') +':'+ isnull(ERROR_MESSAGE(),'') +'>'	
				SELECT @sProc = OBJECT_NAME(@@PROCID)
				exec spa.WriteErrorLog @wCompNo, @wCompNo, @sProc, @vLogInfo, @sRtnCodeLog output, @sErrMessageLog output
			end catch
		end

		fetch from cuTemp into @RowID, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wCashChip, @wTranType, @wType, @wCurDateTime, @wCurrCode, @wStoreType, @wLineGrp
	end
	
	insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, 
			wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark, wStatus, wLastSettleDate, 
			wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, 
			wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, 
			wToken, wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win)
    select
    	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, 
		wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, ISNULL(wStoreType,'STORE_C'), wType, wSysRemark, wRemark, wStatus, wLastSettleDate, 
		wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, 
		wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, 
		wToken, ISNULL(wIsTransfer, 'N'),wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win
    FROM #Inserted

	close cuTemp
	deallocate cuTemp
END