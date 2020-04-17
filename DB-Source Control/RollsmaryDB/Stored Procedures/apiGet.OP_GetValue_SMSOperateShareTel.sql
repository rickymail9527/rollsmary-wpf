SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[OP_GetValue_SMSOperateShareTel]
/*
	版面:	營運管理Dtl
	Remark:  @SetTransferSMS_Operate function

*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	/*
		left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
	*/
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue  NVARCHAR(100),
		wValue2  NVARCHAR(100),
		wValue3  NVARCHAR(200)
	);


	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(wTableName, wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName NVARCHAR(30),
		wKey	NVARCHAR(100)
	);
	--mCurrency  on  eOperateTranDtl.wCapitalCurrCode = m.wCurrCode
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue,wValue2,wValue3)
			SELECT 
				k.wTableName,mg.wAgentCodeIn,mg.wWrittenLang,mg.wCName,mg.wTelSMS
				FROM  [dbo].[mAgent] AS mg INNER JOIN
					  @sKeyList AS k ON  mg.wAgentCodeIn = k.wKey
				WHERE k.wTableName = 'mAgent';
	END	
	--return
	SELECT *  FROM @sRtnList;
END



GO
