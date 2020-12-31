SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSOperateCustWinDouble]
(
	/*
		版面：OP#38774,營運SMS - 客上2倍SMS報數

		exec [spq].[GetSMSOperateCustWinDouble] 'YTA100343'
	*/
	@pRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRefNoList TABLE(
		wRefNo VARCHAR(20)
	)
		
	IF EXISTS(SELECT 1 FROM dbo.eOperateTranTrip eott WHERE eott.wOperateRefNo = @pRefNo AND eott.wStatus = 'A')
	BEGIN
		;WITH cteTripGroupNo AS(
			SELECT eott.wTripGroupNo
			FROM dbo.eOperateTranTrip eott
			WHERE eott.wOperateRefNo = @pRefNo AND 
					eott.wStatus = 'A'
			GROUP BY eott.wTripGroupNo
		)
		INSERT INTO @sRefNoList
		(
			wRefNo
		)
		SELECT eott.wOperateRefNo
		FROM dbo.eOperateTranTrip eott
		INNER JOIN cteTripGroupNo ctgn ON ctgn.wTripGroupNo = eott.wTripGroupNo
		WHERE eott.wStatus = 'A'
		GROUP BY eott.wOperateRefNo
	END
	ELSE
	BEGIN
		INSERT INTO @sRefNoList
		(
			wRefNo
		)
		VALUES
		(
			@pRefNo
		)
	END

	SELECT eotd.wAgentCodeIn, eotd.wIntroducer
	FROM @sRefNoList srnl
	INNER JOIN RollsMary_Operate.dbo.eOperateTran eot ON srnl.wRefNo = eot.wRefNo
	INNER JOIN RollsMary_Operate.dbo.eOperateTranDtl eotd ON eotd.wOperateTranRID = eot.RowID
	WHERE eotd.wStatusOperate = '10'
	GROUP BY eotd.wAgentCodeIn, eotd.wIntroducer
END
GO
