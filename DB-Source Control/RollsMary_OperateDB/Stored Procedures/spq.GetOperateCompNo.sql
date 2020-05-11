SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO












CREATE PROCEDURE [spq].[GetOperateCompNo]	
/*
	版面:	運營管理,運營管理Dtl,運營管理Dtl->結算
	Remark:  		@BaseSetSMS @SendSMS  function

	--[spq].[GetOperateCompNo]	'<DataSet><Record wKey="7" wTableName="eOperateTranComp"/><Record wKey="41" wTableName="eOperateTranComp"/><Record wKey="7" wTableName="eOperateTranComp"/></DataSet>'

*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	/*
		left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
	*/
	DECLARE @sDocHandle	INT
	DECLARE @dOpCompNo INT ,@wKey INT,@rowNum INT,@sRecCount BIGINT,@sRuningIndex BIGINT=1,@dLocationGrp varchar(15) = '',@sDefaultMainCompNo INT,@pCompShiftDate DATE

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	BIGINT,
		wValue  INT
	);

	DECLARE @dMsgtbl TABLE(
		wRowNum	    BIGINT,
		wKey		BIGINT,
		wCompNo		INT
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

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName = 'eOperateTranComp') > 0
	BEGIN  

		INSERT INTO @sRtnList 
		        ( wTableName, wKey, wValue )
		SELECT '',k.wKey,otd.wCompNo FROM dbo.eOperateTranDtl AS otd
			LEFT JOIN @sKeyList AS k ON  otd.RowID = k.wKey
			WHERE k.wTableName='eOperateTranComp'
			GROUP BY k.wKey,otd.wCompNo
	END
    
	SELECT *  FROM @sRtnList;



END











GO
