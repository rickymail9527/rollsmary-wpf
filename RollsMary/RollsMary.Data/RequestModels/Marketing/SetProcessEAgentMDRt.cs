using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetProcessEAgentMDRt : BaseListRt {
        [DataMember]
        public List<eAgentMDModel> pMDData { get; set; }
        [DataMember]
        public List<GetEAgentMDInfoResult> pMDInfoData { get; set; }
        [DataMember]
        public List<GetEAgentMDCompInfoResult> pCompData { get; set; }
        [DataMember]
        public List<GetEAgentMDOtherInfoResult> pOtherData { get; set; }
        [DataMember]
        public List<GetAgentMDTelResult> pTelData { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }

    }
}
