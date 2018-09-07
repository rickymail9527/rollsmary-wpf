SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettleLocationPeriod] (
	@pUserLineGrp NVARCHAR(10),
	@pLocationGrp VARCHAR(15)
	)
AS
BEGIN
	SET NOCOUNT ON;

	/*
EXEC spqGetSettleLocationPeriod '','ALL'
*/
	--DECLARE @returnResult TABLE(
	--	wRowID				INT NOT NULL,
	--	wLocationGrp varchar(15),
	--	wLocationName		NVARCHAR(50),
	--	wYearMth varchar(6),
	--	wItemCode			NVARCHAR(40)
	--)
	--SELECT * FROM @returnResult;
	--RETURN
	DECLARE @sItemCode AS VARCHAR(50);

	SET @sItemCode = 'MTHEND_READYPERIOD';

	IF @pUserLineGrp <> ''
	BEGIN
		SET @sItemCode = @sItemCode + '_' + @pUserLineGrp;
	END

	IF (@pLocationGrp = 'ALL')
	BEGIN
		SELECT DISTINCT ms.RowID AS wRowID,
			ms.wLocationGrp,
			N'綜合' AS wLocationName,
			ms.wValue AS wYearMth,
			ms.wItemCode
		FROM mSysTable ms
		WHERE ms.wItemCode = @sItemCode
			AND ms.wLocationGrp = @pLocationGrp
	END
	ELSE
	BEGIN
		SELECT DISTINCT ms.RowID AS wRowID,
			ms.wLocationGrp,
			ml.wTitle AS wLocationName,
			ms.wValue AS wYearMth,
			ms.wItemCode
		FROM mSysTable ms
		INNER JOIN mCompany mc
			ON ms.wLocationGrp = mc.wLocationGrp
		INNER JOIN mLookup ml
			ON mc.wLocation = ml.wCode
				AND ml.wType = 'COUNTRY'
		WHERE ms.wItemCode = @sItemCode
			AND (
				@pLocationGrp = 'mac01'
				OR ms.wLocationGrp = @pLocationGrp
				)
	END
END
GO
