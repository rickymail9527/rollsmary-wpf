SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SeteUsrSMSTelTelGrpApp]
	@pIsTryRun		CHAR(1) = 'Y', -- Y / N
	@pAgentCodeIn	VARCHAR(14) = '', 
	@pDialCode		VARCHAR(5) = '',  
	@pTel			VARCHAR(20) = ''
AS
BEGIN
	/*
		OP#43134, batch update : 戶口 或 授權人的 "綁定太陽城手機應用程式"

		EXEC [util].[SeteUsrSMSTelTelGrpApp]  'Y' , '10000000015857', '86',  '44445555';
		EXEC [util].[SeteUsrSMSTelTelGrpApp]  'Y' , '', '',  '';

	*/

	-----------------------------------------------------------------------
	
	DECLARE @sXMLStr					NVARCHAR(MAX),	
			@sIsTryRun		CHAR(1) = @pIsTryRun, -- Y / N
			@sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn, 
			@sDialCode		VARCHAR(5) = @pDialCode,  
			@sTel			VARCHAR(20) = @pTel,
			@sVersion		NVARCHAR(MAX) = '2021-03-10T15:56:56.0954056+08:00';

	DECLARE @sSetUsrSMSTel TABLE (
		[wSMSGrp] varchar(50),
		[wAgentCodeIn] varchar(14), 
		[wDialCode] varchar(5), 
		[wTel] varchar(20)
	)

	DECLARE @sUpdateSetUsrSMSTel TABLE (
		[RowID] BIGINT,
		[wAgentCodeIn] varchar(14), 
		[wDialCode] varchar(5), 
		[wTel] varchar(20),
		[wStatus] CHAR(1),
		[wSMSGrp] varchar(50)
	)

	
	DECLARE @sInsertSetUsrSMSTel TABLE (
		[RowID] BIGINT,
		[wAgentCodeIn] varchar(14), 
		[wDialCode] varchar(5), 
		[wTel] varchar(20),
		[wStatus] CHAR(1),
		[wSMSGrp] varchar(50)
	)



	------------------------------------------------------------------------------
	;WITH cteSFAPPUsrSMSTel AS (
		SELECT * FROM RollsMary.dbo.eUsrSMSTel eust 
		WHERE (eust.wDialCode = @sDialCode OR ISNULL(@sDialCode,'') = '') AND 
				(eust.wTel = @sTel OR ISNULL(@sTel,'') = '') AND
				(eust.wAgentCodeIn = @sAgentCodeIn OR ISNULL(@sAgentCodeIn,'') = '')

	), cteDataSMS AS (
		SELECT sdssust.wSMSGrp, sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel
		FROM cteSFAPPUsrSMSTel AS sdssust
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = sdssust.wAgentCodeIn AND (ma.wLineGrp NOT IN ('Q','V') AND ma.wShareGrp NOT IN ('EA')) AND (ma.wType = 'AGENT' OR (ma.wType = 'AUTH' AND ISNULL(ma.wAuthIdentity,'') = 'OWNER'))
		WHERE sdssust.wSMSGrp = 'TEL_GRP_TEL' AND sdssust.wAgentCodeIn IS NOT NULL
		GROUP BY sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel, sdssust.wSMSGrp
	)
	INSERT INTO @sSetUsrSMSTel
	SELECT * FROM cteDataSMS

	SELECT 'AllUsrSMSTel_IVR' AS 'SMSTel_IVR', * FROM @sSetUsrSMSTel
	
	------------------------------------------------------------------------------

	IF @sIsTryRun = 'Y'
	BEGIN

		SELECT 'Update SF' AS 'Update' , csaust.RowID, stst.wAgentCodeIn, stst.wDialCode, stst.wTel, csaust.wStatus, csaust.wSMSGrp
		FROM @sSetUsrSMSTel stst
		INNER JOIN RollsMary.dbo.eUsrSMSTel csaust ON stst.wAgentCodeIn = csaust.wAgentCodeIn 

			AND stst.wDialCode = csaust.wDialCode 
			AND stst.wTel = csaust.wTel 
		WHERE  csaust.wSMSGrp = 'TEL_GRP_APP' AND csaust.wStatus = 'T'

		SELECT 'Insert SF'  AS 'Insert', csaust.RowID, stst.wAgentCodeIn, stst.wDialCode, stst.wTel, csaust.wStatus, csaust.wSMSGrp
		FROM @sSetUsrSMSTel stst
		LEFT JOIN RollsMary.dbo.eUsrSMSTel csaust ON stst.wAgentCodeIn = csaust.wAgentCodeIn 
			AND stst.wDialCode = csaust.wDialCode 
			AND stst.wTel = csaust.wTel 
			AND	 csaust.wSMSGrp = 'TEL_GRP_APP'
		WHERE csaust.RowID IS NULL

	END
	ELSE IF @sIsTryRun = 'N'
	BEGIN

		-----------------------------------
		-- Update RollsMary.dbo.eUsrSMSTel

		INSERT INTO @sUpdateSetUsrSMSTel
		SELECT csaust.RowID AS RowID, 
				stst.wAgentCodeIn AS wAgentCodeIn, 
				stst.wDialCode AS wDialCode,
				stst.wTel AS wTel, 
				csaust.wStatus AS wStatus,
				csaust.wSMSGrp AS wSMSGrp
		FROM @sSetUsrSMSTel stst
		INNER JOIN RollsMary.dbo.eUsrSMSTel csaust ON stst.wAgentCodeIn = csaust.wAgentCodeIn 
			AND stst.wDialCode = csaust.wDialCode 
			AND stst.wTel = csaust.wTel 
		WHERE  csaust.wSMSGrp = 'TEL_GRP_APP' AND csaust.wStatus = 'T';

		
		UPDATE RollsMary.dbo.eUsrSMSTel
		SET  wStatus = 'A' , wSunBinding ='A'
		FROM  @sUpdateSetUsrSMSTel usust
		WHERE usust.RowID = eUsrSMSTel.RowID

		SELECT 'Update' AS 'Update' , * FROM @sUpdateSetUsrSMSTel
	
		-----------------------------------
		-- Insert  RollsMary.dbo.eUsrSMSTel
		INSERT INTO @sInsertSetUsrSMSTel
		SELECT csaust.RowID AS RowID, 
				stst.wAgentCodeIn AS wAgentCodeIn, 
				stst.wDialCode AS wDialCode,
				stst.wTel AS wTel, 
				csaust.wStatus AS wStatus,
				stst.wSMSGrp AS wSMSGrp
		FROM @sSetUsrSMSTel stst
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = stst.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eUsrSMSTel csaust ON stst.wAgentCodeIn = csaust.wAgentCodeIn 
			AND stst.wDialCode = csaust.wDialCode 
			AND stst.wTel = csaust.wTel 
			AND	 csaust.wSMSGrp = 'TEL_GRP_APP'
		WHERE csaust.RowID IS NULL;

		SET @sXMLStr = ''

		SELECT @sXMLStr = (
			SELECT 
				0 AS RowID,
				sisust.wAgentCodeIn,
				csaust.wCustomerRid,
				csaust.wType,
				csaust.wUserLineGrp,
				sisust.wDialCode,
				sisust.wTel,
				'TEL_GRP_APP' AS wSMSGrp,
				csaust.wManageLvlAgentCodeIn,
				csaust.wSeq,
				csaust.wCountryCode,
				'Y' AS wSunBinding,
				'1000000000' AS wUpdBy,
				GETDATE() AS wUpdDt,
				'A' AS wStatus,
				'I' AS RecordState
			FROM @sInsertSetUsrSMSTel AS sisust
			LEFT JOIN RollsMary.dbo.eUsrSMSTel csaust ON sisust.wAgentCodeIn = csaust.wAgentCodeIn 
				AND sisust.wDialCode = csaust.wDialCode 
				AND sisust.wTel = csaust.wTel 
				AND	 csaust.wSMSGrp = 'TEL_GRP_TEL'
			FOR XML RAW('Record'), ROOT('DataSet')
		)

		DECLARE @sInsertCount INT = 0;
		
		SET @sInsertCount= (SELECT COUNT(*) FROM @sInsertSetUsrSMSTel sisust);
	

		SELECT @sXMLStr AS 'INSERT XML';

		IF (ISNULL(@sXMLStr,'') != '' AND @sInsertCount > 0 )
		BEGIN
			DECLARE @pErrCode INT,
					@pErrMsg NVARCHAR(200);

			EXEC RollsMary.spa.SetUsrSMSTel @pXML = @sXMLStr,                 -- xml
								@pMainCompNo = 95,             -- int
								@pNonceToken = '',            -- varchar(64)
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
								@pRtnTable = ''               -- char(1)
		
		END 

	

		SELECT 'Insert' AS 'Insert'  , * FROM @sInsertSetUsrSMSTel
	END

	----------------------
	SELECT 'Result==>' AS 'Result', eust.* 
	FROM @sSetUsrSMSTel sst
	INNER JOIN rollsmary.dbo.eUsrSMSTel eust ON  eust.wDialCode = sst.wDialCode AND eust.wTel = sst.wTel AND eust.wAgentCodeIn = sst.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
	----------------------
END
GO
