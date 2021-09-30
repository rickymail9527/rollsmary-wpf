CREATE TABLE [dbo].[eCapitalTran] (
    [RowID]             BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]           INT             CONSTRAINT [DF__eCapitalT__wComp__22951AFD] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]       VARCHAR (14)    CONSTRAINT [DF__eCapitalT__wCage__23893F36] DEFAULT ('') NOT NULL,
    [wDate]             DATE            NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   CONSTRAINT [DF__eCapitalT__wCurD__31233176] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]            CHAR (1)        CONSTRAINT [DF__eCapitalT__wShif__247D636F] DEFAULT ('') NOT NULL,
    [wCounter]          VARCHAR (2)     CONSTRAINT [DF_eCapitalTran_wCounter] DEFAULT ('1') NOT NULL,
    [wOrgDate]          DATETIME2 (7)   NOT NULL,
    [wTranType]         CHAR (2)        CONSTRAINT [DF__eCapitalT__wTran__257187A8] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)    CONSTRAINT [DF__eCapitalT__wAgen__2665ABE1] DEFAULT ('') NOT NULL,
    [wDepositor]        NVARCHAR (50)   CONSTRAINT [DF__eCapitalT__wDepo__2759D01A] DEFAULT ('') NULL,
    [wRefNo]            VARCHAR (15)    NULL,
    [wChipCode]         VARCHAR (10)    CONSTRAINT [DF__eCapitalT__wChip__284DF453] DEFAULT ('') NOT NULL,
    [wAmount]           NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wAmou__2942188C] DEFAULT ((0)) NOT NULL,
    [wAmount_ToNew]     NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wAmou__2A363CC5] DEFAULT ((0)) NULL,
    [wDayIssueInterest] SMALLINT        NULL,
    [wType]             CHAR (1)        CONSTRAINT [DF__eCapitalT__wType__2B2A60FE] DEFAULT ('') NOT NULL,
    [wSysRemark]        NVARCHAR (1500) NULL,
    [wRemark]           NVARCHAR (1500) CONSTRAINT [DF__eCapitalT__wRema__2C1E8537] DEFAULT ('') NULL,
    [wStatus]           CHAR (1)        CONSTRAINT [DF__eCapitalT__wStat__2D12A970] DEFAULT ('O') NOT NULL,
    [wLastSettleDate]   DATE            NULL,
    [wTotSetAmt]        NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wTotS__2E06CDA9] DEFAULT ((0)) NOT NULL,
    [wGrpTotAmt]        NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wGrpT__2EFAF1E2] DEFAULT ((0)) NOT NULL,
    [wPeriodCodeIn]     VARCHAR (14)    NULL,
    [wPrtPage]          INT             CONSTRAINT [DF__eCapitalT__wPrtP__2FEF161B] DEFAULT ((0)) NOT NULL,
    [wPrtRow]           INT             CONSTRAINT [DF__eCapitalT__wPrtR__30E33A54] DEFAULT ((0)) NOT NULL,
    [wLinkRefNo]        VARCHAR (15)    NULL,
    [wGuid]             VARCHAR (30)    NULL,
    [wUpdBy]            BIGINT          NULL,
    [wUpdDt]            DATETIME2 (7)   CONSTRAINT [DF__eCapitalT__wUpdD__321755AF] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wIsInternal]       CHAR (1)        CONSTRAINT [DF__eCapitalT__wIsIn__31D75E8D] DEFAULT ('N') NOT NULL,
    [wIsInterest]       CHAR (1)        CONSTRAINT [DF__eCapitalT__wIsIn__32CB82C6] DEFAULT ('N') NOT NULL,
    [wInterestYearMth]  VARCHAR (6)     CONSTRAINT [DF__eCapitalT__wInte__33BFA6FF] DEFAULT ('') NOT NULL,
    [wAuthBy]           BIGINT          NULL,
    [wCustomerRid]      BIGINT          NULL,
    [wRate]             NUMERIC (7, 4)  NULL,
    [wIsIncludeCredit]  CHAR (1)        CONSTRAINT [DF__eCapitalT__wIsIn__34B3CB38] DEFAULT ('N') NULL,
    [wVoidRid]          BIGINT          NULL,
    [wIsVoid]           CHAR (1)        CONSTRAINT [DF_eCapitalTran_wIsVoid] DEFAULT ('N') NULL,
    [wIOURid]           BIGINT          NULL,
    [wIOUType]          VARCHAR (10)    NULL,
    [wIOURefNo]         VARCHAR (15)    NULL,
    [wFreezeType]       VARCHAR (10)    NULL,
    [wOperateRefNo]     VARCHAR (20)    CONSTRAINT [DF__eCapitalT__wOper__369C13AA] DEFAULT ('') NULL,
    [wForeignRefNo]     VARCHAR (20)    NULL,
    [wForeignTourNo]    VARCHAR (20)    NULL,
    [wCurrCode]         VARCHAR (3)     NULL,
    [wFxRate]           NUMERIC (12, 6) NULL,
    [wAmountHKD]        NUMERIC (18, 6) NULL,
    [wAmount_ToNewHKD]  NUMERIC (18, 6) NULL,
    [wTotSetAmtHKD]     NUMERIC (18, 6) NULL,
    [wGrpTotAmtHKD]     NUMERIC (18, 6) NULL,
    [wToken]            VARCHAR (40)    NULL,
    [wMType]            VARCHAR (10)    NULL,
    [wBPlayRefNo]       VARCHAR (20)    NULL,
    [wFBPlayRefNo]      VARCHAR (20)    NULL,
    [wTelbSessionID]    VARCHAR (50)    NULL,
    [wLineGrp]          NVARCHAR (10)   NULL,
    [wTelebetRid]       BIGINT          NULL,
    [wTelebetSessionID] BIGINT          NULL,
    CONSTRAINT [PK__eCapital__FFEE74508F7D9571] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
);










































