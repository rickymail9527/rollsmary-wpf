SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVwShiftAuthHasRight]
(
	@pAuthCompNo		INT,
	@pDate				VARCHAR(30),
	@pShift				VARCHAR(30),
	@pCiphers			VARCHAR(8000), -- 经过加密运算的参数（wcf 加密）
	@pAuthEntry			VARCHAR(30),	
	@pLineGrp nvarchar(10)	
)
AS
BEGIN
	DECLARE @_exclude			AS BIT = 0,
			@_tranDate			AS DATE,
			@_actionCode		AS NVARCHAR(4000) = '',
			@_cardActionCode	AS NVARCHAR(4000) = '',
			@_ctrlMode			AS NVARCHAR(4000) = '',
			@_actionModeNum		AS INT = 0,
			@_authFunction		AS VARCHAR(128),
			@_tranShift			AS VARCHAR(30) = @pShift,
			@dRowID				AS BIGINT;

	DECLARE @uCageCodeIn		AS VARCHAR(8000),
			@uCompNo			AS BIGINT,
			@uLineGrp nvarchar(10),
			@uDept				AS NVARCHAR(4000);

	DECLARE @sRowID				AS BIGINT,
			@sValue				AS NVARCHAR(4000);

	DECLARE @cRowID				AS BIGINT,
			@cDate				AS DATETIME,
			@cShift				AS VARCHAR(30);

	DECLARE @_rtn TABLE(
		[RowID]				BIGINT,
		[wCageCodeIn]		VARCHAR(14),
		[wCompNo]			INT,
		[wDate]				DATE,
		[wLineGrp]			VARCHAR(10),
		[wAuthCompNo]		INT,
		[wShift]			CHAR(1),
		[wUpdBy]			BIGINT,
		[wUpdDt]			DATETIME2(7),
		[wUserRID]			BIGINT,
		[wCompCName]		NVARCHAR(30),
		[wCompEName]		NVARCHAR(40),
		[wAuthCompCName]	NVARCHAR(30),
		[wAuthCompEName]	NVARCHAR(40),
		[wAuthUsrId]		VARCHAR(15),
		[wAuthCName]		NVARCHAR(30),
		[wUpdByCName]		NVARCHAR(30)
	);
	SELECT TOP 1 @dRowID = RowID, @uDept = wDept, @uCageCodeIn = wCageCodeIn, @uCompNo = wCompNo, @uLineGrp = wLineGrp FROM mUsr WHERE wActionCode = @pCiphers AND wStatus = 'ACTIVE';
	IF @dRowID IS NOT NULL BEGIN
		IF @pAuthEntry = 'UPD_AGENT_DTL' BEGIN
			SET @_authFunction = 'AGENTAMEND_AUTH_EXCLUDE_DEPT';
			SELECT TOP 1 @sRowID = RowID, @sValue = wValue FROM mSysTable WHERE wItemCode = @_authFunction;
			IF @sRowID IS NOT NULL AND CHARINDEX('|' + @uDept + '|', @sValue) > 0  BEGIN 
				SET @_exclude = 1;	
			END
		END
		IF @pDate IS NULL OR ISNULL(@pShift, '') = '' BEGIN
			SELECT TOP 1 @cRowID = RowID, @cDate = wDate, @cShift = wShift FROM eCompShift WHERE wCompNo = @pAuthCompNo AND wComplete = 0 ORDER BY wStartDateTime DESC;
			IF @cRowID IS NOT NULL BEGIN
				SET @_tranDate = CAST(ISNULL(@cDate, DATEADD(HOUR, 8, GETUTCDATE())) AS DATE);
				SET @_tranShift = @cShift;
			END
		END
		IF @_exclude = 1 BEGIN
			INSERT INTO @_rtn(RowID, wCageCodeIn, wCompNo, wDate, wShift, wLineGrp, wUserRID, wAuthCompNo)
			VALUES(0,@uCageCodeIn, @uCompNo, @_tranDate, @_tranShift, @uLineGrp, @dRowID, @pAuthCompNo)
		END
		ELSE BEGIN
			INSERT INTO @_rtn(RowID,wCageCodeIn, [wCompNo],[wDate], [wLineGrp], [wAuthCompNo], [wShift],[wUpdBy], [wUpdDt],[wUserRID],[wCompCName] , [wCompEName], [wAuthCompCName], [wAuthCompEName], [wAuthUsrId],[wAuthCName],[wUpdByCName])
			SELECT RowID,wCageCodeIn, [wCompNo],[wDate], [wLineGrp], [wAuthCompNo], [wShift]
			,[wUpdBy], [wUpdDt],[wUserRID],[wCompCName] , [wCompEName], [wAuthCompCName], [wAuthCompEName]
			 ,[wAuthUsrId],[wAuthCName],[wUpdByCName]  FROM vwShiftAuth WHERE wAuthCompNo = @pAuthCompNo AND wDate = @_tranDate AND wLineGrp = @pLineGrp AND (wShift = @_tranShift OR wShift = '4') AND RowID = @dRowID
		END
	END
	SELECT * FROM @_rtn;
END
GO
