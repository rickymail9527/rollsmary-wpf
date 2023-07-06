SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[CheckAgentCodeExist]
	/*
	Decription:
	***********
	this is an API For checking if agentcode exists
	note that not all params are needed for a particular action type,
	all params included in the example are just for easy testing, it doesn’t mean you’ll have to included them all.
	In fact, the SP would not look at any irrevant input fields for an action type even if you included them.

	Example Execution:
	******************
	DECLARE @pExists INT,
			@pErrCode INT,
			@pErrMsg NVARCHAR(200);
	EXEC SUNERP.roli.CheckAgentCodeExist @pUpperAgentCodeIn = '1000010130',      -- varchar(14)
										    @pAgentNum = N'186',             -- nvarchar(20)
										    @pGroupNo = N'001',              -- nvarchar(15)
										    @pAgentCode_Old = 'AA186',         -- varchar(20)
										    @pActionType = 'A',            -- char(1)
										    @pExists = @pExists OUTPUT,   -- int
										    @pErrCode = @pErrCode OUTPUT, -- int
										    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	*/
	@pUpperAgentCodeIn	VARCHAR(14) = NULL,
	@pAgentNum			NVARCHAR(20) = NULL,
	@pGroupNo			NVARCHAR(15) = NULL, -- for CheckVLineAgentNoExist
	@pAgentCode_Old		VARCHAR(20) = NULL, -- for CheckAgentCodeOldExist
	@pActionType	CHAR(1), -- A/V/O (Agent/VLinve/Old)
	@pExists			INT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sUpperAgentCodeIn	VARCHAR(14) = @pUpperAgentCodeIn,
	@sAgentNum			NVARCHAR(20) = @pAgentNum,
	@sGroupNo			NVARCHAR(15) = @pGroupNo, -- for CheckVLineAgentNoExist
	@sAgentCode_Old		VARCHAR(20) = @pAgentCode_Old, -- for CheckAgentCodeOldExist
	@sActionType	CHAR(1) = @pActionType; -- A/V/O (Agent/VLinve/Old)

	-- DATA VALIDATION Based on Given ActionType
		-- DATA VALIDATION based on given ActionType
	-- 1. actionType = 'A'
		-- -> params should have:
		--		@pUpperAgentCodeIn 
		--		@pAgentNum
	-- 2. actionType = 'V'
		-- -> params should have:
		--		@pUpperAgentCodeIn
		--		@pAgentNum
		--		@pGroupNo
	-- 3. actionType = 'O'
		-- -> params should have:
		--		@pAgentCode_Old

	-- if validation passes, operations of that ActionType will trigger right after.
	IF @sActionType = 'A'
	BEGIN
	--SET @pErrMsg = 'inside A';
		IF @sUpperAgentCodeIn IS NULL OR  @sUpperAgentCodeIn = '' OR @sAgentNum IS NULL OR @sAgentNum = ''
		BEGIN
			-- action type A must provide @pUpperAgentCodeIn and @pAgentNum
			SET @pErrMsg = 'action type A must provide non-null or non-empty @pUpperAgentCodeIn and @pAgentNum';
			RAISERROR (@pErrMsg, 16, 1);
		END
		ELSE
		BEGIN -- Operation begins
			-- LEGECY action from C# codes -> call: CheckIsAgentCodeSrcDuplicate()
			-- For this SP, we'll directly implement the CheckIsAgentCodeSrcDuplicate function "in-line"
			DECLARE
				-- prefix a of	@aAgentCode_src stands for the action type A
				@aAgentCode_src NVARCHAR(40) = '',
				@aAgentCode_old NVARCHAR(40) = '';
			-- CHECK IF any agent with wAgentCodeIn = @pUpperAgentCodeIn exists.
			-- IF so, get @aAgentCode_src and @aAgentCode_old
			IF (SELECT	COUNT(*) 
			FROM RollsMary.dbo.mAgent a
			WHERE 
				a.wAgentCodeIn = @sUpperAgentCodeIn
			) > 0 
			BEGIN
				-- LEGACY REFERENCE:
				-- _agentCode_src = (_upperAgentLst.Select(s => s.wGroupNo).FirstOrDefault() ?? "") + pAgentNum;
				-- _agentCode_old = (_upperAgentLst.Select(s => s.wShareGrp).FirstOrDefault() ?? "") + pAgentNum;
				DECLARE
					@aCodeSrcFirstPart NVARCHAR(15) = '',
					@aCodeOldFirstPart NVARCHAR(15) = '';
				SELECT	TOP (1)
					@aCodeSrcFirstPart = ISNULL(a.wGroupNo,''),
					@aCodeOldFirstPart = ISNULL(a.wShareGrp,'')
				FROM RollsMary.dbo.mAgent a
				WHERE
					a.wAgentCodeIn = @sUpperAgentCodeIn
				-- combine first parts with @pAgentNum to generate src and old verions
				SET @aAgentCode_src = @aCodeSrcFirstPart + @sAgentNum;
				SET @aAgentCode_old = @aCodeOldFirstPart + @sAgentNum;
				--PRINT @aAgentCode_src;
				--PRINT 'aAgentCode_old: ' + @aAgentCode_old;

				-- finally check if the agentNo exists.
				IF (SELECT COUNT(*)
				FROM RollsMary.dbo.mAgent a
				WHERE 
					(a.wType = 'AGENT' OR a.wType = 'STORE' OR a.wType = 'STOREC')
					AND 
					(a.wStatus = 'A' OR a.wStatus = 'I')
					AND
					((@aAgentCode_src <> '' AND a.wAgentCode_Src = @aAgentCode_src)
					OR 
					a.wAgentCode_Old = @aAgentCode_old)
					) > 0 
				BEGIN
					-- if agent No. exists set @pExists OUTPUT as 1 (true)
					SET @pExists = 1;
				END
				-- PRINT @pExists;

				DECLARE
				@aShareGrp NVARCHAR(10) = '',
				@aHoldCount INT = 0;

				-- Get @aShareGrp for @aHoldCount
				SELECT TOP (1)
					@aShareGrp = ISNULL(a.wShareGrp, '')
				FROM RollsMary.dbo.mAgent a
				WHERE
					a.wAgentCodeIn = @sUpperAgentCodeIn

				-- IF code can't be found in mAgent, search in RollsMary.dbo.mAgentCategory
				IF  @pExists = 0
				BEGIN
					IF ( SELECT COUNT(*)
					FROM RollsMary.dbo.mAgentCategory ac
					WHERE
						ac.wType = 'RESERVED_ACC_NO'
						AND
						ac.wValue = ( @aShareGrp + @sAgentNum )
					) > 0 
					BEGIN 
						SET @pExists = 1;
					END
				END

				-- PRINT @pExists;
			END
		END
	END -- End of case: 'A'

	IF @sActionType = 'V'
	BEGIN
		IF @sUpperAgentCodeIn IS NULL OR @sUpperAgentCodeIn = '' OR @sAgentNum IS NULL OR @sAgentNum = '' OR @sGroupNo IS NULL OR @sGroupNo = ''
		BEGIN
			SET @pErrMsg = 'action type V must provide @pUpperAgentCodeIn, @pAgentNum and @pGroupNo';
			RAISERROR (@pErrMsg, 16, 1);
		END
		ELSE
		BEGIN -- Operation begins
			DECLARE
				@aAgentCode_src_v NVARCHAR(40) = @sGroupNo + @sAgentNum,
				@aAgentCode_old_v NVARCHAR(40) = '';
			-- CHECK IF any agent with wAgentCodeIn = @pUpperAgentCodeIn exists.
			-- IF so, get @aAgentCode_src_v and @aAgentCode_old_v
			IF (SELECT	COUNT(*) 
			FROM RollsMary.dbo.mAgent a
			WHERE 
				a.wAgentCodeIn = @sUpperAgentCodeIn
			) > 0 
			BEGIN
				DECLARE @aCodeOldFirstPart_v NVARCHAR(15) = '';
				SELECT	TOP (1)
					@aCodeOldFirstPart_v = ISNULL(a.wShareGrp,'')
				FROM RollsMary.dbo.mAgent a
				WHERE
					a.wAgentCodeIn = @sUpperAgentCodeIn
				
				-- @sAgentNum 開頭的英文是 'V' 時, 需要拎走再砌 @aAgentCode_old_v, added on 04/03/2021
				IF LEFT(@sAgentNum, 1) = 'V' 
				BEGIN
					SET @sAgentNum = STUFF(@sAgentNum,1,1,'')
				end

				SET @aAgentCode_old_v = @aCodeOldFirstPart_v + @sAgentNum; -- typo updated on 27/12/2019
				-- for testing
				--SELECT 
				--@aAgentCode_src_v AS AgentCode_src_v,
				--@aAgentCode_old_v AS AgentCode_old_v, @sAgentNum AS AgentNum


				-- finally check if the agentNo exists.
				IF (SELECT COUNT(*)
				FROM RollsMary.dbo.mAgent a
				WHERE 
					(a.wType = 'AGENT' OR a.wType = 'STORE' OR a.wType = 'STOREC')
					AND 
					(a.wStatus = 'A' OR a.wStatus = 'I')
					AND
					((@aAgentCode_src_v <> '' AND a.wAgentCode_Src = @aAgentCode_src_v)
					OR 
					a.wAgentCode_Old = @aAgentCode_old_v)
					) > 0 
				BEGIN
					-- if agent No. exists set @pExists OUTPUT as 1 (true)
					SET @pExists = 1;
				END
				-- SET @pErrMsg = 'inside V';
				-- PRINT @pExists;
			END
		END
	END

	IF @sActionType = 'O'
	BEGIN
		IF @sAgentCode_Old IS NULL OR @sAgentCode_Old = ''
		BEGIN
			SET @pErrMsg = 'Action type O must provide non-empty @pAgentCode_Old';
			RAISERROR (@pErrMsg, 16, 1);
		END
		ELSE
		BEGIN
			IF (SELECT COUNT(*)
				FROM RollsMary.dbo.mAgent a
				WHERE 
					(a.wType = 'AGENT' OR a.wType = 'STORE' OR a.wType = 'STOREC')
					AND 
					(a.wStatus = 'A' OR a.wStatus = 'I')
					AND
					(a.wAgentCode = @sAgentCode_Old OR a.wAgentCode_Old = @sAgentCode_Old OR a.wAgentCode_Src = @sAgentCode_Old)
				) > 0 
				BEGIN
					-- if agent No. exists set @pExists OUTPUT as 1 (true)
					SET @pExists = 1;
				END
				-- PRINT @pExists;
		END
	END
	
END
GO
