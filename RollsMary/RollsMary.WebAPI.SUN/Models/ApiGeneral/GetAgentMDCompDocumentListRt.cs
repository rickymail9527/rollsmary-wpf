namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class GetAgentMDCompDocumentListRt : GetGeneralDocumentListRt {
        public GetAgentMDCompDocumentListRt() {
            DocType = OptionListKey.DOC_TYPE_AGENTMDCOMP;
        }
    }
}