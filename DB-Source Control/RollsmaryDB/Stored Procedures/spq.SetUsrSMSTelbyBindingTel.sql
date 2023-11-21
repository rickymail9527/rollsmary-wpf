SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[SetUsrSMSTelbyBindingTel] (	
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN

	SET NOCOUNT ON;
	  DECLARE
	   @sHdrTableName	VARCHAR(50) = 'eUsrSMSTel', -- For RowID
	   @sBeginTranCount INT = 0,	  		
	   @sDocHandle		INT,
	   @sRowID			BIGINT = 0,
	   @sLoopStart		INT		  = 1,
	   @curRow			INT=1,
	   @wBindingSunAppTel NVARCHAR(300)='',
	   @wAgentCodeIn	VARCHAR(14)='',
	   @ROWCOUNT		int =0,
	   @sNow            DATETIME2 = dbo.fnUTC8Now()
	   ;
	   	SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';

		CREATE TABLE #sBindingTel  (
			wAgentCodeIn VARCHAR(14),
			wBindingSunAppTel NVARCHAR(300)
		)	  

    	IF @pXML IS NOT NULL BEGIN        
		  INSERT INTO #sBindingTel	
		  SELECT  DISTINCT T.tmp.value('../wAgentCodeIn[1]','varchar(14)')  AS wAgentCodeIn  ,
				  t.tmp.value('../wBindingSunAppTel[1]','nvarchar(300)') AS  wBindingSunAppTel         
		   		 FROM @pXML.nodes('/DataSet/Record/*') T(tmp)	
	     END		
     
	 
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
				wSunBinding	char(1),
				wUpdBy BIGINT,
				wUpdDt DATETIME2(7),
				wStatus CHAR(1)
				--, wReferrerProfileRID BIGINT
		);	


    BEGIN TRY

		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END
		IF @pActionType='I' BEGIN


				 --- Insert wBindingSunAppTel to eUsrSMSTel
				   ;WITH cteAgenTel AS (
						SELECT	 ust.RowID,
								 ust.wAgentCodeIn,
								 ust.wDialCode,
								 ust.wTel,
								 '+'+ ust.wDialCode + ust.wTel AS wDialCodeAndTel 
								-- , ust.wReferrerProfileRID
						 FROM RollsMary.dbo.eUsrSMSTel ust  WHERE ust.wSMSGrp='TEL_GRP_APP' AND ust.wStatus <> 'T'
					),
					cteEqualTel AS (
					SELECT ctae.wAgentCodeIn,
									ctae.wBindingSunAppTel,
									ctat.RowID, 
									ctat.wDialCodeAndTel,
									CASE WHEN ctae.wBindingSunAppTel=ctat.wDialCodeAndTel THEN 'Y' ELSE'N'END AS wSameTel
									--, ctat.wReferrerProfileRID
							FROM #sBindingTel ctae 
							left JOIN cteAgenTel ctat ON ctat.wAgentCodeIn = ctae.wAgentCodeIn AND ctat.wDialCodeAndTel=ctae.wBindingSunAppTel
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
								'TEL_GRP_APP' AS wSMSGrp,
								NULL AS wManageLvlAgentCodeIn,
								0 AS wSeq,
								cteDC.wCountryCode AS wCountryCode,
								'Y' AS wSunBinding,
								1000000000 AS wUpdBy,
								@sNow AS wUpdDt,
								'A' AS wStatus
								--, missingUST.wReferrerProfileRID
							 FROM cteMissingOnUsrSMSTel	missingUST
							 INNER JOIN cteDiaCode cteDC ON missingUST.wBindingSunAppTel LIKE cteDC.wDialCode+'%'
					
				 SELECT @ROWCOUNT= MAX(rowNo) FROM #temp_eUsrSMSTel

				 SET @curRow=1;
				 WHILE @curRow<=@ROWCOUNT BEGIN	 

						 SELECT @pMainCompNo=ma.wCompNo FROM #temp_eUsrSMSTel temp INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = temp.wAgentCodeIn
		 
						 EXEC RollsMary.spa.GetRowID @pMainCompNo, 'eUsrSMSTel', @sRowID OUTPUT

						 UPDATE #temp_eUsrSMSTel SET RowID=@sRowID WHERE rowNo=@curRow;	 

					 SET @curRow=@curRow+1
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
					 wSunBinding,
					 wUpdBy,
					 wUpdDt,
					 wStatus
					 --, wReferrerProfileRID
					  )
				SELECT RowID,wAgentCodeIn,wCustomerRid,wType,wUserLineGrp,wDialCode,wTel,wSMSGrp,wManageLvlAgentCodeIn,wSeq,wCountryCode,wSunBinding,wUpdBy,wUpdDt,wStatus--,wReferrerProfileRID 
				FROM #temp_eUsrSMSTel;

		END
		--ELSE IF @pActionType = 'U'  BEGIN


		--	CREATE  TABLE #SunBindingList (
		--		RowID BIGINT,
		--		wSunBinding CHAR(1)
		--	)      

		--	SELECT @wAgentCodeIn= wAgentCodeIn FROM #sBindingTel;

						
		--	;WITH cteAgenTel AS (
		--		SELECT	 ust.RowID,
		--						 ust.wAgentCodeIn,
		--						 ust.wDialCode,
		--						 ust.wTel,'+'+ ust.wDialCode + ust.wTel AS wDialCodeAndTel 
		--		 FROM RollsMary.dbo.eUsrSMSTel ust  WHERE ust.wSMSGrp='TEL_GRP_TEL' AND ust.wAgentCodeIn=@wAgentCodeIn AND ust.wStatus <> 'T'
		--	),
		--	cteEqualTel AS (
		--		SELECT ctat.RowID,
		--			CASE WHEN  ctat.wDialCodeAndTel=ctae.wBindingSunAppTel THEN 'Y' ELSE 'N' END AS wSunBinding
		--		FROM   cteAgenTel ctat 
		--			left JOIN #sBindingTel ctae  ON ctat.wAgentCodeIn = ctae.wAgentCodeIn AND ctat.wDialCodeAndTel=ctae.wBindingSunAppTel
		--	)
		--	INSERT INTO #SunBindingList
		--	SELECT cteEqualTel.RowID,cteEqualTel.wSunBinding	FROM cteEqualTel 
			

		--	UPDATE ust SET wSunBinding=sbl.wSunBinding, ust.wUpdDt = @sNow				
		--	FROM RollsMary.dbo.eUsrSMSTel ust  INNER JOIN #SunBindingList sbl ON sbl.RowID = ust.RowID
	
		--END
				
		
	   	IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END	 	   	
	 END TRY
	 BEGIN CATCH
	 DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);
		  	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;

	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;
	   	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;


	
	IF OBJECT_ID('tempdb..#temp_eUsrSMSTel') IS NOT NULL
			DROP TABLE #temp_eUsrSMSTel 
	IF OBJECT_ID('tempdb..#sBindingTel') IS NOT NULL
			DROP TABLE #sBindingTel 
	IF OBJECT_ID('tempdb..#SunBindingList') IS NOT NULL
			DROP TABLE #SunBindingList 
						
END








GO
