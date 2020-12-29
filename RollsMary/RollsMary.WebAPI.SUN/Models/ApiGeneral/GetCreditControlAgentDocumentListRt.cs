namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class GetCreditControlAgentDocumentListRt : GetGeneralDocumentListRt {
        public GetCreditControlAgentDocumentListRt() {
            DocType = OptionListKey.CREDIT_DOC_TYPE;
        }
    }
}