GO



GO





GO

GO

GO

GO
CREATE NONCLUSTERED INDEX [IdxNC_eCapitalTran_03]
    ON [dbo].[eCapitalTran]([wGuid] ASC);


GO
CREATE NONCLUSTERED INDEX [IdxNC_eCapitalTran_02_wType]
    ON [dbo].[eCapitalTran]([wType] ASC, [wMType] ASC)
    INCLUDE([wAgentCodeIn], [wAmountHKD], [wCompNo], [wTranType]);


GO
CREATE CLUSTERED INDEX [IdxC_eCapitalTran_01_wAgentCodeIn]
    ON [dbo].[eCapitalTran]([wAgentCodeIn] ASC, [wType] ASC);


GO
CREATE TRIGGER [dbo].[treCapitalTranUpdate] ON [dbo].[eCapitalTran]
WITH EXECUTE AS CALLER
FOR UPDATE
AS
BEGIN
	SET NOCOUNT ON;
    SET IDENTITY_INSERT dbo.eCapitalTran ON;
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
    DECLARE 
    	@RowId			BIGINT,
    	@wCompNo		INT, 
		@wCageCodeIn	VARCHAR(14),
		@wCounter		VARCHAR(2),
        @wAgentCodeIn	VARCHAR(20), 
		@wCurrCode		VARCHAR(5),
		@wFxRate		NUMERIC(12,6), 
        @wAmount		NUMERIC(18,6), 
		@wAmountHKD		NUMERIC(18,6), 
        @wTotSetAmt		NUMERIC(18,6), 
        @wGrpTotAmt		NUMERIC(18,6), 	
        @wType			VARCHAR(2),
		@wTranType		VARCHAR(2),
		@wCurDateTime	DATETIME2(7),
		@wDate			DATETIME,
		@wLinkRefNo		VARCHAR(15),
		@wIOURid		BIGINT,
		@wIOUType		VARCHAR(10),
		@wIOURefNo		VARCHAR(15),
		@wLocationGrp	VARCHAR(15),
		@wLineGrp		NVARCHAR(10)
        
    select * into #Inserted from Inserted 
    select * into #Deleted from Deleted 

	UPDATE i
	SET
		wLineGrp = ma.wLineGrp
	FROM #Inserted i
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = i.wAgentCodeIn
	INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = i.wCompNo AND mclg.wCageCodeIn = ma.wCageCodeIn AND mclg.wLineGrp = ma.wLineGrp
	WHERE mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1

	declare cuTemp cursor for
		select 
        	i.RowID, i.wCompNo, i.wCageCodeIn, i.wCounter, i.wAgentCodeIn, 
            (CASE WHEN i.wTranType = 'CS' THEN 1 ELSE -1 END * i.wAmount) - (CASE WHEN d.wTranType = 'CS' THEN 1 ELSE -1 END * d.wAmount), 
            i.wTranType, i.wType, i.wCurDateTime , i.wLinkRefNo, i.wDate, i.wIOURid, i.wIOUType, i.wIOURefNo,i.wCurrCode,i.wFxRate,(CASE WHEN i.wTranType = 'CS' THEN 1 ELSE -1 END * i.wAmountHKD) - (CASE WHEN d.wTranType = 'CS' THEN 1 ELSE -1 END * d.wAmountHKD)
			,i.wLineGrp
			from #Inserted i
            inner join
            	#Deleted d ON i.RowID = d.RowID
            WHERE
            	i.wType = 'H' OR i.wType = 'S' OR i.wType = 'C'
			order by wCurDateTime 
	open cuTemp
    fetch from cuTemp into @RowId, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wIOUType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD, @wLineGrp
    while @@FETCH_STATUS = 0 begin
    
    	-- UPDATE mAgentBal for the current Balance for each Transaction
	    IF (SELECT COUNT(*) FROM mAgentBal WHERE wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter and wCurrCode = @wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')) = 1 BEGIN
    		UPDATE 
            	mAgentBal 
            SET 
	            wMthInterestAmt		= 	ISNULL(wMthInterestAmt,0)	 + CASE WHEN @wType = 'M' THEN @wAmount ELSE 0 END,
            	wCapitalAmt 		= 	ISNULL(wCapitalAmt,0) 		 + CASE WHEN @wType = 'S' THEN @wAmount ELSE 0 END,
				wForeignCapitalAmt  =	ISNULL(wForeignCapitalAmt,0) + CASE WHEN @wType = 'C' THEN @wAmount ELSE 0 END,
                wFreezeAmt 			= 	ISNULL(wFreezeAmt,0) 		 + CASE WHEN @wType = 'F' THEN @wAmount ELSE 0 END,
                wYellowAmt	 		= 	ISNULL(wYellowAmt,0) 		 + CASE WHEN @wType = 'Y' THEN @wAmount ELSE 0 END,
				wHoldChipAmt		=	ISNULL(wHoldChipAmt,0) 		 + CASE WHEN @wType = 'H' THEN @wAmount ELSE 0 END,
				wOperateAmt			=	ISNULL(wOperateAmt,0) 		 + CASE WHEN @wType = 'O' THEN @wAmount ELSE 0 END
            WHERE 
            	wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter and wCurrCode = @wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')
	    END
    	ELSE BEGIN
	    	INSERT INTO 
            	mAgentBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, wYellowAmt,wHoldChipAmt,wOperateAmt, wLineGrp)
            SELECT
            	@wAgentCodeIn, @wCompNo, @wCageCodeIn, @wCounter,@wCurrCode, 0, 
                CASE WHEN @wType = 'M' THEN @wAmount ELSE 0 END, 
                CASE WHEN @wType = 'S' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'C' THEN @wAmount ELSE 0 END,
                CASE WHEN @wType = 'F' THEN @wAmount ELSE 0 END,
                CASE WHEN @wType = 'Y' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'H' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'O' THEN @wAmount ELSE 0 END,
				ISNULL(@wLineGrp,'')
    	END
        SELECT @wLocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @wCompNo
        -- UPDATE BACK THE Balance of the transaction
		SELECT
        	@wTotSetAmt = 	ISNULL(SUM(CASE WHEN a.wCompNo = ab.wCompNo AND a.wCageCodeIn = ab.wCageCodeIn THEN (
            					CASE a.wType
			    		--WHEN 'M' THEN ab.wMthInterestAmt 
                    				WHEN 'S' THEN ab.wCapitalAmt 
									WHEN 'C' THEN ab.wForeignCapitalAmt 
                                	WHEN 'F' THEN ab.wFreezeAmt
                                	WHEN 'Y' THEN ab.wYellowAmt
									WHEN 'H' THEN ab.wHoldChipAmt
									WHEN 'O' THEN ab.wOperateAmt
                                    ELSE 0
                				END) 
            				ELSE 0 END),0),
            @wGrpTotAmt = 	ISNULL(SUM(
            					CASE a.wType
			                		WHEN 'M' THEN ab.wMthInterestAmt 
                    				WHEN 'S' THEN ab.wCapitalAmt 
									WHEN 'C' THEN ab.wForeignCapitalAmt 
                                	WHEN 'F' THEN ab.wFreezeAmt
                                	WHEN 'Y' THEN ab.wYellowAmt
									WHEN 'H' THEN ab.wHoldChipAmt
									WHEN 'O' THEN ab.wOperateAmt
 ELSE 0
  END),0)
        FROM
        	#Inserted a
       LEFT JOIN
        	mAgentBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn and ab.wCurrCode = @wCurrCode
		INNER JOIN 
			mCompany mc ON mc.wCompNo = ab.wCompNo
        WHERE
        	a.RowId = @RowId
		AND 
			mc.wLocationGrp = @wLocationGrp

		-- Update eCapitalTranFreezeDtl where Freeze Type
        /* Hold: Required Further check the condition for Freeze IOU
		IF (@wType = 'F') BEGIN
			Declare @sIOUAgentCodeIn nvarchar(18)
			IF (Select count(*) from eCapitalTranFreezeDtl Where wAgentCodeIn = @wAgentCodeIn And wIOUType = @wIOUType And wIOURefNo = @wIOURefNo) >0 BEGIN
				Update fd Set wFreezeAmt = wFreezeAmt + (CASE WHEN @wAmount >0 THEN @wAmount ELSE 0 END),
							  wSettleAmt = wSettleAmt + (CASE WHEN @wAmount <0 THEN @wAmount * -1 ELSE 0 END),
							  wEndDate = (CASE WHEN (wFreezeAmt + (CASE WHEN @wAmount >0 THEN @wAmount ELSE 0 END)) -
												    (wSettleAmt + (CASE WHEN @wAmount <0 THEN @wAmount * -1 ELSE 0 END)) = 0 
											THEN convert(date, @wDate) ELSE null END)
					From eCapitalTranFreezeDtl fd 
					Where wAgentCodeIn = @wAgentCodeIn And wIOUType = @wIOUType And wIOURefNo = @wIOURefNo
			END
			ELSE BEGIN
				IF (@wIOUType = 'IOU') BEGIN
					Select @sIOUAgentCodeIn = iou.wAgentCodeIn From eIOUTran iou Where iou.RowID = @wIOURid
				END
				ELSE IF (@wIOUType ='SP') BEGIN
					Select @sIOUAgentCodeIn = iou.wAgentCodeIn From eSpecialIOUTran iou Where iou.RowID = @wIOURid
				END
				---
				Insert into eCapitalTranFreezeDtl (wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate)
					Select @wAgentCodeIn, @sIOUAgentCodeIn, @wIOURid, @wIOUType, @wIOURefNo, convert(date, @wDate), (CASE WHEN @wAmount >0 THEN @wAmount ELSE 0 END),
						   (CASE WHEN @wAmount <0 THEN @wAmount * -1 ELSE 0 END), null;
			END 
		END
		*/
		-- Update eCapitalTran - TotSetAmt, wGrpTotAmt
		UPDATE
			#Inserted
		SET
			wTotSetAmt = wTotSetAmt + @wAmount,
			wTotSetAmtHKD = (wTotSetAmt + @wAmount) * wFxRate,
			wGrpTotAmt = wGrpTotAmt + @wAmount,
			wGrpTotAmtHKD = (wGrpTotAmt + @wAmount) * wFxRate
		WHERE
			RowID = @RowId
        
    	FETCH FROM cuTemp INTO @RowId, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wIOUType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD,@wLineGrp
    END
    
   	CLOSE cuTemp
	DEALLOCATE cuTemp
    
    --SUBMIT transactions for Trigger Type is Instead Of
    --insert into 
    --	eCapitalTran(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy)
  --select 
    --	wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy
    --from #Inserted
    
    UPDATE
		ct
    SET
        wGrpTotAmt = i.wGrpTotAmt,
		wGrpTotAmtHKD = i.wGrpTotAmt * ISNULL(ct.wFxRate,1)
    FROM
    	eCapitalTran ct
    INNER JOIN
    	#Inserted i ON ct.RowID = i.RowID
    WHERE
    	ct.wGrpTotAmt != i.wGrpTotAmt
        
    UPDATE
		ct
    SET
        wTotSetAmt = i.wTotSetAmt,
		wTotSetAmtHKD = i.wTotSetAmt * ISNULL(ct.wFxRate,1)
    FROM
    	eCapitalTran ct
    INNER JOIN
    	#Inserted i ON ct.RowID = i.RowID
    WHERE
    	ct.wTotSetAmt != i.wTotSetAmt
    AND
    	i.wType NOT IN ('M','H')
	END
