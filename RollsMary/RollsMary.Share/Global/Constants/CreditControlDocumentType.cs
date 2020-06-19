namespace RollsMary.Share.Global.Constants {
    public class CreditControlDocumentType {
        public const string CC_DOC = "CC_DOC";
        public const string ASSET = "ASSET";
        public const string CONTRACT = "CONTRACT";
        public const string RECORD = "RECORD";
        public static readonly string[] TYPE_LIST = new string[9]
            {CC_DOC, ASSET, CONTRACT, RECORD, CreditApplicationDocumentType.MD_CONTRACT, CreditApplicationDocumentType.MD_PROMISSORY, CreditApplicationDocumentType.MD_PROMISSORY_DOC, CreditApplicationDocumentType.MD_CHEQUE, CreditApplicationDocumentType.MD_CHEQUE_DOC};
    }
}
