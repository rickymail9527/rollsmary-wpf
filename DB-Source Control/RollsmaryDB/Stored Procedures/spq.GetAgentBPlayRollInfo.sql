SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentBPlayRollInfo]
(
	/*
		exec spq.GetAgentBPlayRollInfo 30, 1000048719, '1000280382'
		exec spq.GetAgentBPlayRollInfo 30, 1000048634, '0'
	*/
	@pCompNo AS INT,
	@pAgentCodeIn AS NVARCHAR(18),
	@pRollTranNo AS NVARCHAR(10)
	--@pBPlayTranRID AS BIGINT,
	--@pBPlayTranDtlRID AS BIGINT
)
AS
BEGIN
	SET NOCOUNT ON

	/* FOR EDMX
	declare @sRollList table
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
		wAgentCodeIn varchar(14),
		wCardCode varchar(5),
		wCurrCode varchar(3),
		wChipCode varchar(10)
		UNIQUE Clustered (wRowId)
    );
	Select * from @sRollList;return;
	--*/
	CREATE TABLE #sRollList (
		wRowId INT identity(1, 1) PRIMARY KEY,
		wCompNo INT,
		wAgentCodeIn varchar(14),
		wCardCode VARCHAR(5),
		wCurrCode varchar(3),
		wChipCode VARCHAR(10) UNIQUE CLUSTERED (wRowId)
		);

	CREATE TABLE #sCardCodeList (wCardCode varchar(5));

	---------------------------------------------------------------------
	DECLARE @sCardCode varchar(5),
	@sTmpCardCode varchar(5),
	@sIsPass VARCHAR(1)

	IF (@pRollTranNo = '0')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wCompNo, wCardCode, wStatus from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wCardCode, wStatus  from dbo.eRollTran WITH (nolock)
		)
		INSERT INTO #sCardCodeList
		SELECT wCardCode
		FROM cteAllRollTran rt WITH (nolock)
		WHERE wCompNo = @pCompNo
			AND wAgentCodeIn = @pAgentCodeIn
			AND wStatus = 'O'

		----
		IF (
				SELECT count(*)
				FROM #sCardCodeList
				WHERE wCardCode = ''
				) = 0
		BEGIN
			SET @sCardCode = '';
		END
		ELSE
		BEGIN
			SET @sIsPass = 'N';
			--SET @sCardCode = 'A';

			--WHILE @sCardCode < 'Z' And @sIsPass='N' BEGIN
			--	IF (Select count(*) from #sCardCodeList Where wCardCode = @sCardCode) = 0 BEGIN
			--		SET @sIsPass = 'Y';
			--	END
			--	ELSE BEGIN
			--		SET @sCardCode = CHAR(ASCII(@sCardCode)+1)
			--	END
			--END		

			DECLARE curTran CURSOR
			FOR
			WITH cte
			AS (SELECT 1 x,	CHAR(0 + 65) y				
				UNION ALL
				SELECT x + 1, CHAR(x + 65)
				FROM cte WHERE x < 26
				),
			cteAll
			AS (SELECT 1 a,	y
				FROM cte
				UNION ALL
				SELECT 2,
				a.y + b.y
				FROM cte a
				CROSS JOIN cte b
				)
			SELECT RTRIM(LTRIM(y))
			FROM cteAll ca
			ORDER BY ca.a,y
			OPEN curTran FETCH NEXT	FROM curTran
			INTO @sTmpCardCode

			WHILE @@FETCH_STATUS = 0 AND @sIsPass = 'N'	BEGIN
				IF (Select count(*) from #sCardCodeList Where wCardCode = @sTmpCardCode) = 0 BEGIN
					SET @sIsPass = 'Y';
					SET @sCardCode = @sTmpCardCode
				END

				FETCH NEXT
				FROM curTran
				INTO @sTmpCardCode
				
			END

			CLOSE curTran

			DEALLOCATE curTran
		END

		-----
		INSERT INTO #sRollList (
			wCompNo,
			wAgentCodeIn,
			wCardCode,
			wCurrCode,
			wChipCode
			)
		SELECT @pCompNo,
			@pAgentCodeIn,
			@sCardCode,
			'',
			''
	END
	ELSE
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode, wCurrCode, wChipCode from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode, wCurrCode, wChipCode from dbo.eRollTran WITH (nolock)
		)
		INSERT INTO #sRollList (
			wCompNo,
			wAgentCodeIn,
			wCardCode,
			wCurrCode,
			wChipCode
			)
		SELECT wCompNo,
			wAgentCodeIn,
			wCardCode,
			wCurrCode,
			wChipCode
		FROM cteAllRollTran rt
		WHERE wTranNo = @pRollTranNo
	END

	----
	-- Return Result
	SELECT *
	FROM #sRollList
END
GO
