SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndServiceLog]
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10),
	@pAgentCodeIn	VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchServiceLog VARCHAR(1);
			
		SET @sTable = 'eServiceLog';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchServiceLog OUTPUT;	--varchar(1)


	;WITH cteAllServiceLog AS (
	   SELECT esl.RowID,
			esl.wProcessName,
			esl.wLocationGrp,
			esl.wTryRun,
			esl.wLineGrp,
			esl.wYearMth,
			esl.wStartDateTime,
			esl.wEndDateTime,
			esl.wUpdBy,
			esl.wAgentCodeIn FROM dbo.eServiceLog AS esl
	   UNION ALL
	   SELECT vsl.RowID,
			vsl.wProcessName,
			vsl.wLocationGrp,
			vsl.wTryRun,
			vsl.wLineGrp,
			vsl.wYearMth,
			vsl.wStartDateTime,
			vsl.wEndDateTime,
			vsl.wUpdBy,
			vsl.wAgentCodeIn FROM arch.vwServiceLog AS vsl WHERE @sUseArchServiceLog = 'Y'
	),
	cteData
	AS (
		SELECT sl.RowID,
			sl.wProcessName,
			sl.wLocationGrp,
			sl.wTryRun,
			sl.wLineGrp,
			sl.wYearMth,
			sl.wStartDateTime,
			sl.wEndDateTime,
			sl.wUpdBy,
			u.wCName AS wUpdByName,
			sl.wAgentCodeIn
		FROM cteAllServiceLog sl
		LEFT JOIN dbo.mUsr u
			ON u.RowID = sl.wUpdBy
		)
	SELECT *
	FROM cteData
	WHERE (cteData.wProcessName = 'spa.SetMthEndInfo')
		AND (cteData.wLocationGrp = @pLocationGrp)
		AND (cteData.wYearMth = @pYearMth)
		AND (cteData.wLineGrp = @pLineGrp)
		AND cteData.wAgentCodeIn = @pAgentCodeIn

END
GO
