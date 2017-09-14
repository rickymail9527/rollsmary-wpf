CREATE PROCEDURE [spq].[GetRptYearMthVouDtlReport]
(
    @pYearMth			VARCHAR(6)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
           vd.*
    FROM GlVouDtl vd
    WHERE vd.wVouId IN (SELECT
                               wVouId
                        FROM GlVou
                        WHERE wVouYearMth = @pYearMth)
END