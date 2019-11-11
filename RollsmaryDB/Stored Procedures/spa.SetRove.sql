SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		David Tsang
-- Create date:	20/10/2016
-- Description:	大額 SET SP
-- =============================================
CREATE PROCEDURE [spa].[SetRove] (
    @pXMLRoveTran	  XML,
    @pXMLRoveTranDtl  XML,
    @pXMLRoveIdentity XML,
    @pActionType	  CHAR(1), -- I/U/D
    @pMainCompNo	  INT,
    @pUpdBy		  BIGINT,
    @pRtnTable		  CHAR(1)		 = 'Y',
    @pErrCode		  INT		 = 0 OUTPUT,
    @pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    /*
		版面：戶口 > 巨額報表管理
	*/
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

	RETURN -- Off by jacky confirm by LUIS 2018-03-20

    DECLARE @sRoveIdentityRtn TABLE (
	   RowID BIGINT,
	   wType VARCHAR(10)
    );

    --SELECT srir.RowID FROM @sRoveIdentityRtn AS srir;
    --RETURN;

    DECLARE
	   @sBeginTranCount	 INT	   = 0,
	   @sDocHandle		 INT,
	   @sReturnRID		 BIGINT = 0,
	   @sRoveAgentRid	 BIGINT = NULL,
	   @sRoveCustomerRid BIGINT = NULL;

    --select @sReturnRID
    --return


    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    BEGIN TRY

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLRoveIdentity;

	   IF (@pActionType IN ('I', 'U'))
	   BEGIN
		  SELECT *
		  INTO #sDataSet_ToSetRoveIdentity
		  FROM
			 OPENXML(@sDocHandle, 'DataSet/Record', 1)
			 WITH (	RowID BIGINT,
					wAgentCodeIn VARCHAR(14),
					wCustomerRid BIGINT,
					wCurDateTime DATETIME2,
					wUpdBy BIGINT,
					wUpdDt DATETIME2,
					wStatus CHAR(1),
					wType VARCHAR(10),
					wMembershipNo VARCHAR(50),
					wCName NVARCHAR(30),
					wEName NVARCHAR(60),
					wELastName NVARCHAR(30),
					wEFirstName NVARCHAR(30),
					wGender CHAR(1),
					wIDType VARCHAR(10),
					wOtherIDType NVARCHAR(50),
					wIDIssuePlace VARCHAR(30),
					wIDExpiryDate DATE,
					wIDNo VARCHAR(30),
					wNationality VARCHAR(30),
					wOccupation NVARCHAR(30),
					wProfessionType VARCHAR(10),
					wOtherProfessionType NVARCHAR(50),
					wCountry NVARCHAR(20),
					wProvince NVARCHAR(20),
					wCity NVARCHAR(20),
					wStreet NVARCHAR(20),
					wDoorNo NVARCHAR(20),
					wBuilding NVARCHAR(20),
					wFloor NVARCHAR(20),
					wFlat NVARCHAR(20),
					wBirthDate DATE,
					wBirthPlace NVARCHAR(20),
					wDocRowIdID BIGINT,
					wDocRowIdPassport BIGINT,
					wIsBlacklist CHAR(1),
					wDate DATE,
					RecordState VARCHAR(1)
				 );

		  --SELECT TOP 1
		  --@sRoveAgentRid = eri.RowID
		  --FROM #sDataSet_ToSetRoveIdentity AS wds
		  --LEFT JOIN dbo.eRoveIdentity AS eri ON (   eri.wAgentCodeIn = wds.wAgentCodeIn
		  --						    OR eri.wIDNo = wds.wIDNo
		  --						)
		  --						AND wds.wDate = eri.wDate
		  --						AND eri.wType = 'AGENT'
		  --						AND wds.RecordState = 'I';

		  --SELECT TOP 1
		  --@sRoveCustomerRid = eri.RowID
		  --FROM #sDataSet_ToSetRoveIdentity AS wds
		  --LEFT JOIN dbo.eRoveIdentity AS eri ON (   eri.wCustomerRid = wds.wCustomerRid
		  --						    OR eri.wIDNo = wds.wIDNo
		  --						)
		  --						AND wds.wDate = eri.wDate
		  --						AND eri.wType = 'PLAYER'
		  --						AND wds.RecordState = 'I';

		  SET @pXMLRoveIdentity = (	SELECT
								    sdssri.RowID,
								    sdssri.wAgentCodeIn,
								    sdssri.wCustomerRid,
								    sdssri.wCurDateTime,
								    sdssri.wUpdBy,
								    sdssri.wUpdDt,
								    sdssri.wStatus,
								    sdssri.wType,
								    sdssri.wMembershipNo,
								    sdssri.wCName,
								    sdssri.wEName,
								    sdssri.wELastName,
								    sdssri.wEFirstName,
								    sdssri.wGender,
								    sdssri.wIDType,
								    sdssri.wOtherIDType,
								    sdssri.wIDIssuePlace,
								    sdssri.wIDExpiryDate,
								    sdssri.wIDNo,
								    sdssri.wNationality,
								    sdssri.wOccupation,
								    sdssri.wProfessionType,
								    sdssri.wOtherProfessionType,
								    sdssri.wCountry,
								    sdssri.wProvince,
								    sdssri.wCity,
								    sdssri.wStreet,
								    sdssri.wDoorNo,
								    sdssri.wBuilding,
								    sdssri.wFloor,
								    sdssri.wFlat,
								    sdssri.wBirthDate,
								    sdssri.wBirthPlace,
								    sdssri.wDocRowIdID,
								    sdssri.wDocRowIdPassport,
								    sdssri.wIsBlacklist,
								    sdssri.wDate,
								    sdssri.RecordState
								FROM #sDataSet_ToSetRoveIdentity AS sdssri
								WHERE (	ISNULL(@sRoveAgentRid, 0) = 0
										AND sdssri.wType = 'AGENT'
									 )
									 OR (   ISNULL(@sRoveCustomerRid, 0) = 0
										   AND sdssri.wType = 'PLAYER'
									    )
								FOR XML RAW('Record'), TYPE, ROOT('DataSet')
							 );

		  --PRINT 'before set ID';
		  --SELECT @pXMLRoveIdentity;
		  INSERT INTO @sRoveIdentityRtn
		  EXEC spa.SetRoveIdentity @pXML = @pXMLRoveIdentity, -- xml
		  @pMainCompNo = @pMainCompNo, -- int
		  @pUpdBy = @pUpdBy, -- bigint
		  @pErrCode = @pErrCode OUTPUT, -- int
		  @pErrMsg = @pErrMsg OUTPUT, -- nvarchar(200)
		  @pRtnTable = 'Y'; -- char(1)

		  IF @pErrCode <> 0
		  BEGIN
			 RAISERROR(@pErrMsg, 16, 1);
		  END;

		  SELECT @sRoveAgentRid = srir.RowID FROM @sRoveIdentityRtn AS srir WHERE srir.wType = 'AGENT';
		  SELECT @sRoveCustomerRid = srir.RowID FROM @sRoveIdentityRtn AS srir WHERE srir.wType = 'PLAYER';
	   END;

	   EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLRoveTran;

	   SELECT
		  RowID,
		  wCompNo,
		  wAgentCodeIn,
		  wTranNo,
		  wCurDateTime,
		  wUpdBy,
		  wUpdDt,
		  wAuthBy,
		  wStatus,
		  wIsVoid,
		  wDate,
		  wRovePlayerRowId,
		  wRoveAgentRowId,
		  wSourceOfFund,
		  wOtherSourceOfFund,
		  wRemark,
		  wStaffNo,
		  wReviewedBy,
		  wReviewedByStaffNo,
		  wReviewedByStaffTitle,
		  wReviewDate,
		  wReportNo,
		  wHasThirdParty
	   INTO #sData_ToSetRoveTran
	   FROM
		  OPENXML(@sDocHandle, 'DataSet/Record', 1)
		  WITH (	 RowID BIGINT,
				 wCompNo INT,
				 wAgentCodeIn VARCHAR(14),
				 wTranNo VARCHAR(14),
				 wCurDateTime DATETIME2,
				 wUpdBy BIGINT,
				 wUpdDt DATETIME2,
				 wAuthBy BIGINT,
				 wStatus CHAR(1),
				 wIsVoid CHAR(1),
				 wDate DATE,
				 wRovePlayerRowId BIGINT,
				 wRoveAgentRowId BIGINT,
				 wSourceOfFund VARCHAR(50),
				 wOtherSourceOfFund NVARCHAR(50),
				 wRemark NVARCHAR(200),
				 wStaffNo VARCHAR(30),
				 wReviewedBy NVARCHAR(40),
				 wReviewedByStaffNo VARCHAR(30),
				 wReviewedByStaffTitle NVARCHAR(40),
				 wReviewDate DATE,
				 wReportNo VARCHAR(30),
				 wHasThirdParty CHAR(1)
			  );

	   UPDATE sdtsrt
	   SET
		  sdtsrt.wRovePlayerRowId = @sRoveCustomerRid,
		  sdtsrt.wRoveAgentRowId = @sRoveAgentRid
	   FROM #sData_ToSetRoveTran AS sdtsrt;

	   SET @pXMLRoveTran = (	  SELECT
							 RowID,
							 wCompNo,
							 wAgentCodeIn,
							 wTranNo,
							 wCurDateTime,
							 wUpdBy,
							 wUpdDt,
							 wAuthBy,
							 wStatus,
							 wIsVoid,
							 wDate,
							 wRovePlayerRowId,
							 wRoveAgentRowId,
							 wSourceOfFund,
							 wOtherSourceOfFund,
							 wRemark,
							 wStaffNo,
							 wReviewedBy,
							 wReviewedByStaffNo,
							 wReviewedByStaffTitle,
							 wReviewDate,
							 wReportNo,
							 wHasThirdParty
						  FROM #sData_ToSetRoveTran
						  FOR XML RAW('Record'), TYPE, ROOT('DataSet')
					   );

	   --PRINT 'before set Tran';
	   EXEC spa.SetRoveTran
		  @pXMLRoveTran,
		  @pActionType,
		  @pMainCompNo,
		  @pUpdBy,
		  @pErrCode OUTPUT,
		  @pErrMsg OUTPUT,
		  @sReturnRID OUTPUT;

	   IF @pErrCode <> 0
	   BEGIN
		  RAISERROR(@pErrMsg, 16, 1);
	   END;

	   --PRINT @pErrMsg
	   --PRINT 'Reture RID: ' + @sReturnRID;

	   --PRINT 'before set Dtl';
	   EXEC spa.SetRoveTranDtl @pXMLRoveTranDtl, @pMainCompNo, @sReturnRID, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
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

	   SELECT @sErrorNum, @sCatchErrorMessage, @xstate, @sProcedureName;

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;

		  PRINT 'ROLLBACK';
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

    EXEC sp_xml_removedocument @sDocHandle;


END;





GO
