SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetNewAgentCodeList] 
(
	/*
		開戶格仔表	
		exec dbo.spqNewAgentCodeList 'AA', 1, 1000
		exec dbo.spqNewAgentCodeList 'FF', 1, 500
		exec dbo.spqNewAgentCodeList '001', 1, 500
		exec dbo.spqNewAgentCodeList '', 1, 999
	*/
	@pAgentCode AS NVARCHAR(20) = NULL
	,@pFromNum AS INT
	,@pToNum AS INT
)
AS
BEGIN
	SET NOCOUNT ON

	IF @pAgentCode = ''
	BEGIN
		IF @pToNum > 999 BEGIN
			SET @pToNum = 999;
		END
	END 
	CREATE TABLE #taAgent (
		wAgentCode_Src NVARCHAR(20) PRIMARY KEY
		,wAgentCode NVARCHAR(20)
		,wAgentNo NVARCHAR(20)
		,wSeqNo INT
		)

	--DECLARE @staAgent TABLE(
	--		wAgentCode_Src NVARCHAR(20) PRIMARY KEY
	--	,wAgentCode NVARCHAR(20)
	--	,wAgentNo NVARCHAR(20)
	--	,wSeqNo INT
	--)
	--SELECT * FROM @staAgent sa RETURN

	----
	DECLARE @sStartNo INT
		,@sAgentCode_DisplayFormat NVARCHAR(50)
		,@sLineGrp NVARCHAR(10)
		,@sUserLineGrp NVARCHAR(10)
	DECLARE @IsUseAgentCodeOld VARCHAR(1)

	--- special for BB Group, if BB,it pass BB and not 003, 002, 006 組 to sp
	SET @IsUseAgentCodeOld = 'N';

	IF (
			SELECT COUNT(*)
			FROM mAgent
			WHERE wStatus != 'T'
				AND wType = 'AGENT'
				AND wAgentCode_Src = @pAgentCode
				AND wAgentCode_Src = wAgentCode_Old
			) = 1
	BEGIN
		IF (
				SELECT COUNT(*)
				FROM mAgent
				WHERE wStatus != 'T'
					AND wType = 'AGENT'
					AND wAgentCode_Old = @pAgentCode
				) != 0
		BEGIN
			SET @IsUseAgentCodeOld = 'Y';

			SELECT @sLineGrp = wLineGrp
			FROM mAgent
			WHERE wStatus != 'T'
				AND wType = 'AGENT'
				AND wAgentCode_Old = @pAgentCode
		END
	END
	ELSE
	BEGIN
		---- Find LineGrp of AgentCode Parameter
		SELECT @sLineGrp = wLineGrp
		FROM mAgent
		WHERE 
		wStatus != 'T'
		AND wType = 'AGENT'
		AND 
		(wAgentCode_Src = @pAgentCode 
		OR
		wLineGrp = 'V' AND wAgentCode_Src LIKE @pAgentCode+'%'
		)
	END

	--- Get UserLineGrp
	SET @sUserLineGrp = '';

	IF (
			SELECT COUNT(*)
			FROM mCompanyLineGrp
			WHERE wExpireYearMth = ''
				AND wLineGrp != ''
				AND wLineGrp = @sLineGrp
			) > 0
	BEGIN
		SET @sUserLineGrp = @sLineGrp;
	END

	-- OP#42939  [Rolipad] 於開戶IPAD加回V線開戶隨機20個戶口號碼選擇 ,  V 線任何情況都要用番 mSysTable 個 VALUE, 唔再睇mCompanyLineGrp
	IF @sLineGrp = 'V' 
	BEGIN
		SET @sUserLineGrp = @sLineGrp;
	END
	
	---- Get AgentCode Display Format
	SELECT @sAgentCode_DisplayFormat = wValue
	FROM mSysTable
	WHERE wType = 'COMP_CTRL'
		AND wItemCode IN ('AGENTCODE_FORMAT_GROUP' + (CASE WHEN @sUserLineGrp <> '' THEN '_' + @sUserLineGrp ELSE '' END));

	IF (
			@sAgentCode_DisplayFormat IS NULL
			OR @IsUseAgentCodeOld = 'Y'
			)
	BEGIN
		SET @sAgentCode_DisplayFormat = '<wGroupNo><wAgentNo>'
	END

	----
	DECLARE @sGroupNoLen INT = 3

	SET @sStartNo = @pFromNum

	WHILE @sStartNo <= @pToNum
	BEGIN
		IF (@pAgentCode = '')
		BEGIN
			INSERT INTO #taAgent (
				wAgentCode_Src
				,wAgentCode
				,wAgentNo
				,wSeqNo
				)
			VALUES (
				dbo.fnFillZero(@sStartNo, @sGroupNoLen)
				,REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wGroupNo>', dbo.fnFillZero(@sStartNo, @sGroupNoLen)), '<wAgentNo>', '')
				,''
				,@sStartNo
				)
		END
		ELSE
		BEGIN
			INSERT INTO #taAgent (
				wAgentCode_Src
				,wAgentCode
				,wAgentNo
				,wSeqNo
				)
			VALUES (
				@pAgentCode + CAST(@sStartNo AS NVARCHAR(5))
				,REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wGroupNo>', @pAgentCode), '<wAgentNo>', CAST(@sStartNo AS NVARCHAR(5)))
				,CAST(@sStartNo AS NVARCHAR(5))
				,@sStartNo
				)
		END

		SET @sStartNo += 1
	END

	--select * from #taAgent;return;
	------------------------------------------------------------------------------
	IF (@pAgentCode = '')
	BEGIN
			;

		WITH ctAgentLst
		AS (
			SELECT m.wGroupNo AS wAgentCode
				,m.wAgentNo
			FROM mAgent m
			INNER JOIN #taAgent t
				ON t.wAgentCode_Src = m.wGroupNo
			WHERE m.wType = 'agent'
			
			UNION ALL
			
			SELECT m.wAgentCode_Old
				,m.wAgentNo
			FROM mAgent m
			INNER JOIN #taAgent t
				ON t.wAgentCode = m.wAgentCode_Old
			WHERE m.wType = 'agent'
			)
		SELECT m.wAgentCode
			,m.wAgentNo
		FROM #taAgent m
		LEFT JOIN ctAgentLst c
			ON c.wAgentCode = m.wAgentCode_Src
		WHERE c.wAgentCode IS NULL
		ORDER BY wSeqNo
	END
	ELSE
	BEGIN
			;

		WITH ctAgentLst
		AS (
			SELECT (m.wGroupNo + m.wAgentNo) AS wAgentCode
				,m.wAgentNo
			FROM mAgent m
			INNER JOIN #taAgent t
				ON t.wAgentCode_Src = (m.wGroupNo + m.wAgentNo)
			WHERE m.wType = 'agent'
			
			UNION ALL
			
			SELECT m.wAgentCode_Old
				,m.wAgentNo
			FROM mAgent m
			INNER JOIN #taAgent t
				ON t.wAgentCode = m.wAgentCode_Old
			WHERE m.wType = 'agent'
			)
		SELECT m.wAgentCode
			,m.wAgentNo
		FROM #taAgent m
		LEFT JOIN ctAgentLst c
			ON c.wAgentCode = m.wAgentCode_Src
		WHERE c.wAgentCode IS NULL
		ORDER BY wSeqNo
	END

	--select wAgentCode 
	--	from #taAgent m
	--	where not exists (select RowId from mAgent a where ((a.wGroupNo+a.wAgentNo) = m.wAgentCode Or a.wAgentCode_Old = m.wAgentCode) And a.wType = 'agent')
	--	order by wSeqNo 
	DROP TABLE #taAgent
END
GO
