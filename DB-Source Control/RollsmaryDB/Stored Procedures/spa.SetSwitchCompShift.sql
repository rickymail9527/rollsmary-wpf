SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSwitchCompShift]
    (
      -- exec [spa].[SetSwitchCompShift] 10, 10, '1000000001', ''
      @pCompMainNo INT ,
      @pCompNo INT ,
      @pCageCodeIn VARCHAR(14) ,
      @pLineGrp NVARCHAR(10), -- LineGrp ('',V,F,Q,I,P)
	  @pUpdBy BIGINT
	)
AS
    BEGIN
        SET NOCOUNT ON;

		IF EXISTS (SELECT 1 FROM dbo.eCompShift ecs WHERE ecs.wComplete = 0 AND DATEADD(MINUTE, 5, ecs.wStartDateTime) >= dbo.fnUTC8Now() AND ecs.wCompNo = @pCompNo) -- 2023-06-19 OP#606, SE CAGE- 賬房不能同時不同系統進行[越南會安]和[會安中央]截更
		BEGIN
			RAISERROR (N'不能重覆截更', 16, 1);
			RETURN;
		END

	----------------------------------------------------------------------------------------------------------------------
        DECLARE @sRID BIGINT ,
            @sPrcSwitchDate DATETIME ,
            @sPrcSwicthShift CHAR(1);
        DECLARE @sPrcRowID BIGINT ,
            @sPrcDate DATETIME ,
            @sPrcShift CHAR(1) ,
            @sPrcStartTime DATETIME ,
            @sPrcEndTime DATETIME ,
            @sPrcPeriod NVARCHAR(9);
        DECLARE @sUpdEndTime DATETIME ,
            @sNewStartTime DATETIME ,
            @sPeriodStartRid BIGINT ,
            @sPeriodEndRid BIGINT;
        DECLARE @sPeriodCodeIn VARCHAR(14);
        DECLARE @sSwitchShiftCheck NVARCHAR(1);

        SET @sSwitchShiftCheck = ( SELECT   wValue
                                   FROM     mSysTable
                                   WHERE    wItemCode = 'IS_ENABLE_SWITCHSHIFT_CHECK'
                                 );

	-->>>>> For dbml dataset
	--SELECT RowID = @sRID,
	--	wCompNo = @pCompNo,
	--	wCageCodeIn = @pCageCodeIn,
	--	wInputDate = @sPrcDate,
	--	wInputShift = @sPrcShift,
	--	wStartTime = @sPrcStartTime,
	--	wEndTime = @sPrcEndTime,
	--	wPeriodCodeIn = @sPeriodCodeIn,
	--	wLineGrp = ''
	--<<<<<
	----------------------------------------------------------------------------------------------------------------------
	-- Find Previous Date Shift And compare with System Shift	
	--Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcSwitchDate = wDate, @sPrcShift= wShift, @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime 
	--	From eCompShift Where wCompNo = @pCompNo And wLineGrp = @pLineGrp 
	--	Order by wDate desc, wShift desc
        SELECT TOP 1
                @sPrcRowID = RowID ,
                @sPrcDate = wDate ,
                @sPrcSwitchDate = wDate ,
                @sPrcShift = wShift ,
                @sPrcSwicthShift = wShift ,
                @sPrcStartTime = wStartDateTime ,
                @sPrcEndTime = wEndDateTime
        FROM    eCompShift
        WHERE   wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
        ORDER BY wDate DESC ,
                wShift DESC;

        SET @sUpdEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), GETDATE(), 112)
            + ' ' + CONVERT(NVARCHAR(8), GETDATE(), 108));
        SET @sNewStartTime = DATEADD(ss, 1, @sUpdEndTime);

	-- CREATE New Record (Last Cut Shift Time must greater than Current DateTime 60 min)
        IF ( @sPrcRowID IS NOT NULL
             AND ( @sSwitchShiftCheck = 'N'
                   OR ( @sSwitchShiftCheck = 'Y' AND DATEDIFF(MINUTE, @sPrcStartTime, GETDATE()) > 60)
                 )
           )
            --AND DATEDIFF(MINUTE, @sPrcStartTime, GETDATE()) > 60
            --AND ( ( SELECT TOP 1
            --                wLocationGrp
            --        FROM    dbo.mCompany
            --        WHERE   wCompNo = @pCompNo
            --      ) <> 'mac01'
            --      OR ( ( GETDATE() BETWEEN CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))
            --                       AND     DATEADD(HOUR, 1,
            --                                       CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 7,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 9,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 15,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 17,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 23,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 24,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --         )
            --    )
            BEGIN
		

		--Select 1, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime		
                IF ( @sPrcShift = '1' )
                    BEGIN
                        SET @sPrcDate = @sPrcDate;
                        SET @sPrcShift = '2';
                        SET @sPrcStartTime = @sNewStartTime;
                        SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), @sPrcDate, 112)
                            + '  ' + '23:59:59');
                    END;
                ELSE
                    IF ( @sPrcShift = '2' )
                        BEGIN
                            SET @sPrcDate = @sPrcDate;
                            SET @sPrcShift = '3';
                            SET @sPrcStartTime = @sNewStartTime;
                            SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), @sPrcDate, 112)
                                + '  ' + '07:59:59');
                        END;
                    ELSE
                        IF ( @sPrcShift = '3' )
                            BEGIN
                                SET @sPrcDate = DATEADD(d, 1, @sPrcDate);
                                SET @sPrcShift = '1';
                                SET @sPrcStartTime = @sNewStartTime;
                                SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), DATEADD(d,
                                                              1, @sPrcDate), 112)
                                    + '  ' + '15:59:59');
                            END;

		------------------------------------------------------------------------------------------
                UPDATE  eCompShift
                SET     wComplete = 1 ,
                        wEndDateTime = @sUpdEndTime
                WHERE   RowID = @sPrcRowID
                        AND wComplete = 0;

		------------------------------------------------------------------------------------------
		-- CREATE NewRecord
                EXEC spaGetRowID @pCompMainNo, 'eCompShift',
                    @rtn = @sRID OUTPUT;

                INSERT  INTO eCompShift
                        ( RowID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wDate ,
                          wShift ,
                          wStartDateTime ,
                          wEndDateTime ,
                          wComplete ,
                          wUpdBy ,
                          wUpdDt ,
                          wLineGrp
			            )
                        SELECT  @sRID ,
                                @pCompNo ,
                                @pCageCodeIn ,
                                @sPrcDate ,
                                @sPrcShift ,
                                @sPrcStartTime ,
                                NULL ,
                                0 ,
                                @pUpdBy ,
                                GETDATE() ,
                                '';

		------------------------------------------------------------------------------------------
		-- CREATE New Period if Need
                EXEC spq.GetCompPeriod @pCompMainNo, @pCompNo, @pCageCodeIn, @sPrcDate, 'Y','N';

		------------------------------------------------------------------------------------------
		-- Update Period wStartDateTime, wEndDateTime
                IF @sPrcShift = 1
                    BEGIN
                        SELECT TOP 1
                                @sPeriodStartRid = RowID
                        FROM    mSettlePeriod
                        WHERE   wPeriod = '00'
                                AND wCompNo = @pCompNo
								AND wCageCodeIn = @pCageCodeIn
                                AND wStartDate = @sPrcDate;

                        IF @sPeriodStartRid IS NOT NULL
                            AND @sPeriodStartRid != 0
                            BEGIN
                                UPDATE  mSettlePeriod
                                SET     wStartDateTime = @sPrcStartTime
                                WHERE   RowID = @sPeriodStartRid;
                            END;
                    END;

		--
                IF @sPrcSwicthShift = 3
                    BEGIN
                        SELECT TOP 1
                                @sPeriodEndRid = RowID
                        FROM    mSettlePeriod
                        WHERE   wPeriod = '00'
                                AND wCompNo = @pCompNo
								AND wCageCodeIn = @pCageCodeIn
                                AND wEndDate = @sPrcSwitchDate;

                        IF @sPeriodEndRid IS NOT NULL
                            AND @sPeriodEndRid != 0
                            BEGIN
                                UPDATE  mSettlePeriod
                                SET     wEndDateTime = @sUpdEndTime
                                WHERE   RowID = @sPeriodEndRid;
                            END;
                    END;
				------------------------------------------------------------------------------------------		
            END;

	--
        SELECT  @sPeriodCodeIn = wPeriodCodeIn
        FROM    mSettlePeriod
        WHERE   wCompNo = @pCompNo
				AND wCageCodeIn = @pCageCodeIn
                AND @sPrcDate BETWEEN wStartDate AND wEndDate;

        SELECT  RowID = @sRID ,
                wCompNo = @pCompNo ,
                wCageCodeIn = @pCageCodeIn ,
                wInputDate = @sPrcDate ,
                wInputShift = @sPrcShift ,
                wStartTime = @sPrcStartTime ,
                wEndTime = @sPrcEndTime ,
                wPeriodCodeIn = @sPeriodCodeIn ,
                wLineGrp = '';
    END;
GO
