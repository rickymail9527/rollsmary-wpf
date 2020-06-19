using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class SetAgentMDCompDocumentsRt : SetGeneralDocumentsRt {
        public SetAgentMDCompDocumentsRt() {
            DocType = OptionListKey.DOC_TYPE_AGENTMDCOMP;
        }
    }
}