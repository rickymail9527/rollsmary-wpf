SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentLabelIdentityHist] (
	@pXML			xml,
	@pMainCompNo	int,
	@pNonceToken	varchar(64),
	@pErrCode		int		= 0 OUTPUT,
	@pErrMsg		nvarchar(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'mAgentLabelIdentityHist', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sLoopStart		INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now(),
	   @sYearMth		varchar(6)		= dbo.fnGetNowPeriodYearMonth(@pMainCompNo);

	SET @sBeginTranCount = @@TRANCOUNT;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	--SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID), *
	SELECT *
	INTO #sDataSet_SetAgentLabelIdentityHist
	FROM OPENXML(@sDocHandle, 'DataSet/Record',1)
		WITH(
			wAgentCodeIn	varchar(14),
			wDepartmentCD	varchar(30),
			wYearMth		varchar(6),
			wType			varchar(30),
			wValue			varchar(50),
			wUpdBy			bigint,
			wUpdDt			datetime2(7)
		);
	
	--SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID), *
	SELECT *
	INTO #sDataSet_SetAgentLabelIdentityHist_Insert
	FROM OPENXML(@sDocHandle, 'DataSet/Record',1)
		WITH(
			wAgentCodeIn	varchar(14),
			wDepartmentCD	varchar(30),
			wYearMth		varchar(6),
			wType			varchar(30),
			wValue			varchar(50),
			wUpdBy			bigint,
			wUpdDt			datetime2(7)
		) AS malih
	WHERE NOT EXISTS(
		--SELECT wAgentCodeIn, wDepartmentCD, wYearMth, wType
		SELECT *
		FROM mAgentLabelIdentityHist AS sdssalih 
		WHERE malih.wAgentCodeIn = sdssalih.wAgentCodeIn AND 
			malih.wDepartmentCD = sdssalih.wDepartmentCD AND 
			malih.wYearMth = ISNULL(sdssalih.wYearMth, '') AND 
			malih.wType = sdssalih.wType
	);

	--SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID), *
	SELECT *
	INTO #sDataSet_SetAgentLabelIdentityHist_Update
	FROM OPENXML(@sDocHandle, 'DataSet/Record',1)
		WITH(
			wAgentCodeIn	varchar(14),
			wDepartmentCD	varchar(30),
			wYearMth		varchar(6),
			wType			varchar(30),
			wValue			varchar(50),
			wUpdBy			bigint,
			wUpdDt			datetime2(7)
		) AS malih
	WHERE EXISTS(
		--SELECT wAgentCodeIn, wDepartmentCD, wYearMth, wType
		SELECT *
		FROM mAgentLabelIdentityHist AS sdssalih 
		WHERE malih.wAgentCodeIn = sdssalih.wAgentCodeIn AND 
			malih.wDepartmentCD = sdssalih.wDepartmentCD AND 
			malih.wYearMth = ISNULL(sdssalih.wYearMth, '') AND 
			malih.wType = sdssalih.wType
	);

	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF(SELECT COUNT(*) FROM #sDataSet_SetAgentLabelIdentityHist_Insert AS sdssalihi) > 0
			INSERT INTO dbo.mAgentLabelIdentityHist
			(
			    wAgentCodeIn,
			    wDepartmentCD,
			    wYearMth,
			    wType,
			    wValue,
			    wUpdBy,
			    wUpdDt
			)
			SELECT wAgentCodeIn, wDepartmentCD, ISNULL(wYearMth, ''), wType, wValue, wUpdBy, wUpdDt FROM #sDataSet_SetAgentLabelIdentityHist_Insert AS sdssalihi;
		
		IF(SELECT COUNT(*) FROM #sDataSet_SetAgentLabelIdentityHist_Update AS sdssalihu) > 0
			UPDATE dbo.mAgentLabelIdentityHist
			SET
			    dbo.mAgentLabelIdentityHist.wValue = sdssalihu.wValue, -- varchar
			    dbo.mAgentLabelIdentityHist.wUpdBy = sdssalihu.wUpdBy, -- bigint
			    dbo.mAgentLabelIdentityHist.wUpdDt = sdssalihu.wUpdDt -- datetime2
			FROM
				#sDataSet_SetAgentLabelIdentityHist_Update AS sdssalihu
			WHERE
				dbo.mAgentLabelIdentityHist.wAgentCodeIn = sdssalihu.wAgentCodeIn AND -- varchar
			    dbo.mAgentLabelIdentityHist.wDepartmentCD = sdssalihu.wDepartmentCD AND -- varchar
			    dbo.mAgentLabelIdentityHist.wYearMth = sdssalihu.wYearMth AND -- varchar
			    dbo.mAgentLabelIdentityHist.wType = sdssalihu.wType -- varchar;

	   IF @sBeginTranCount = 0 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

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

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
	   BEGIN
		  ROLLBACK;
	   END;

	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle;
END;

GO
