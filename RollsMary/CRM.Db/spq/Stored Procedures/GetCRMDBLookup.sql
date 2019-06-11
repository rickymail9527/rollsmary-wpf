CREATE PROCEDURE [spq].[GetCRMDBLookup] (
	@pwLangCd		Varchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT ml.wTitle  , ml.wType , ml.wCode , ml.wParentCode, ml.wDescr, ml.wStatus
	FROM mLookUp ml
	WHERE
		ml.wLangCd = @pwLangCd
	ORDER BY 
		ml.wSeqNo
END