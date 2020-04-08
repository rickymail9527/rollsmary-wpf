SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderItem]

/*
	exec [spq].[GetPitTranFoodOrderItem] 10
	*/

	@pCompNo		INT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo		INT = @pCompNo

	/*
DECLARE @sResult TABLE
(	RowID BIGINT,
	CategoryRID BIGINT,
    CategoryCName NVARCHAR(40),
    CategoryEName VARCHAR(50),
	SubCategoryCName NVARCHAR(50),
    SubCategoryEName VARCHAR(60),
	CategoryRID BIGINT,
    FreeItem CHAR(1),
    CategoryLevel BIGINT,   	
	Amt NUMERIC(18, 4),
	ServiceCharge INT,
	ItemChoiceRID BIGINT,
	RecStatus CHAR(1),
    UpdBy BIGINT,
    UpdDT DATETIME2(7)  - NULL
)
	--*/


		SELECT 		
		ic.RowID AS ItemCategoryRowID,
		ic.CategoryRID,
		ISNULL(oi.RowID, 0) AS OrderItemRID,
		ic.CategoryCName,
		ic.CategoryEName,
		ISNULL(oi.SubCategoryCName, '') AS SubCategoryCName,
		ISNULL(oi.SubCategoryEName, '') AS SubCategoryEName,
		ic.FreeItem,
		ic.CategoryLevel,
		ISNULL(oi.Amt, 0) AS Amt,
		ISNULL(oi.ServiceCharge, 0) AS ServiceCharge,
		ISNULL(oi.ItemChoiceRID, 0) AS ItemChoiceRID,
		ISNULL(oi.RecStatus, ' ') AS RecStatus,
		ISNULL(oi.UpdBy, 0) AS UpdBy,
		oi.UpdDT
		FROM dbo.ItemCategory ic 
		LEFT JOIN dbo.OrderItem oi ON oi.ItemCategoryRID = ic.RowID
		WHERE (ic.CompNo = @sCompNo OR ic.CompNo = 0)
		--AND oi.RecStatus = 'A'
		AND (ic.RecStatus = 'A' OR ic.RecStatus IS NULL)

	

END







GO
