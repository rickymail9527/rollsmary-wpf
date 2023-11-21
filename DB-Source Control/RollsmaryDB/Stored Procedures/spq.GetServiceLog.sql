SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetServiceLog]
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10),
	@pAgentCodeIn	VARCHAR(14),
	@pProcessName   VARCHAR(50)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchServiceLog VARCHAR(1);

		SET @sTable = 'eServiceLog';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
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
	)
	SELECT esl.RowID,
		esl.wProcessName,
	    esl.wLocationGrp,
	    esl.wTryRun,
	    esl.wLineGrp,
	    esl.wYearMth,
	    esl.wStartDateTime,
	    esl.wEndDateTime,
	    esl.wUpdBy,
	    esl.wAgentCodeIn,
		u.wCName AS wUpdByName
	FROM cteAllServiceLog esl 
	LEFT JOIN  dbo.mUsr u
			ON u.RowID = esl.wUpdBy
	WHERE (esl.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND (esl.wYearMth = @pYearMth)
		AND (esl.wLineGrp = @pLineGrp)
		AND (esl.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND (esl.wProcessName = @pProcessName OR @pProcessName = '')

END
GO
