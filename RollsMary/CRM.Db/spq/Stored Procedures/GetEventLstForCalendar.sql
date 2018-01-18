

CREATE PROCEDURE [spq].[GetEventLstForCalendar]
(
    @pStartDate DATE,
    @pEndDate DATE,
    @pType VARCHAR(10) 
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @pStartDate = ISNULL(@pStartDate, '0001-01-01'); 
    SET @pEndDate = ISNULL(@pEndDate, '9999-12-31');
    SET @pType = NULLIF(@pType, '');      
	
    SELECT
        me.wName ,
        me.wCode,
        me.wStartDate,
        me.wEndDate,
        me.wType ,
        me.wColorRGB
    FROM dbo.mEvent me
    WHERE me.wStatus ='A'
        AND (@pType IS NULL OR @pType = me.wType)
        AND ((@pStartDate<=me.wStartDate AND me.wStartDate<=@pEndDate) OR (@pStartDate<=me.wEndDate AND me.wEndDate<=@pEndDate))
        AND (
             (@pStartDate<=me.wStartDate AND me.wStartDate<=@pEndDate) 
             OR (@pStartDate<=me.wEndDate AND me.wEndDate<=@pEndDate)
             OR (me.wStartDate <= @pStartDate AND @pStartDate <= me.wEndDate)
             OR (me.wStartDate<=@pEndDate AND @pEndDate<=me.wEndDate)
            )       
END;