END
GO
CREATE TRIGGER [dbo].[treCapitalTranLog] ON [dbo].[eCapitalTran]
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
        	@sTableName			NVARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(20),
	        @sAgentCodeIn		VARCHAR(20),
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
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE TRIGGER [dbo].[treCapitalTranInsert] ON [dbo].[eCapitalTran]
WITH EXECUTE AS CALLER
FOR INSERT
AS
BEGIN
	SET NOCOUNT ON;
    SET IDENTITY_INSERT dbo.eCapitalTran ON;
    DECLARE 
    	@RowId			BIGINT,
    	@wCompNo		INT, 
		@wCageCodeIn	VARCHAR(14),
		@wCounter		VARCHAR(2),
        @wAgentCodeIn	VARCHAR(20), 
		@wCurrCode		VARCHAR(5),
		@wFxRate		NUMERIC(12,6),
        @wAmount		NUMERIC(18,6), 
		@wAmountHKD		NUMERIC(18,6), 
        @wTotSetAmt		NUMERIC(18,6), 
        @wGrpTotAmt		NUMERIC(18,6), 	
        @wType			VARCHAR(2),
		@wTranType		VARCHAR(2),
		@wCurDateTime	DATETIME2(7),
		@wDate			DATETIME,
		@wLinkRefNo		VARCHAR(15),
		@wIOURid		BIGINT,
		@wMType			VARCHAR(10),
		@wIOURefNo		VARCHAR(15),
		@wLocationGrp	VARCHAR(15),
        @wLineGrp		NVARCHAR(10)

    select * into #Inserted from Inserted 

	UPDATE i
	SET
		wLineGrp = ma.wLineGrp
	FROM #Inserted i
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = i.wAgentCodeIn
	INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = i.wCompNo AND mclg.wCageCodeIn = ma.wCageCodeIn AND mclg.wLineGrp = ma.wLineGrp
	WHERE mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1

	declare cuTemp cursor for
		select RowID, wCompNo, wCageCodeIn, wCounter, wAgentCodeIn, CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount, wTranType, wType, wCurDateTime ,wLinkRefNo, wDate, wIOURid, wIOUType, wIOURefNo,wCurrCode,wFxRate, CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmountHKD
			, isnull(wLineGrp,'')
			from #Inserted 
			order by wCurDateTime 
	open cuTemp
    fetch from cuTemp into @RowId, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wMType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD
    ,@wLineGrp
	while @@FETCH_STATUS = 0 begin
    
    	-- UPDATE mAgentBal for the current Balance for each Transaction
	    IF (SELECT COUNT(*) FROM mAgentBal WHERE wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter AND wCurrCode =@wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')) = 1 BEGIN
    		UPDATE 
            	mAgentBal 
            SET 
	            wMthInterestAmt		= 	ISNULL(wMthInterestAmt,0)	 + CASE WHEN @wType = 'M' THEN @wAmount ELSE 0 END,
            	wCapitalAmt 		= 	ISNULL(wCapitalAmt,0) 		 + CASE WHEN @wType = 'S' THEN @wAmount ELSE 0 END,
				wForeignCapitalAmt  =	ISNULL(wForeignCapitalAmt,0) + CASE WHEN @wType = 'C' THEN @wAmount ELSE 0 END,
                wFreezeAmt 			= 	ISNULL(wFreezeAmt,0) 		 + CASE WHEN @wType = 'F' THEN @wAmount ELSE 0 END,
                wYellowAmt	 		= 	ISNULL(wYellowAmt,0) 		 + CASE WHEN @wType = 'Y' THEN @wAmount ELSE 0 END,
				wHoldChipAmt		=	ISNULL(wHoldChipAmt,0) 		 + CASE WHEN @wType = 'H' THEN @wAmount ELSE 0 END,
				wOperateAmt			=	ISNULL(wOperateAmt,0) 		 + CASE WHEN @wType = 'O' THEN @wAmount ELSE 0 END,
				wGroupMarkerAmt		=	ISNULL(wGroupMarkerAmt,0) 	 + CASE WHEN @wType = 'G' THEN @wAmount ELSE 0 END
            WHERE 
            	wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn AND wCounter = @wCounter and wCurrCode = @wCurrCode AND ISNULL(wLineGrp,'') = ISNULL(@wLineGrp,'')
	    END
    	ELSE BEGIN
	    	INSERT INTO 
            	mAgentBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wStoreCashChip, wCurrCode, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, wYellowAmt,wHoldChipAmt,wOperateAmt,wGroupMarkerAmt,wLineGrp)
            SELECT
            	@wAgentCodeIn, @wCompNo, @wCageCodeIn, @wCounter, 0, 
				@wCurrCode,
                CASE WHEN @wType = 'M' THEN @wAmount ELSE 0 END, 
                CASE WHEN @wType = 'S' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'C' THEN @wAmount ELSE 0 END,
                CASE WHEN @wType = 'F' THEN @wAmount ELSE 0 END,
                CASE WHEN @wType = 'Y' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'H' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'O' THEN @wAmount ELSE 0 END,
				CASE WHEN @wType = 'G' THEN @wAmount ELSE 0 END,
				ISNULL(@wLineGrp,'')
    	END
        
		SELECT @wLocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @wCompNo
        -- UPDATE BACK THE Balance of the transaction
		SELECT
        	@wTotSetAmt = 	ISNULL(SUM(CASE WHEN a.wCompNo = ab.wCompNo AND a.wCageCodeIn = ab.wCageCodeIn THEN (
            					CASE a.wType
			                		--WHEN 'M' THEN ab.wMthInterestAmt 
                    				WHEN 'S' THEN ab.wCapitalAmt 
									WHEN 'C' THEN ab.wForeignCapitalAmt 
                                	WHEN 'F' THEN ab.wFreezeAmt
                                	WHEN 'Y' THEN ab.wYellowAmt
									WHEN 'H' THEN ab.wHoldChipAmt
									WHEN 'O' THEN ab.wOperateAmt
									WHEN 'G' THEN ab.wOperateAmt
                                    ELSE 0
                				END) 
            				ELSE 0 END),0),
            @wGrpTotAmt = 	ISNULL(SUM(
            					CASE a.wType
			                		WHEN 'M' THEN ab.wMthInterestAmt 
                    				WHEN 'S' THEN ab.wCapitalAmt 
									WHEN 'C' THEN ab.wForeignCapitalAmt 
                                	WHEN 'F' THEN ab.wFreezeAmt
                                	WHEN 'Y' THEN ab.wYellowAmt
									WHEN 'H' THEN ab.wHoldChipAmt
									WHEN 'O' THEN ab.wOperateAmt
									WHEN 'G' THEN ab.wOperateAmt
                                    ELSE 0
                        END),0)
        FROM
        	#Inserted a
        LEFT JOIN
        	mAgentBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn and ab.wCurrCode = @wCurrCode 
			--AND ISNULL(ab.wLineGrp,'') = ISNULL(@wLineGrp,'')
		INNER JOIN mCompany mc ON mc.wCompNo = ab.wCompNo
        WHERE
        	a.RowId = @RowId
		--Jay Request Just Group by CurrCode Not Group LocationGrp
		--AND 
		--	mc.wLocationGrp = @wLocationGrp

		-- Update eCapitalTranFreezeDtl where Freeze Type
		IF (@wType = 'F') BEGIN
			DECLARE @sIOUAgentCodeIn VARCHAR(14)
			IF (@wMType = 'IOU' OR @wMType = 'CH') BEGIN
				Select @sIOUAgentCodeIn = iou.wAgentCodeIn From eIOUTran iou Where iou.RowID = @wIOURid
			END
			ELSE IF (@wMType ='F' or @wMType ='Y') BEGIN
				Select @sIOUAgentCodeIn = iou.wAgentCodeIn From eSpecialIOUTran iou Where iou.RowID = @wIOURid
			END

            DECLARE @sFreezeAmt NUMERIC(18,6), @sSettleAmt NUMERIC(18,6), @sFreezeAmtHKD NUMERIC(18,6), @sSettleAmtHKD NUMERIC(18,6)
			DECLARE @sPreRowID bigint

			IF @wAmount < 0 AND (Select count(*) from eCapitalTranFreezeDtl Where wAgentCodeIn = @wAgentCodeIn And wIOUType = @wMType And wIOURefNo = @wIOURefNo AND wEndDate IS NULL) >0 BEGIN
				DECLARE @sTotalSettle numeric(18,6) = @wAmount * -1
				DECLARE @sTotalSettleHKD numeric(18,6) = @wAmountHKD * -1
				WHILE (@sTotalSettle > 0) BEGIN
					SELECT TOP 1 @sFreezeAmt = wFreezeAmt,
					@sSettleAmt = wSettleAmt + (CASE WHEN @wAmount < 0 THEN CASE WHEN @sTotalSettle > wFreezeAmt THEN wFreezeAmt ELSE @sTotalSettle END ELSE 0 END),
					@sFreezeAmtHKD = wFreezeAmtHKD,
					@sSettleAmtHKD = wSettleAmtHKD + (CASE WHEN @wAmountHKD < 0 THEN CASE WHEN @sTotalSettleHKD > wFreezeAmtHKD THEN wFreezeAmtHKD ELSE @sTotalSettleHKD END ELSE 0 END),
					@sPreRowID = fd.RowID
					From eCapitalTranFreezeDtl fd 
					Where wAgentCodeIn = @wAgentCodeIn And wIOUType = @wMType And wIOURefNo = @wIOURefNo AND wEndDate IS NULL
					ORDER BY fd.wOrgDate, fd.wStartDate

					Update fd Set wFreezeAmt = @sFreezeAmt,
						  wSettleAmt = @sFreezeAmt,
						  wFreezeAmtHKD = @sFreezeAmtHKD,
						  wSettleAmtHKD = @sFreezeAmtHKD,
						  wFxRate= @wFxRate,
						  wEndDate = convert(date, @wDate)
					From eCapitalTranFreezeDtl fd 
					Where RowID = @sPreRowID

					SET @sTotalSettle = @sTotalSettle - @sSettleAmt
					SET @sTotalSettleHKD = @sTotalSettleHKD - @sSettleAmtHKD

					IF @sFreezeAmt > @sSettleAmt BEGIN
						INSERT INTO dbo.eCapitalTranFreezeDtl
						(
						    --RowID - this column value is auto-generated
						    wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt,
						    wEndDate, wCurrCode, wFxRate, wFreezeAmtHKD, wSettleAmtHKD, wOrgDate, wOrgRowID
						)
						SELECT wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, convert(date, @wDate), @sFreezeAmt - @sSettleAmt, 0,
							 NULL, wCurrCode, wFxRate, @sFreezeAmtHKD - @sSettleAmtHKD, 0, wOrgDate, ISNULL(wOrgRowID, ectfd.RowID)
							 FROM dbo.eCapitalTranFreezeDtl ectfd WHERE ectfd.RowID = @sPreRowID
					END
				END
			END
			ELSE BEGIN
				Insert into eCapitalTranFreezeDtl (wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate,wCurrCode,wFxRate,wFreezeAmtHKD,wSettleAmtHKD, wOrgDate)
				Select @wAgentCodeIn, @sIOUAgentCodeIn, @wIOURid, @wMType, @wIOURefNo, convert(date, @wDate), (CASE WHEN @wAmount >0 THEN @wAmount ELSE 0 END),
					(CASE WHEN @wAmount <0 THEN @wAmount * -1 ELSE 0 END), null,@wCurrCode,@wFxRate,(CASE WHEN @wAmountHKD >0 THEN @wAmountHKD ELSE 0 END),(CASE WHEN @wAmountHKD <0 THEN @wAmountHKD * -1 ELSE 0 END), convert(date, @wDate);
			END
            
            EXEC util.RecalAgentIOU @pAgentCodeInCSV = @sIOUAgentCodeIn
		END

		-- Update eCapitalTran - TotSetAmt, wGrpTotAmt
		UPDATE
			#Inserted
		SET
			wTotSetAmt = @wTotSetAmt,
			wTotSetAmtHKD = @wTotSetAmt * ISNULL(wFxRate,1),
			wGrpTotAmt = @wGrpTotAmt,
			wGrpTotAmtHKD = @wGrpTotAmt * ISNULL(wFxRate,1)
		WHERE
			RowID = @RowId
        
    	FETCH FROM cuTemp INTO @RowId, @wCompNo, @wCageCodeIn, @wCounter, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wMType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD, @wLineGrp
    END
    
   	CLOSE cuTemp
	DEALLOCATE cuTemp
    
    --SUBMIT transactions for Trigger Type is Instead Of
    --insert into 
    --	eCapitalTran(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy)
  --select 
    --	wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy
    --from #Inserted
    
    UPDATE
		ct
    SET
        wGrpTotAmt = i.wGrpTotAmt,
		wGrpTotAmtHKD = i.wGrpTotAmt * ISNULL(ct.wFxRate,1)
    FROM
    	eCapitalTran ct
    INNER JOIN
    	#Inserted i ON ct.RowID = i.RowID
    WHERE
    	ct.wGrpTotAmt != i.wGrpTotAmt
        
    UPDATE
		ct
    SET
        wTotSetAmt = i.wTotSetAmt,
		wTotSetAmtHKD = i.wTotSetAmt * ISNULL(ct.wFxRate,1)
    FROM
    	eCapitalTran ct
    INNER JOIN
    	#Inserted i ON ct.RowID = i.RowID
    WHERE
    	ct.wTotSetAmt != i.wTotSetAmt
    AND
    	(i.wType != 'M' and i.wType != 'H')

	DROP TABLE #Inserted
END
GO
CREATE NONCLUSTERED INDEX [PI_eCapitalTran04]
    ON [dbo].[eCapitalTran]([wType] ASC, [wCompNo] ASC, [wCageCodeIn] ASC, [wCounter] ASC, [wTranType] ASC, [wCurrCode] ASC)
    ON [PRIMARY];

