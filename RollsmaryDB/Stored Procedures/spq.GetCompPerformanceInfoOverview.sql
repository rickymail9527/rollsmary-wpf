SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	太陽城集團 各館 - 業績概要 API
-- =============================================
CREATE PROCEDURE [spq].[GetCompPerformanceInfoOverview]
	@pYearMth varchar(6)
AS
BEGIN
	SET NOCOUNT ON;

	--EXEC [spq].[GetCompPerformanceInfoOverview] '201711'

	DECLARE @sReturn TABLE (
		wRowNum int,
		wLocation varchar(50),
		wCompNo int,
		wRolling numeric(18, 4),
		wWinLoss numeric(18, 4),
		wWinLossRatio numeric(10, 2),		
		wRollingLastMth numeric(18, 4),
		wRollingPercent numeric(10, 2),
		wTargetAmt numeric(18, 4)
	)

	--DBML
	--select * from @sReturn
	--return;
	--

	DECLARE @pLastYearMth varchar(6)

	IF(@pYearMth IS NULL)
	BEGIN
		SET @pYearMth = FORMAT(dbo.fnUTC8Now(), 'yyyyMM')
	END

	SET @pLastYearMth = FORMAT(DATEADD(month, -1, convert(date, @pYearMth + '01', 112)), 'yyyyMM')

	;WITH cteLastMonth AS(
		SELECT mcpi.wCompNo, (mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) AS wRolling
		FROM stg.mCompPerformanceInfo mcpi
		WHERE FORMAT(wDate, 'yyyyMM') = @pLastYearMth
	)
	INSERT INTO @sReturn
	SELECT
		ROW_NUMBER() OVER(
			PARTITION BY mc.wLocation
			ORDER BY 
			SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) DESC			
		) AS wRowNum,
		mc.wLocation,
		mcpi.wCompNo,			
		SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) AS wRolling,
		SUM(mcpi.wWinLoss) AS wWinLoss, 
		CASE WHEN SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) = 0 
			THEN 0
		ELSE 
			SUM(mcpi.wWinLoss) / SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) * 100 
		END AS wWinLossRatio,
		ISNULL(SUM(clm.wRolling), 0) AS wRollingLastMth,
		CASE WHEN SUM(clm.wRolling) = 0 OR SUM(clm.wRolling) IS NULL 
			THEN CASE WHEN SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) = 0 
				THEN 0 
			ELSE 100 END 
		ELSE 
			(SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) - SUM(clm.wRolling)) / SUM(clm.wRolling) * 100 
		END AS wRollingPercent,
		0
	FROM stg.mCompPerformanceInfo mcpi
	LEFT JOIN cteLastMonth clm ON mcpi.wCompNo = clm.wCompNo
	INNER JOIN dbo.mCompany mc ON mc.wCompNo = mcpi.wCompNo
	WHERE FORMAT(wDate, 'yyyyMM') = @pYearMth
	GROUP BY mc.wLocation, mcpi.wCompNo
	ORDER BY mc.wLocation, wRowNum

	SELECT * FROM @sReturn
END

GO
