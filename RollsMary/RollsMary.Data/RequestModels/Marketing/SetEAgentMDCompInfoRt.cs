using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetEAgentMDCompInfoRt : BaseListRt {
        [DataMember]
        public List<GetEAgentMDCompInfoResult> pData { get; set; }

        [DataMember]
        public char? pActionType { get; set; }

    }
}
