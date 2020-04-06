SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalCapitalTranFreezeDtl]
	@pUpdate CHAR(1) = 'N'
AS
BEGIN
	SET NOCOUNT ON;
	-- no simple way to work as set, loop each record using trigger code for quick implementation

	-- DDL of eCapitalTranFreezeDtl
    CREATE TABLE #eCapitalTranFreezeDtl (
      RowID bigint IDENTITY(1, 1) NOT NULL,
      wCurDateTime DATETIME2(7),
      wAgentCodeIn varchar(14),
      wIOUAgentCodeIn varchar(14),
      wIOURid bigint NOT NULL,
      wIOUType varchar(10),
      wIOURefNo varchar(15) NULL DEFAULT '',
      wStartDate date NULL,
      wFreezeAmt numeric(18, 6) DEFAULT 0 NULL,
      wSettleAmt numeric(18, 6) DEFAULT 0 NULL,
      wEndDate date NULL,
      wCurrCode varchar(3),
      wFxRate numeric(12, 6) NULL,
      wFreezeAmtHKD numeric(18, 4) NULL,
      wSettleAmtHKD numeric(18, 4) NULL,
      wOrgDate date NULL
    )
    
	DECLARE @sSettleCapitalTranFreezeDtl TABLE(
		RowID bigint,
        wCurDateTime DATETIME2(7),
		wAgentCodeIn varchar(14),
		wIOUAgentCodeIn varchar(14),
		wIOURid bigint,
		wIOUType varchar(10),
		wIOURefNo varchar(15),
		wStartDate date,
		wFreezeAmt numeric(18,6),
		wSettleAmt numeric(18,6),
		wEndDate date,
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wFreezeAmtHKD numeric(18,4),
		wSettleAmtHKD numeric(18,4),
		wOrgDate date
	)
    
	DECLARE @sFreezeAmt NUMERIC(18,6), @sSettleAmt NUMERIC(18,6), @sFreezeAmtHKD NUMERIC(18,6), @sSettleAmtHKD NUMERIC(18,6)
	DECLARE @sPreRowID bigint
	DECLARE @sIOUAgentCodeIn VARCHAR(14)
    
	DECLARE @sTotalSettle numeric(18,6)
	DECLARE @sTotalSettleHKD numeric(18,6)
    
    DECLARE 
    	@RowId		BIGINT,
    	@wCompNo	int, 
        @wAgentCodeIn varchar(20), 
		@wCurrCode	varchar(5),
		@wFxRate	NUMERIC(12,6),
        @wAmount NUMERIC(18,6), 
		@wAmountHKD NUMERIC(18,6), 
        @wTotSetAmt NUMERIC(18,6), 
        @wGrpTotAmt NUMERIC(18,6), 	
        @wType VARCHAR(2),
		@wTranType VARCHAR(2),
		@wCurDateTime DATETIME2(7),
		@wDate datetime,
		@wLinkRefNo VARCHAR(15),
		@wIOURid bigint,
		@wMType VARCHAR(10),
		@wIOURefNo VARCHAR(15),
		@wLocationGrp VARCHAR(15)

	declare cuTemp cursor FOR
		WITH cteAllCapitalTran AS (
			 SELECT 
				RowID, wCompNo, wAgentCodeIn, wAmount, wTranType, wType, wCurDateTime ,wLinkRefNo, wDate, wIOURid, wIOUType, wIOURefNo,wCurrCode,wFxRate, wAmountHKD 
			 FROM dbo.eCapitalTran AS ect
			 UNION ALL
			 SELECT 
				RowID, wCompNo, wAgentCodeIn, wAmount, wTranType, wType, wCurDateTime ,wLinkRefNo, wDate, wIOURid, wIOUType, wIOURefNo,wCurrCode,wFxRate, wAmountHKD 
			 FROM arch.vwCapitalTran AS vct
		)
		select RowID, wCompNo, wAgentCodeIn, CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount, wTranType, wType, wCurDateTime ,wLinkRefNo, wDate, wIOURid, wIOUType, wIOURefNo,wCurrCode,wFxRate, CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmountHKD
			from cteAllCapitalTran WHERE wType = 'F'
			order by wCurDateTime 
	open cuTemp
    fetch from cuTemp into @RowId, @wCompNo, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wMType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD
    while @@FETCH_STATUS = 0 begin
  		DELETE @sSettleCapitalTranFreezeDtl
	----------------------------------------------------------------------------
	-- Code From Trigger
	----------------------------------------------------------------------------
			IF (@wMType = 'IOU') BEGIN
				WITH cteAllIOUTran AS (
				    SELECT RowID, wAgentCodeIn FROM dbo.eIOUTran AS eit
				    UNION ALL
				    SELECT RowID, wAgentCodeIn FROM arch.vwIOUTran AS vit
				)
				Select @sIOUAgentCodeIn = iou.wAgentCodeIn From cteAllIOUTran iou Where iou.RowID = @wIOURid
			END
			ELSE IF (@wMType ='F' or @wMType ='Y') BEGIN
				WITH cteAllSpecialIOUTran AS (
				    SELECT RowID, wAgentCodeIn FROM dbo.eSpecialIOUTran AS eit
				    UNION ALL
				    SELECT RowID, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vit
				)
				Select @sIOUAgentCodeIn = iou.wAgentCodeIn From cteAllSpecialIOUTran iou Where iou.RowID = @wIOURid
			END


			IF @wAmount < 0 AND (Select count(*) from #eCapitalTranFreezeDtl Where wAgentCodeIn = @wAgentCodeIn And wIOUType = @wMType And wIOURefNo = @wIOURefNo AND wEndDate IS NULL) >0 BEGIN
                INSERT INTO @sSettleCapitalTranFreezeDtl
				SELECT * FROM #eCapitalTranFreezeDtl fd 
				Where fd.wAgentCodeIn = @wAgentCodeIn And fd.wIOUType = @wMType And fd.wIOURefNo = @wIOURefNo AND fd.wEndDate IS NULL
				
				SET @sTotalSettle = @wAmount * -1
				SET @sTotalSettleHKD = @wAmountHKD * -1
				WHILE (@sTotalSettle > 0) BEGIN
					SELECT TOP 1 @sFreezeAmt = fd.wFreezeAmt,
					@sSettleAmt = fd.wSettleAmt + (CASE WHEN @wAmount < 0 THEN CASE WHEN @sTotalSettle > fd.wFreezeAmt THEN fd.wFreezeAmt ELSE @sTotalSettle END ELSE 0 END),
					@sFreezeAmtHKD = fd.wFreezeAmtHKD,
					@sSettleAmtHKD = fd.wSettleAmtHKD + (CASE WHEN @wAmountHKD < 0 THEN CASE WHEN @sTotalSettleHKD > fd.wFreezeAmtHKD THEN fd.wFreezeAmtHKD ELSE @sTotalSettleHKD END ELSE 0 END),
					@sPreRowID = fd.RowID
					From #eCapitalTranFreezeDtl fd 
					Where fd.wAgentCodeIn = @wAgentCodeIn And fd.wIOUType = @wMType And fd.wIOURefNo = @wIOURefNo AND fd.wEndDate IS NULL

					Update fd Set fd.wFreezeAmt = @sFreezeAmt,
						  fd.wSettleAmt = @sFreezeAmt,
						  fd.wFreezeAmtHKD = @sFreezeAmtHKD,
						  fd.wSettleAmtHKD = @sFreezeAmtHKD,
						  fd.wFxRate= @wFxRate,
						  fd.wEndDate = convert(date, @wDate)
					From #eCapitalTranFreezeDtl fd 
					Where fd.RowID = @sPreRowID

					SET @sTotalSettle = @sTotalSettle - @sSettleAmt
					SET @sTotalSettleHKD = @sTotalSettleHKD - @sSettleAmtHKD

					IF @sFreezeAmt > @sSettleAmt BEGIN
						INSERT INTO #eCapitalTranFreezeDtl
						(
						    --RowID - this column value is auto-generated
						    wAgentCodeIn, wCurDateTime, wIOUAgentCodeIn, wIOURid, wIOUType, 
                            wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate, 
                            wCurrCode, wFxRate, wFreezeAmtHKD, wSettleAmtHKD, wOrgDate
						)
						SELECT 
                        	ectfd.wAgentCodeIn, @wCurDateTime, ectfd.wIOUAgentCodeIn, ectfd.wIOURid, ectfd.wIOUType, 
                            ectfd.wIOURefNo, convert(date, @wDate), @sFreezeAmt - @sSettleAmt, 0, NULL, 
                            ectfd.wCurrCode, ectfd.wFxRate, @sFreezeAmtHKD - @sSettleAmtHKD, 0, ectfd.wOrgDate
						FROM 
                        	#eCapitalTranFreezeDtl ectfd 
                        WHERE 
                        	ectfd.RowID = @sPreRowID
					END
				END
			END
			ELSE BEGIN
				Insert into #eCapitalTranFreezeDtl (
                	wAgentCodeIn, wCurDateTime, wIOUAgentCodeIn, wIOURid, wIOUType, 
                    wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate,
                    wCurrCode, wFxRate, wFreezeAmtHKD, wSettleAmtHKD, wOrgDate
    	            )
				Select 
                	@wAgentCodeIn, @wCurDateTime, @sIOUAgentCodeIn, @wIOURid, @wMType, 
                    @wIOURefNo, convert(date, @wDate), (CASE WHEN @wAmount >0 THEN @wAmount ELSE 0 END), (CASE WHEN @wAmount <0 THEN @wAmount * -1 ELSE 0 END), NULL,
                    @wCurrCode, @wFxRate, (CASE WHEN @wAmountHKD >0 THEN @wAmountHKD ELSE 0 END), (CASE WHEN @wAmountHKD <0 THEN @wAmountHKD * -1 ELSE 0 END), convert(date, @wDate);
            END
	----------------------------------------------------------------------------
	-- END Code From Trigger
	----------------------------------------------------------------------------
    	FETCH FROM cuTemp INTO @RowId, @wCompNo, @wAgentCodeIn, @wAmount, @wTranType, @wType, @wCurDateTime,@wLinkRefNo, @wDate, @wIOURid, @wMType, @wIOURefNo,@wCurrCode,@wFxRate,@wAmountHKD
    END
    
   	CLOSE cuTemp
	DEALLOCATE cuTemp
    
    -- Return Different
    ;WITH cteAllCapitalTranFreezeDtl AS (
	   SELECT wIOURid, wStartDate, wEndDate, wFreezeAmt, wSettleAmt, RowID FROM dbo.eCapitalTranFreezeDtl AS ectfd
	   UNION ALL
	   SELECT wIOURid, wStartDate, wEndDate, wFreezeAmt, wSettleAmt, RowID FROM arch.vwCapitalTranFreezeDtl AS vctfd
    )
    SELECT 
    	wCal = 'Calculate: ',
        tmp.wIOURefNo,
    	tmp.wIOURid, tmp.wStartDate, tmp.wEndDate, tmp.wFreezeAmt, tmp.wSettleAmt, wSeperator = '||', wRec = 'Record: ',
        ctf.wIOURid, ctf.wStartDate, ctf.wEndDate, ctf.wFreezeAmt, ctf.wSettleAmt
    FROM 
    	#eCapitalTranFreezeDtl tmp 
    LEFT JOIN
    	cteAllCapitalTranFreezeDtl ctf ON 
        	tmp.wIOURid = ctf.wIOURid AND 
            tmp.wStartDate = ctf.wStartDate AND 
            ((tmp.wEndDate IS NULL AND ctf.wEndDate IS NULL) OR (tmp.wEndDate = ctf.wEndDate))
    ORDER BY
    	CASE WHEN ctf.RowID IS NULL THEN 1 ELSE 0 END,
        tmp.wIOURid, tmp.wCurDateTime

    
    IF @pUpdate = 'Y' BEGIN
    	TRUNCATE TABLE dbo.eCapitalTranFreezeDtl
		
        INSERT INTO dbo.eCapitalTranFreezeDtl (wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate,wCurrCode,wFxRate,wFreezeAmtHKD,wSettleAmtHKD, wOrgDate)    	
        SELECT
			wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOUType, wIOURefNo, wStartDate, wFreezeAmt, wSettleAmt, wEndDate,wCurrCode,wFxRate,wFreezeAmtHKD,wSettleAmtHKD, wOrgDate
        FROM
        	#eCapitalTranFreezeDtl
    END
    
    DROP TABLE #eCapitalTranFreezeDtl
END


GO
