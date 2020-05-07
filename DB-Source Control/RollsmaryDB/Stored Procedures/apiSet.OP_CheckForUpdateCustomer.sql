SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[OP_CheckForUpdateCustomer](
	@pCageCodeIn AS VARCHAR(14),
	@pCompNo INT,
	@pAgentCodeIn AS VARCHAR(14),
	@pType VARCHAR(10),
	@pCName NVARCHAR(30),
	@pGroup VARCHAR(10),
	@pUpdBy BIGINT,
	@pUpdDt DATETIME2(7),
	@pCustRID BIGINT OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    DECLARE @sRowID BIGINT,
	        @sIDNo VARCHAR(30),
			@sAgentCName NVARCHAR(30),
			@sAgentIDNo VARCHAR(30),
			@sXMLStr XML
    BEGIN TRY
	    SELECT @pErrCode = 0, @pErrMsg = '';

		SELECT TOP 1 @sRowID = c.RowID, @sIDNo = c.wIDNo
		FROM dbo.mCustomer c
		WHERE c.wAgentCodeIn = @pAgentCodeIn AND
			  c.wCustCName = @pCName AND
			  c.wStatus = 'A' AND
			  (c.wGroup = @pGroup OR ISNULL(@pGroup,'') ='')
		ORDER BY c.wUpdDt DESC

		IF(@sRowID > 0) BEGIN
		   SET @pCustRID = @sRowID;
		   IF(@sIDNo != '') BEGIN
			  UPDATE c
			  SET c.wIDNo = '', c.wUpdDt = dbo.fnUTC8Now()
			  FROM dbo.mCustomer c
			  WHERE c.RowID = @sRowID
		   END
		END
		ELSE BEGIN
		   SELECT TOP 1 @sAgentCName = a.wCName, @sAgentIDNo = a.wIDNo
		   FROM dbo.mAgent a
		   WHERE a.wAgentCodeIn = @pAgentCodeIn
		   IF(@sAgentCName = @pCName) BEGIN
			  SET @sIDNo = @sAgentIDNo
		   END

		   SET @sXMLStr = (
								SELECT *
								FROM (
									SELECT 0 AS RowID, -- bigint
										@pCompNo AS wCompNo, -- int
										@pCageCodeIn AS wCageCodeIn, -- varchar
										@pAgentCodeIn AS wAgentCodeIn, -- varchar
										@pCName AS wCustCName, -- nvarchar
										@pType AS wType, -- varchar
										N'' AS wFeatureRemark, -- nvarchar
										N'' AS wLikeRemark, -- nvarchar
										@sIDNo AS wIDNo, -- varchar
										'A' AS wStatus, -- char		
										@pGroup AS wGroup, -- varchar			
										@pUpdBy AS wUpdBy, -- bigint
										@pUpdDt AS wUpdDt, -- datetime2		
										N'' AS wCustEName, -- nvarchar
										N'' AS wNickName, -- nvarchar					
										N'' AS wAddress, -- nvarchar
										N'' AS wOccupation, -- nvarchar
										N'' AS wPost, -- nvarchar
										'' AS wSex, -- char
										NULL AS wBirthDate, -- date
										N'' AS wBirthNationality, -- nvarchar
										'' AS wIDType, -- varchar
										N'' AS wIDNationality, -- nvarchar								
										'' AS wEliteCodeIn, -- varchar					
										NULL AS wImportRid, -- bigint
										'N' AS wIsTelbet, -- char
										'' AS wTelbCustomerID, -- varchar
										'' AS wTelbPw, -- varchar
										'' AS wTelbSMS, -- varchar
										'' AS wTelbCreditType, -- varchar
										0 AS wTelbCredit, -- numeric
										NULL AS wTelbExpireDate, -- date
										'' AS wTelbCurrCode, -- char
										'' AS wTelbWrittenLang -- varchar												
									) AS tempXML
								FOR XML RAW('Record'),
									ROOT('DataSet')
							)

		   EXEC [spa].[SetCustomer] @sXMLStr,
				'I',
				@pCompNo,
				'',
				'N',
				@pCustRID OUTPUT,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

		END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		-- Write Log
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
