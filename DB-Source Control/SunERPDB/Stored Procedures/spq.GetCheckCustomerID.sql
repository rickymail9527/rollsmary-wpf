SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCheckCustomerID]
	/*
	OP : 40435 [場面V3] 實名客人管理優化
	2020/11/30
	轉返做全世界都要check 

	2020/09/07
	在pitpad , 場面V3, 和 實名客人管理, 當輸入身份證時, 需要compare 集團內, 有無依個身份證已經存在. 如果存在, 需要彈出以下的提示
	"證件號碼已被登記, 請通知主管處理"

	exec [spq].[GetCheckCustomerID] 
	*/
	@pIDNoJson	NVARCHAR(MAX) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*
	DECLARE @sResult TABLE (
		DuplicateIDNo		VARCHAR(30)
	)
	--*/

	DECLARE @JsonIDTable TABLE(
		IDNo VARCHAR(30)
	);
	DECLARE @sIsExist CHAR(1) = 'N'

	INSERT INTO @JsonIDTable
	(
	    IDNo
	)
	SELECT
	IDNo
	FROM OPENJSON(@pIDNoJson) 
	WITH (			 	  
		IDNo VARCHAR(30) '$.IDNo'			
	);


   SELECT ci.IDNo AS DuplicateIDNo FROM dbo.CustomerID AS ci
   INNER JOIN @JsonIDTable AS jit
   ON ci.IDNo = jit.IDNo
   WHERE ci.RecStatus = 'A' 

END


GO
