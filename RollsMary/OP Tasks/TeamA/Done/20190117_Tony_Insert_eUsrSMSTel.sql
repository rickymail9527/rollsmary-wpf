
CREATE TABLE #temp_eUsrSMSTel
	(	rowNo	bigint ,
		RowID	bigint	 NULL,
		wAgentCodeIn	varchar(14)	,
		wCustomerRid	bigint	NULL,
		wType	varchar(10)	 ,
		wUserLineGrp	nvarchar(10)	,
		wDialCode	varchar(5)	,
		wTel	varchar(20)	 ,
		wSMSGrp	varchar(50)	 ,
		wManageLvlAgentCodeIn	varchar(14)	,
		wSeq	int	 ,
		wCountryCode	char(3)	,
		wSunBinding	char(1)	
	);	
	DECLARE @sBeginTranCount INT = 0,@pMainCompNo INT=10,@sRowID BIGINT = 0;
		BEGIN TRY;
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END;

 WITH cteAgenTel AS (
	SELECT	 ust.RowID,
			 ust.wAgentCodeIn,
			 ust.wDialCode,
			 ust.wTel,'+'+ ust.wDialCode + ust.wTel AS wDialCodeAndTel 
	 FROM RollsMary.dbo.eUsrSMSTel ust  WHERE ust.wSMSGrp='TEL_GRP_TEL'
),
cteAgentExt AS (
		SELECT wAgentCodeIn, value  AS wBindingSunAppTel
		FROM RollsMary.dbo.mAgentExt  
		CROSS APPLY STRING_SPLIT(wBindingSunAppTel, ',') WHERE wBindingSunAppTel!=''
),
cteEqualTel AS (
SELECT ctae.wAgentCodeIn,
				ctae.wBindingSunAppTel,
				ctat.RowID, 
				ctat.wDialCodeAndTel,
				CASE WHEN ctae.wBindingSunAppTel=ctat.wDialCodeAndTel THEN 'Y' ELSE'N'END AS wSameTel
		FROM cteAgentExt ctae 
		full JOIN cteAgenTel ctat ON ctat.wAgentCodeIn = ctae.wAgentCodeIn AND ctat.wDialCodeAndTel=ctae.wBindingSunAppTel
		),
cteMissingOnUsrSMSTel AS (
		SELECT * FROM cteEqualTel WHERE wSameTel='N' AND cteEqualTel.wBindingSunAppTel IS NOT NULL 
		),cteDiaCode AS (

SELECT DISTINCT '+'+ CONVERT( VARCHAR(5),wDialCode) AS wDialCode,wDialCode AS wDialCode_Org,wCountryCode FROM RollsMary.dbo.mCountry
)
INSERT INTO #temp_eUsrSMSTel
SELECT	 ROW_NUMBER() OVER(ORDER BY wAgentCodeIn ASC) AS rowNo,
		 0 AS RowID,
		missingUST.wAgentCodeIn,
		NULL AS wCustomerRid,
		'AGENT' AS wType,
		NULL AS wUserLineGrp,
		CONVERT(VARCHAR(5),cteDC.wDialCode_Org) AS wDialCode,
		CONVERT(varchar(20), REPLACE( missingUST.wBindingSunAppTel,cteDC.wDialCode,'')) AS wTel,
		'TEL_GRP_TEL' AS wSMSGrp,
		NULL AS wManageLvlAgentCodeIn,
		0 AS wSeq,
		cteDC.wCountryCode AS wCountryCode,
		'Y' AS wSunBinding
	 FROM cteMissingOnUsrSMSTel	missingUST
	 INNER JOIN cteDiaCode cteDC ON missingUST.wBindingSunAppTel LIKE cteDC.wDialCode+'%'
	 DECLARE @ROWCOUNT int =0, @currRow INT=1;
	 SELECT @ROWCOUNT= MAX(rowNo) FROM #temp_eUsrSMSTel

	 
	 WHILE @currRow<@ROWCOUNT BEGIN	 

	 SELECT @pMainCompNo=ma.wCompNo FROM #temp_eUsrSMSTel temp INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = temp.wAgentCodeIn

	 EXEC RollsMary.spa.GetRowID @pMainCompNo, 'eUsrSMSTel', @sRowID OUTPUT

	 UPDATE #temp_eUsrSMSTel SET RowID=@sRowID WHERE rowNo=@currRow;	 

	 SET @currRow=@currRow+1
	 END

	 INSERT INTO RollsMary.dbo.eUsrSMSTel
	 (	 RowID,
	     wAgentCodeIn,
	     wCustomerRid,
	     wType,
	     wUserLineGrp,
	     wDialCode,
	     wTel,
	     wSMSGrp,
	     wManageLvlAgentCodeIn,
	     wSeq,
	     wCountryCode,
	     wSunBinding )
	SELECT RowID,wAgentCodeIn,wCustomerRid,wType,wUserLineGrp,wDialCode,wTel,wSMSGrp,wManageLvlAgentCodeIn,wSeq,wCountryCode,wSunBinding FROM #temp_eUsrSMSTel
		 
	IF @sBeginTranCount = 0
		AND @@trancount > 0
	BEGIN
		PRINT '0'
	
		COMMIT
	END
	END TRY
	BEGIN CATCH		
		PRINT '1'

		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

			PRINT @sCatchErrorMessage
		BEGIN		
			ROLLBACK;
		END	
	END CATCH

	SELECT * FROM #temp_eUsrSMSTel ORDER BY rowNo

	IF OBJECT_ID('tempdb..#temp_eUsrSMSTel') IS NOT NULL
		DROP TABLE #temp_eUsrSMSTel;
