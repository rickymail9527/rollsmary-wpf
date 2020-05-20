SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[AutoCompShiftCut]
AS
BEGIN
	SET NOCOUNT ON
	
	DECLARE @sComboList TABLE (
		RunID INT IDENTITY(1,1),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wShowType VARCHAR(1),
		wChipCode VARCHAR(6)
	)

	INSERT INTO @sComboList
	(
		wCompNo,
		wCageCodeIn,
		wShowType,
		wChipCode
	)
	VALUES
	--(   26,  -- wCompNo - int
	--	'2600000001', -- wCageCodeIn - varchar(14)
	--	'', -- wShowType - varchar(1)
	--	'HKDA'  -- wChipCode - varchar(3)
	--	),
	--(   26,  -- wCompNo - int
	--	'2600000001', -- wCageCodeIn - varchar(14)
	--	'B', -- wShowType - varchar(1)
	--	'HKDB'  -- wChipCode - varchar(3)
	--	),
	(   28,  -- wCompNo - int
		'2800000001', -- wCageCodeIn - varchar(14)
		'', -- wShowType - varchar(1)
		'HKDA'  -- wChipCode - varchar(3)
		),
	(   28,  -- wCompNo - int
		'2800000001', -- wCageCodeIn - varchar(14)
		'', -- wShowType - varchar(1)
		'CNYA'  -- wChipCode - varchar(3)
		),
	(   28,  -- wCompNo - int
		'2800000001', -- wCageCodeIn - varchar(14)
		'B', -- wShowType - varchar(1)
		'HKDB'  -- wChipCode - varchar(3)
		),
	(   28,  -- wCompNo - int
		'2800000001', -- wCageCodeIn - varchar(14)
		'B', -- wShowType - varchar(1)
		'CNYB'  -- wChipCode - varchar(3)
		)
	--	,
	--(   29,  -- wCompNo - int
	--	'2900000001', -- wCageCodeIn - varchar(14)
	--	'', -- wShowType - varchar(1)
	--	'HKDA'  -- wChipCode - varchar(3)
	--	),
	--(   29,  -- wCompNo - int
	--	'2900000001', -- wCageCodeIn - varchar(14)
	--	'B', -- wShowType - varchar(1)
	--	'HKDB'  -- wChipCode - varchar(3)
	--	)
		--,
	--(   85,  -- wCompNo - int
	--	'8500000001', -- wCageCodeIn - varchar(14)
	--	'', -- wShowType - varchar(1)
	--	'HKDA'  -- wChipCode - varchar(3)
	--	),
	--(   85,  -- wCompNo - int
	--	'8500000001', -- wCageCodeIn - varchar(14)
	--	'B', -- wShowType - varchar(1)
	--	'HKDB'  -- wChipCode - varchar(3)
	--	)

	-- Cut Comp Shift 
	DECLARE @count INT
	DECLARE @sCompNo INT 
	DECLARE @sCageCodeIn VARCHAR(14)

	DECLARE @merge_cursor CURSOR

	BEGIN 
		SET @merge_cursor = CURSOR FAST_FORWARD FOR 
		SELECT scl.wCompNo , scl.wCageCodeIn 
		FROM @sComboList scl
		GROUP BY scl.wCompNo , scl.wCageCodeIn
				
		OPEN @merge_cursor
				
		FETCH NEXT FROM @merge_cursor INTO @sCompNo, @sCageCodeIn
				
		WHILE @@FETCH_STATUS = 0
		BEGIN
			--SELECT @sCompNo, @sCageCodeIn
			EXEC spa.SetSwitchCompShift @pCompMainNo = @sCompNo,  -- int
	                            @pCompNo = @sCompNo,      -- int
	                            @pCageCodeIn = @sCageCodeIn, -- varchar(14)
	                            @pLineGrp = N'',   -- nvarchar(10)
	                            @pUpdBy = 1000000000        -- bigint


			FETCH NEXT FROM @merge_cursor INTO @sCompNo, @sCageCodeIn
		END
				
		CLOSE @merge_cursor 
		DEALLOCATE @merge_cursor 
	END

	-- CounterBal update 
	DECLARE @sLoopStart INT = 1, @sLoopCount INT = 0, @sShowType VARCHAR(1), @sChipCode VARCHAR(6)

	SELECT @sLoopCount = COUNT(*) FROM @sComboList scl

	WHILE @sLoopStart<=@sLoopCount
	BEGIN

	DECLARE @sDate DATE,@sShift VARCHAR(1) 

	SELECT @sCompNo = wCompNo, @sCageCodeIn = wCageCodeIn, @sShowType = wShowType, @sChipCode = wChipCode FROM @sComboList WHERE RunID = @sLoopStart

	SELECT @sDate = wDate, @sShift = wShift FROM dbo.eCompShift ecs WHERE ecs.wCompNo = @sCompNo AND ecs.wCageCodeIn = @sCageCodeIn AND ecs.wComplete = 0

	--SELECT @sLoopStart, @sLoopCount, @sDate, @sShift, @sCompNo, @sCageCodeIn, @sShowType, @sChipCode

	EXEC spa.SetCounterBalV3 @pType = N'GET',                   -- nvarchar(3)
	                         @pCompNo = @sCompNo,                   -- int
	                         @pCageCodeIn = @sCageCodeIn,              -- varchar(14)
	                         @pDate = @sDate, -- datetime
	                         @pShift = @sShift,                   -- varchar(1)
	                         @pCounter = '1',                 -- varchar(2)
	                         @pTranNo = '',                  -- varchar(14)
	                         @pNNChip_Cur = 0,            -- numeric(20, 5)
	                         @pNNChip_Safes = 0,          -- numeric(20, 5)
	                         @pCChip_Cur = 0,             -- numeric(20, 5)
	                         @pCChip_Safes = 0,           -- numeric(20, 5)
	                         @pCompCapital = 0,           -- numeric(20, 5)
	                         @pCompCapital_Lend = 0,      -- numeric(20, 5)
	                         @pStoreChip_Lend = 0,        -- numeric(20, 5)
	                         @pCash = 0,                  -- numeric(20, 5)
	                         @pCheque = 0,                -- numeric(20, 5)
	                         @pIOU = 0,                   -- numeric(20, 5)
	                         @pLineGrp = N'',                -- nvarchar(10)
	                         @pShowType = @sShowType,                -- varchar(3)
	                         @pCounterChipCode = @sChipCode,         -- varchar(10)
	                         @pUpdBy = null                     -- bigint

	SET @sLoopStart = @sLoopStart + 1

	END

	-- Closed Company
	EXEC spa.SetSwitchCompShift @pCompMainNo = 15,  -- int
								@pCompNo = 15,      -- int
								@pCageCodeIn = '1500000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint

	EXEC spa.SetSwitchCompShift @pCompMainNo = 18,  -- int
								@pCompNo = 18,      -- int
								@pCageCodeIn = '1800000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 19,  -- int
								@pCompNo = 19,      -- int
								@pCageCodeIn = '1900000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 22,  -- int
								@pCompNo = 22,      -- int
								@pCageCodeIn = '2200000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 24,  -- int
								@pCompNo = 24,      -- int
								@pCageCodeIn = '2400000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 30,  -- int
								@pCompNo = 30,      -- int
								@pCageCodeIn = '3000000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 33,  -- int
								@pCompNo = 33,      -- int
								@pCageCodeIn = '3300000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 36,  -- int
								@pCompNo = 36,      -- int
								@pCageCodeIn = '3600000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 60,  -- int
								@pCompNo = 60,      -- int
								@pCageCodeIn = '6000000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 62,  -- int
								@pCompNo = 62,      -- int
								@pCageCodeIn = '6200000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 96,  -- int
								@pCompNo = 96,      -- int
								@pCageCodeIn = '9600000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
								
	EXEC spa.SetSwitchCompShift @pCompMainNo = 41,  -- int
								@pCompNo = 41,      -- int
								@pCageCodeIn = '4100000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 43,  -- int
								@pCompNo = 43,      -- int
								@pCageCodeIn = '4300000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 36,  -- int
								@pCompNo = 36,      -- int
								@pCageCodeIn = '3600000002', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint

	EXEC spa.SetSwitchCompShift @pCompMainNo = 34,  -- int
								@pCompNo = 34,      -- int
								@pCageCodeIn = '3400000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 34,  -- int
								@pCompNo = 34,      -- int
								@pCageCodeIn = '3400000002', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint

	--Foreign Company
	/* 2020-04-20 Skip korea request by luis
	EXEC spa.SetSwitchCompShift @pCompMainNo = 35,  -- int
								@pCompNo = 35,      -- int
								@pCageCodeIn = '3500000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
							
	EXEC spa.SetSwitchCompShift @pCompMainNo = 42,  -- int
								@pCompNo = 42,      -- int
								@pCageCodeIn = '4200000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint
	*/
			
	/* 2020-05-09 Skip by Support				
	EXEC spa.SetSwitchCompShift @pCompMainNo = 51,  -- int
								@pCompNo = 51,      -- int
								@pCageCodeIn = '5100000001', -- varchar(14)
								@pLineGrp = N'',   -- nvarchar(10)
								@pUpdBy = 1000000000        -- bigint

	*/
END

GO
