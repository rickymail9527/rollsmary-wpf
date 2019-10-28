CREATE PROCEDURE [spq].[GetCreditControlAppointment]
(
	@pAgentCodeIn   AS varchar(14),	
	@pSort AS VARCHAR(200),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN 
	SET NOCOUNT ON;
			
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
			 
	
	
	WITH cteView 
	AS
	(
		SELECT 
			RowID,
            wSeq,
            wDate,
            wAgentCodeIn,
            wType,
            wAmount,
            wAppointmentContent,
            wUpdBy,
            wUpdDt
		From dbo.eCreditControlAppointment ecca
		WHERE 
			ecca.wAgentCodeIn = @pAgentCodeIn 
			OR @pAgentCodeIn = ''
	),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
			,RowID, wSeq, wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt
		FROM cteView
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
		
	SELECT RowID, wSeq, wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt, wRecordCount
	FROM tResult,tCount
	ORDER BY wDate DESC, wSeq DESC 

		OFFSET (@pPageNum -1) *@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END