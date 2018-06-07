SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetPlaceQuitRollTran]
	@pCompNo				INT,
	@pAgentCode             NVARCHAR(20) = '',
	@pStartDateTime         datetime,
	@pEndDateTime           datetime,
	@pPlaceCheckIn		    varchar(1)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE(
	wCompNo int,
	wAgentCodeIn varchar(14),
	wAgentCode nvarchar(20),
	wCName nvarchar(30),
	wCageCodeIn varchar(14),
	wTranNo varchar(14),
	wInDateTime datetime,
	wOutDateTime datetime,
	wRolling numeric(22,4),
	wStatus varchar(2),
	wStatus_Place varchar(2)
	);
	--SELECT * FROM @sRtn

    CREATE TABLE #sRtn (
	wCompNo int,
	wAgentCodeIn varchar(14),
	wAgentCode nvarchar(20),
    wCName nvarchar(30),
	wCageCodeIn varchar(14),
	wTranNo varchar(14),
	wInDateTime datetime,
	wOutDateTime datetime,
	wRolling numeric(22,4),
	wStatus varchar(2),
	wStatus_Place varchar(2)
	)

	CREATE TABLE #sStatusOpen (
	wCompNo int,
	wAgentCodeIn varchar(14),
	wAgentCode nvarchar(20),
	wCName nvarchar(30),
	wCageCodeIn varchar(14),
	wTranNo varchar(14),
	wInDateTime datetime,
	wOutDateTime datetime,
	wRolling numeric(22,4),
	wStatus varchar(2),
	wStatus_Place varchar(2)
	)

	INSERT INTO #sStatusOpen
	SELECT ert.wCompNo, ert.wAgentCodeIn, ma.wAgentCode,wCName, ert.wCageCodeIn,wTranNo,wInDateTime,wOutDateTime,wRolling,ert.wStatus,wStatus_Place FROM dbo.eRollTran ert 
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	WHERE (@pCompNo = ert.wCompNo OR @pCompNo = 0)
	AND (@pAgentCode = ma.wAgentCode OR @pAgentCode = '')
	AND ma.wType = 'Agent'
	AND ert.wStatus = 'O'
	AND ISNULL(ert.wShowType,'') in ('','BX','E')

	INSERT INTO #sRtn
	SELECT ert.wCompNo, ert.wAgentCodeIn, ma.wAgentCode,wCName,  ert.wCageCodeIn,wTranNo,wInDateTime,wOutDateTime,wRolling,ert.wStatus,ISNULL(wStatus_Place,'O') FROM dbo.eRollTran ert 
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	WHERE (@pCompNo = ert.wCompNo OR @pCompNo = 0)
	AND (@pAgentCode = ma.wAgentCode OR @pAgentCode = '')
	AND ma.wType = 'Agent'
	AND ert.wOutDateTime BETWEEN @pStartDateTime AND @pEndDateTime
	AND ert.wStatus = 'C'
	AND ISNULL(ert.wShowType,'') in ('','BX','E')

	INSERT INTO #sRtn
	SELECT sso.wCompNo, sso.wAgentCodeIn, sso.wAgentCode,wCName,  sso.wCageCodeIn,wTranNo,wInDateTime,wOutDateTime,wRolling,sso.wStatus,ISNULL(wStatus_Place,'O') FROM #sStatusOpen sso
	WHERE sso.wStatus_Place = 'C'

	SELECT * FROM #sRtn sr ORDER BY wOutDateTime DESC
END




GO
