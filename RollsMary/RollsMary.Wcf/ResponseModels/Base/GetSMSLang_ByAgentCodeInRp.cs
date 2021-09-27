using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSMSLang_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetSMSLang_ByAgentCodeInResult> wLst { get; set; }
    }
}